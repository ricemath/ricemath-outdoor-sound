package com.ricemath.outdoorsound;

import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.MemorySegment;
import java.util.List;

import static java.lang.foreign.ValueLayout.ADDRESS;
import static java.lang.foreign.ValueLayout.JAVA_INT;

/** One output of an uncertainty propagation.
 * An output that the C library marks unavailable throws from {@link #value()}, {@link #stdDev()}
 * and {@link #gradient()}; test {@link #isAvailable()} first. The other outputs stay usable.
 * @param value the output value
 * @param stdDev the standard deviation of the output
 * @param note the C note: low byte is the kind, bits 8 to 15 hold the 1-based input of a near_limit note
 * @param gradient the partial derivatives of this output with respect to each input
 * @param inputNames the names of the inputs in order; empty when not known
 */
public record UncertainResult(double value, double stdDev, int note, double[] gradient, List<String> inputNames) {
    private static final int NOTE_NEAR_LIMIT = 1;
    private static final int NOTE_UNAVAILABLE = 2;

    /** Copies the gradient.
     * @throws NullPointerException when the gradient is null
     */
    public UncertainResult {
        gradient = gradient.clone();
        inputNames = List.copyOf(inputNames);
    }

    /** Makes a result with no input names.
     * @param value the output value
     * @param stdDev the standard deviation of the output
     * @param note the C note
     * @param gradient the partial derivatives
     */
    public UncertainResult(double value, double stdDev, int note, double[] gradient) {
        this(value, stdDev, note, gradient, List.of());
    }

    UncertainResult withInputNames(String[] names) {
        return new UncertainResult(value, stdDev, note, gradient, List.of(names));
    }

    /** Lists the warnings of this output.
     * @return an empty list, or one text that names the input of a near_limit note
     */
    public List<String> warnings() {
        if (!isNearLimit()) return List.of();
        int at = nearLimitInput();
        String who = at >= 1 && at <= inputNames.size() ? inputNames.get(at - 1) : at == 0 ? "" : "input " + at;
        return List.of(who.isEmpty() ? "near_limit" : "near_limit: " + who);
    }

    /** Describes the output without throwing for an unavailable output.
     * @return the value and standard deviation, or the unavailable note, and the warnings
     */
    @Override public String toString() {
        String body = isAvailable() ? "value=" + value + ", stdDev=" + stdDev : "unavailable";
        return "UncertainResult[" + body + ", warnings=" + warnings() + "]";
    }

    /** Tells whether the output has a valid value and standard deviation.
     * @return false when the C library marked the output unavailable
     */
    public boolean isAvailable() { return (note & 255) != NOTE_UNAVAILABLE; }

    /** Tells whether the C library raised a near_limit warning.
     * @return true for a near_limit note
     */
    public boolean isNearLimit() { return (note & 255) == NOTE_NEAR_LIMIT; }

    /** Returns the 1-based input that caused a near_limit note.
     * @return the input position, or zero when no single input
     */
    public int nearLimitInput() { return isNearLimit() ? note >>> 8 : 0; }

    // The C header fixes this native signature and the static text lifetime.
    @SuppressWarnings("restricted")
    private void require() {
        if (isAvailable()) return;
        MemorySegment text = (MemorySegment) OutdoorSound.call("rm_outdoor_sound_note_text",
                FunctionDescriptor.of(ADDRESS, JAVA_INT), List.of(note));
        throw new OutdoorSoundException(OutdoorSoundException.Kind.UNAVAILABLE, 0, "",
                text.reinterpret(4096).getString(0));
    }

    /** Returns the value.
     * @return the value
     * @throws OutdoorSoundException with kind UNAVAILABLE when the output is unavailable
     */
    @Override public double value() { require(); return value; }

    /** Returns the standard deviation.
     * @return the standard deviation
     * @throws OutdoorSoundException with kind UNAVAILABLE when the output is unavailable
     */
    @Override public double stdDev() { require(); return stdDev; }

    /** Returns a copy of the gradient.
     * @return the partial derivatives, one for each input
     * @throws OutdoorSoundException with kind UNAVAILABLE when the output is unavailable
     */
    @Override public double[] gradient() { require(); return gradient.clone(); }
}
