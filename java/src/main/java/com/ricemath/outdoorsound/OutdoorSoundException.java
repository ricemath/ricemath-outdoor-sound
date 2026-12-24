package com.ricemath.outdoorsound;

import java.lang.foreign.MemorySegment;
import static java.lang.foreign.ValueLayout.JAVA_DOUBLE;
import static java.lang.foreign.ValueLayout.JAVA_INT;
import static java.lang.foreign.ValueLayout.JAVA_LONG;

/** A calculation rejected by the C library. Text and numeric details are Java copies.
 * Unsigned C counters retain their 64-bit representation in Java longs.
 */
public final class OutdoorSoundException extends RuntimeException {
    private static final long serialVersionUID = 1L;

    /** C error kinds. */
    public enum Kind {
        /** Successful status (used only by the query). */ OK,
        /** An argument is outside its domain. */ INVALID_INPUT,
        /** Valid inputs yielded no finite result. */ NO_VALUE,
        /** A C pointer was null. */ NULL_POINTER,
        /** The C boundary caught a panic. */ PANIC,
        /** Unrecognized failure. */ UNKNOWN_ERROR,
        /** A standard deviation is negative, infinite or NaN. */ BAD_STD_DEV,
        /** The correlation matrix is not valid. */ BAD_CORRELATION,
        /** The uncertainty of an output is not available. */ UNAVAILABLE;

        static Kind fromCode(int code) {
            return code >= 0 && code < values().length ? values()[code] : UNKNOWN_ERROR;
        }
    }

    /** Copied C detail: kind. */
    private final Kind kind;
    /** Copied C detail: set. */
    private final int set;
    /** Copied C detail: parameterPosition. */
    private final int parameterPosition;
    /** Copied C detail: expected. */
    private final long expected;
    /** Copied C detail: found. */
    private final long found;
    /** Copied C detail: index. */
    private final long index;
    /** Copied C detail: expectedValue. */
    private final double expectedValue;
    /** Copied C detail: foundValue. */
    private final double foundValue;
    /** Copied C detail: field. */
    private final String field;
    /** Copied C detail: reason. */
    private final String reason;

    OutdoorSoundException(MemorySegment detail) {
        super(Kind.fromCode(detail.get(JAVA_INT, 0) & 255) + ": "
                + detail.asSlice(48, 32).getString(0) + ": " + detail.asSlice(80, 128).getString(0));
        int code = detail.get(JAVA_INT, 0);
        kind = Kind.fromCode(code & 255);
        parameterPosition = code >>> 8;
        set = detail.get(JAVA_INT, 4);
        expected = detail.get(JAVA_LONG, 8);
        found = detail.get(JAVA_LONG, 16);
        index = detail.get(JAVA_LONG, 24);
        expectedValue = detail.get(JAVA_DOUBLE, 32);
        foundValue = detail.get(JAVA_DOUBLE, 40);
        field = detail.asSlice(48, 32).getString(0);
        reason = detail.asSlice(80, 128).getString(0);
    }

    OutdoorSoundException(Kind kind, int parameterPosition, String field, String reason) {
        super(kind + ": " + field + ": " + reason);
        this.kind = kind;
        this.parameterPosition = parameterPosition;
        this.field = field;
        this.reason = reason;
        set = 0;
        expected = 0;
        found = 0;
        index = 0;
        expectedValue = 0;
        foundValue = 0;
    }

    /** Returns the C failure kind.
     * @return the kind */
    public Kind kind() { return kind; }
    /** Returns the C numeric presence bits.
     * @return the bit mask */
    public int set() { return set; }
    /** Returns the one-based C parameter position, or zero if unknown.
     * @return the position */
    public int parameterPosition() { return parameterPosition; }
    /** Returns the expected count, meaningful when present.
     * @return the count bits */
    public long expected() { return expected; }
    /** Returns the found count, meaningful when present.
     * @return the count bits */
    public long found() { return found; }
    /** Returns the failing index, meaningful when present.
     * @return the index bits */
    public long index() { return index; }
    /** Returns the expected numeric value, meaningful when present.
     * @return the value */
    public double expectedValue() { return expectedValue; }
    /** Returns the found numeric value, meaningful when present.
     * @return the value */
    public double foundValue() { return foundValue; }
    /** Returns the failing C argument name.
     * @return the field */
    public String field() { return field; }
    /** Returns the C explanation.
     * @return the reason */
    public String reason() { return reason; }
    /** Tests presence of the expected count.
     * @return whether present */
    public boolean hasExpected() { return (set & 1) != 0; }
    /** Tests presence of the found count.
     * @return whether present */
    public boolean hasFound() { return (set & 2) != 0; }
    /** Tests presence of the index.
     * @return whether present */
    public boolean hasIndex() { return (set & 4) != 0; }
    /** Tests presence of the expected value.
     * @return whether present */
    public boolean hasExpectedValue() { return (set & 8) != 0; }
    /** Tests presence of the found value.
     * @return whether present */
    public boolean hasFoundValue() { return (set & 16) != 0; }
}
