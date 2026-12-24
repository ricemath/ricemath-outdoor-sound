package com.ricemath.outdoorsound;

/** A measured input: a value and its standard deviation.
 * @param value the mean
 * @param stdDev the standard deviation: finite and not negative
 */
public record Measured(double value, double stdDev) {
    /** Checks the standard deviation with the rule of the C library.
     * @throws OutdoorSoundException with kind BAD_STD_DEV and field std_dev when it is negative, infinite or NaN
     */
    public Measured {
        if (!(stdDev >= 0.0) || Double.isInfinite(stdDev)) {
            throw new OutdoorSoundException(OutdoorSoundException.Kind.BAD_STD_DEV, 0, "std_dev",
                    "the standard deviation is negative, infinite or NaN");
        }
    }

    /** Makes an input with no uncertainty.
     * @param value the exact value
     * @return a measured value with a standard deviation of zero
     */
    public static Measured exact(double value) { return new Measured(value, 0.0); }
}
