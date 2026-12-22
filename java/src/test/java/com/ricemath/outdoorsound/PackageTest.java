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
        var nodes = root.getElementsByTagName(tag);
        check(nodes.getLength() != 0, "missing Maven field: " + tag);
        String value = nodes.item(0).getTextContent().strip();
        check(!value.isEmpty(), "empty Maven field: " + tag);
        return value;
    }

    private static void metadata(Element root, String version) {
        check(text(root, "groupId").equals("com.ricemath"), "groupId");
        check(text(root, "artifactId").equals("ricemath-outdoor-sound"), "artifactId");
        check(text(root, "version").equals(version), "Cargo/POM version mismatch");
        check(text(root, "url").equals("https://ricemath.com"), "project URL");
        for (String field : List.of("name", "description", "developers", "scm", "connection", "developerConnection")) {
            text(root, field);
        }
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
