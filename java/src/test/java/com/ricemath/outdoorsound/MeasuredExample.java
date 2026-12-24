package com.ricemath.outdoorsound;

import java.util.Locale;

/** Complete example of the uncertainty section of the Java user page. */
public final class MeasuredExample {
    private MeasuredExample() { }

    /** Prints a plain level and the measured level of the same call; stops when the values differ in any bit.
     * @param args unused
     */
    public static void main(String[] args) {
        double plain = OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0);
        UncertainResult measured = OutdoorSound.pointSourceLevel(
                new Measured(100.0, 1.0), Measured.exact(1.0), new Measured(50.0, 0.5));
        System.out.printf(Locale.ROOT, "Plain: %.3f dB%n", plain);
        System.out.printf(Locale.ROOT, "Measured: %.3f dB, standard deviation %.3f dB%n",
                measured.value(), measured.stdDev());
        if (Double.doubleToRawLongBits(plain) != Double.doubleToRawLongBits(measured.value())) {
            throw new IllegalStateException("nominal value differs from the plain call");
        }
    }
}
