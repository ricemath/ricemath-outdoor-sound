package com.ricemath.outdoorsound;

import java.io.IOException;
import java.lang.foreign.Arena;
import java.lang.foreign.SymbolLookup;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.nio.file.attribute.PosixFilePermissions;
import java.util.Locale;

final class NativeLibrary {
    private static final String PROPERTY = "ricemath.outdoor-sound.lib";
    private static final String ENVIRONMENT = "RICEMATH_OUTDOOR_SOUND_LIB";
    private static final String FILE = System.mapLibraryName("ricemath_outdoor_sound_capi");

    private NativeLibrary() { }

    private static final class Loaded {
        private static final SymbolLookup SYMBOLS = load();
    }

    static SymbolLookup lookup() { return Loaded.SYMBOLS; }

    // Only the selected C library is loaded; its symbols live for the process lifetime.
    @SuppressWarnings("restricted")
    private static SymbolLookup open(Path path) {
        return SymbolLookup.libraryLookup(path.toAbsolutePath(), Arena.global());
    }

    // The arena is closed before deleting the DLL, including on Windows.
    @SuppressWarnings("restricted")
    private static SymbolLookup openExtracted(Path file, Path folder) {
        Arena arena = Arena.ofShared();
        try {
            SymbolLookup symbols = SymbolLookup.libraryLookup(file, arena);
            Runtime.getRuntime().addShutdownHook(new Thread(() -> {
                arena.close();
                file.toFile().delete();
                folder.toFile().delete();
            }, "outdoorsound-native-cleanup"));
            return symbols;
        } catch (RuntimeException | Error failure) {
            arena.close();
            file.toFile().delete();
            folder.toFile().delete();
            throw failure;
        }
    }

    static String platform() {
        String os = System.getProperty("os.name").toLowerCase(Locale.ROOT);
        os = os.startsWith("windows") ? "windows" : os.startsWith("mac") ? "macos" : os;
        String arch = System.getProperty("os.arch").toLowerCase(Locale.ROOT);
        arch = switch (arch) {
            case "amd64", "x86_64" -> "x86_64";
            case "arm64", "aarch64" -> "aarch64";
            default -> arch;
        };
        return os + "-" + arch;
    }

    // Only the selected C library is loaded; its symbols live for the process lifetime.
    @SuppressWarnings("restricted")
    private static SymbolLookup load() {
        String path = System.getProperty(PROPERTY);
        if (path == null || path.isBlank()) path = System.getenv(ENVIRONMENT);
        try {
            if (path != null && !path.isBlank()) return open(Path.of(path));
            String resource = "/native/" + platform() + "/" + FILE;
            try (var stream = NativeLibrary.class.getResourceAsStream(resource)) {
                if (stream != null) {
                    Path folder = System.getProperty("os.name").startsWith("Windows")
                            ? Files.createTempDirectory("ricemath-outdoor-sound-")
                            : Files.createTempDirectory("ricemath-outdoor-sound-",
                                    PosixFilePermissions.asFileAttribute(PosixFilePermissions.fromString("rwx------")));
                    Path extracted = folder.resolve(FILE);
                    try {
                        Files.copy(stream, extracted, StandardCopyOption.REPLACE_EXISTING);
                        return openExtracted(extracted, folder);
                    } catch (IOException | RuntimeException | Error failure) {
                        extracted.toFile().delete();
                        folder.toFile().delete();
                        throw failure;
                    }
                }
            }
            if (!platform().matches("(linux|macos|windows)-(x86_64|aarch64)")) {
                throw new UnsatisfiedLinkError("No bundled resource " + resource);
            }
            for (String directory : System.getProperty("java.library.path", "").split(
                    java.io.File.pathSeparator)) {
                Path candidate = Path.of(directory, FILE);
                if (Files.isRegularFile(candidate)) return open(candidate);
            }
            return SymbolLookup.libraryLookup(FILE, Arena.global());
        } catch (IOException | IllegalArgumentException | UnsatisfiedLinkError failure) {
            var error = new UnsatisfiedLinkError("Cannot load " + FILE + " for " + platform() + ". Set -D" + PROPERTY
                    + "=/absolute/path/" + FILE + " or " + ENVIRONMENT
                    + "; otherwise provide the packed native library or use java.library.path. "
                    + failure.getMessage());
            error.initCause(failure);
            throw error;
        }
    }
}
