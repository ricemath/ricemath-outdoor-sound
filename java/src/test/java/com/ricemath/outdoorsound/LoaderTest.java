package com.ricemath.outdoorsound;

import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.Element;

import java.util.concurrent.TimeUnit;
import java.util.jar.JarEntry;
import java.util.jar.JarOutputStream;

/** Loader precedence, packed jar extraction, missing-file diagnostics and page example checks. */
public final class LoaderTest {
    private LoaderTest() { }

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

    private static void packageMetadata() throws Exception {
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

    private static String run(Path library, String property, String environment, String libraryPath,
                              String classPath, boolean success) throws Exception {
        var command = new ArrayList<>(List.of(Path.of(System.getProperty("java.home"), "bin", "java").toString(),
                "--enable-native-access=ALL-UNNAMED", "-Djava.library.path=" + libraryPath));
        if ("unsupported".equals(environment)) command.add("-Dos.arch=unsupported-cpu");
        if (classPath.endsWith(".jar")) command.add("-Djava.io.tmpdir=" + libraryPath);
        if (property != null) command.add("-Dricemath.outdoor-sound.lib=" + property);
        command.addAll(List.of("-cp", classPath, LoaderTest.class.getName(), "unsupported".equals(environment) ? "platform-probe" : "probe"));
        var builder = new ProcessBuilder(command).redirectErrorStream(true);
        builder.environment().remove("RICEMATH_OUTDOOR_SOUND_LIB");
        builder.environment().remove("LD_LIBRARY_PATH");
        builder.environment().remove("DYLD_LIBRARY_PATH");
        if (environment != null && !environment.equals("unsupported")) builder.environment().put("RICEMATH_OUTDOOR_SOUND_LIB", environment);
        Process process = builder.start();
        if (!process.waitFor(10, TimeUnit.SECONDS)) {
            process.destroyForcibly();
            throw new AssertionError("loader timeout");
        }
        String output = new String(process.getInputStream().readAllBytes(), java.nio.charset.StandardCharsets.UTF_8);
        check((process.exitValue() == 0) == success, "loader exit: " + output);
        if (success) check(output.contains("LOADED " + OutdoorSound.version()), output);
        else check(output.contains("ricemath.outdoor-sound.lib")
                && output.contains(library.getFileName().toString()), output);
        if ("unsupported".equals(environment)) check(output.contains("unsupported-cpu"), output);
        return output;
    }

    private static void packedJar(Path library, Path root, String classPath) throws Exception {
        Path jar = root.resolve("binding-with-native.jar");
        String os = System.getProperty("os.name").toLowerCase(Locale.ROOT);
        os = os.startsWith("windows") ? "windows" : os.startsWith("mac") ? "macos" : os;
        Path classes = Path.of(classPath);
        try (var out = new JarOutputStream(Files.newOutputStream(jar)); var files = Files.walk(classes)) {
            for (Path file : files.filter(Files::isRegularFile).toList()) {
                out.putNextEntry(new JarEntry(classes.relativize(file).toString().replace('\\', '/')));
                Files.copy(file, out);
                out.closeEntry();
            }
            out.putNextEntry(new JarEntry("native/" + os + "-" + (System.getProperty("os.arch").equals("amd64") ? "x86_64"
                    : System.getProperty("os.arch").equals("arm64") ? "aarch64" : System.getProperty("os.arch"))
                    + "/" + library.getFileName()));
            Files.copy(library, out);
            out.closeEntry();
        }
        run(library, null, null, root.toString(), jar.toString(), true);
        try (var files = Files.list(root)) {
            check(files.noneMatch(Files::isDirectory), "extracted native directory was not removed");
        }
        run(library, root.resolve("missing").toString(), null, root.toString(), jar.toString(), false);
    }

    private static void page() throws Exception {
        String page = Files.readString(Path.of("java/README.md"));
        String source = Files.readString(Path.of("java/src/test/java/com/ricemath/outdoorsound/Example.java"));
        String example = page.split("```java\\n", 2)[1].split("```", 2)[0];
        source = source.replaceAll("(?s)/\\*\\*.*?\\*/\\s*", "");
        check(source.equals(example), "README example differs from the compiled program");
        var bytes = new java.io.ByteArrayOutputStream();
        var original = System.out;
        try (var captured = new java.io.PrintStream(bytes, true, java.nio.charset.StandardCharsets.UTF_8)) {
            System.setOut(captured);
            Example.main(new String[0]);
        } finally { System.setOut(original); }
        String output = bytes.toString(java.nio.charset.StandardCharsets.UTF_8).replace("\r\n", "\n");
        check(page.contains("```text\n" + output + "```"), "README example output differs: " + output);
        for (String required : List.of("## Read an error", "## Release notes", "<!-- user-page -->",
                "https://github.com/ricemath/ricemath-outdoor-sound/tree/main/java")) {
            check(page.contains(required), "missing page content: " + required);
        }
        System.out.println("page: compiled example, exact output and error documentation passed");
    }

    /** Runs all loader checks in fresh JVMs, or prints a native probe result.
     * @param args optional probe selector
     * @throws Exception on a failed check
     */
    public static void main(String[] args) throws Exception {
        if (args.length != 0 && args[0].equals("metadata")) {
            packageMetadata();
            return;
        }
        if (args.length != 0 && args[0].equals("platform-probe")) {
            NativeLibrary.lookup();
            throw new AssertionError("unsupported platform loaded");
        }
        if (args.length != 0) {
            System.out.println("LOADED " + OutdoorSound.version());
            check(Double.isFinite(OutdoorSound.pointSourceLevel(100, 1, 50)), "native result");
            return;
        }
        Path library = Path.of(System.getProperty("ricemath.outdoor-sound.lib")).toAbsolutePath();
        String classPath = Path.of(System.getProperty("java.class.path")).toAbsolutePath().toString();
        Path root = Files.createTempDirectory("outdoorsound-java-loader-");
        try {
            String missing = root.resolve("missing").toString();
            run(library, library.toString(), missing, missing, classPath, true);
            run(library, null, library.toString(), missing, classPath, true);
            run(library, null, null, library.getParent().toString(), classPath, true);
            run(library, missing, library.toString(), library.getParent().toString(), classPath, false);
            run(library, null, missing, library.getParent().toString(), classPath, false);
            run(library, null, null, missing, classPath, false);
            run(library, null, "unsupported", missing, classPath, false);
            packedJar(library, root, classPath);
        } finally {
            try (var files = Files.walk(root)) {
                for (Path file : files.sorted(java.util.Comparator.reverseOrder()).toList()) Files.delete(file);
            }
        }
        page();
        System.out.println("loader: property, environment, packed jar, system path and failures passed");
    }
}
