package com.ricemath.outdoorsound;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.regex.Pattern;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.Element;

/** Offline Maven metadata acceptance checks, including rejection of incomplete metadata. */
public final class PackageTest {
    private PackageTest() { }

    private static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static String text(Element root, String tag) {
        Element found = null;
        for (var node = root.getFirstChild(); node != null; node = node.getNextSibling()) {
            if (node instanceof Element child && child.getTagName().equals(tag)) found = child;
        }
        check(found != null, "missing Maven field: " + tag);
        String value = found.getTextContent().strip();
        check(!value.isEmpty(), "empty Maven field: " + tag);
        return value;
    }

    private static void metadata(Element root, String version) {
        check(text(root, "groupId").equals("com.ricemath"), "groupId");
        check(text(root, "artifactId").equals("ricemath-outdoor-sound"), "artifactId");
        check(text(root, "version").equals(version), "Cargo/POM version mismatch");
        check(text(root, "url").equals("https://ricemath.com"), "project URL");
        for (String field : List.of("name", "description", "developers", "scm")) {
            text(root, field);
        }
        Element scm = (Element) root.getElementsByTagName("scm").item(0);
        text(scm, "connection");
        text(scm, "developerConnection");
        text(scm, "url");
        Element developer = (Element) root.getElementsByTagName("developer").item(0);
        check(developer != null, "developer required");
        text(developer, "name");
        var licenses = root.getElementsByTagName("license");
        var names = new java.util.HashSet<String>();
        for (int i = 0; i < licenses.getLength(); i++) {
            Element license = (Element) licenses.item(i);
            names.add(text(license, "name"));
            text(license, "url");
        }
        check(names.equals(java.util.Set.of("MIT", "Apache-2.0")), "both licenses required");
        check(root.getElementsByTagName("dependency").getLength() == 0, "no dependencies");
        String plugins = text(root, "build");
        for (String plugin : List.of("maven-source-plugin", "jar-no-fork", "maven-javadoc-plugin")) {
            check(plugins.contains(plugin), "missing attached jar: " + plugin);
        }
    }

    /** Checks the POM against Cargo and verifies rejection of missing and stale fields.
     * @param args unused
     * @throws Exception on malformed XML or a failed check
     */
    public static void main(String[] args) throws Exception {
        var factory = DocumentBuilderFactory.newInstance();
        factory.setFeature(XMLConstants.FEATURE_SECURE_PROCESSING, true);
        factory.setAttribute(XMLConstants.ACCESS_EXTERNAL_DTD, "");
        factory.setAttribute(XMLConstants.ACCESS_EXTERNAL_SCHEMA, "");
        Element root = factory.newDocumentBuilder().parse(Path.of("java/pom.xml").toFile()).getDocumentElement();
        var matcher = Pattern.compile("(?m)^version = \"([^\"]+)\"").matcher(Files.readString(Path.of("Cargo.toml")));
        check(matcher.find(), "Cargo version");
        String version = matcher.group(1);
        metadata(root, version);
        for (String field : List.of("groupId", "artifactId", "version", "name", "description", "url",
                "licenses", "developers", "scm", "build")) {
            Element broken = (Element) root.cloneNode(true);
            var node = broken.getElementsByTagName(field).item(0);
            node.getParentNode().removeChild(node);
            boolean rejected = false;
            try { metadata(broken, version); }
            catch (AssertionError expected) { rejected = true; }
            check(rejected, "accepted missing " + field);
        }
        boolean rejected = false;
        try { metadata(root, version + "-stale"); }
        catch (AssertionError expected) { rejected = true; }
        check(rejected, "accepted stale version");
        System.out.println("MAVEN METADATA GREEN: Central fields, attached jars, no dependencies, Cargo version, negative cases");
    }
}
