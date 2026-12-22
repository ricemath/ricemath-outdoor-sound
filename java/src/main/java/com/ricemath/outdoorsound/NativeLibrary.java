package com.ricemath.outdoorsound;

import java.io.IOException;
import java.lang.foreign.Arena;
import java.lang.foreign.SymbolLookup;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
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

    // Only the selected C library is loaded; its symbols live for the process lifetime.
    @SuppressWarnings("restricted")
    private static SymbolLookup load() {
        String path = System.getProperty(PROPERTY);
        if (path == null || path.isBlank()) path = System.getenv(ENVIRONMENT);
        try {
            if (path != null && !path.isBlank()) return open(Path.of(path));
            String os = System.getProperty("os.name").toLowerCase(Locale.ROOT);
            os = os.startsWith("windows") ? "windows" : os.startsWith("mac") ? "macos" : os;
            String resource = "/native/" + os + "-" + System.getProperty("os.arch") + "/" + FILE;
            try (var stream = NativeLibrary.class.getResourceAsStream(resource)) {
                if (stream != null) {
                    Path extracted = Files.createTempFile("ricemath-outdoor-sound-", "-" + FILE);
                    extracted.toFile().deleteOnExit();
                    Files.copy(stream, extracted, StandardCopyOption.REPLACE_EXISTING);
                    return open(extracted);
                }
            }
            for (String directory : System.getProperty("java.library.path", "").split(
                    java.io.File.pathSeparator)) {
                Path candidate = Path.of(directory, FILE);
                if (Files.isRegularFile(candidate)) return open(candidate);
            }
            return SymbolLookup.libraryLookup(FILE, Arena.global());
        } catch (IOException | IllegalArgumentException | UnsatisfiedLinkError failure) {
            var error = new UnsatisfiedLinkError("Cannot load " + FILE + ". Set -D" + PROPERTY
                    + "=/absolute/path/" + FILE + " or " + ENVIRONMENT
                    + "; otherwise provide the packed native library or use java.library.path. "
                    + failure.getMessage());
            error.initCause(failure);
            throw error;
        }
    }
}
