package com.ricemath.outdoorsound;

import java.util.Locale;

/** Complete example from the Java user page. */
public final class Example {
    private Example() { }

    /** Prints a receiver level and a handled input error.
     * @param args unused
     */
    public static void main(String[] args) {
        double level = OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0);
        System.out.printf(Locale.ROOT, "Receiver: %.3f dB%n", level);
        try {
            OutdoorSound.kurzeAndersonAttenuation(-1.0);
        } catch (OutdoorSoundException error) {
            System.out.println(error.kind() + ": " + error.field());
        }
    }
}
