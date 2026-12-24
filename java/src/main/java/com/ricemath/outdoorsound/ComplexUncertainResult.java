package com.ricemath.outdoorsound;

import java.util.ArrayList;
import java.util.List;

/** A complex output of an uncertainty propagation.
 * @param re the real part with its gradient
 * @param im the imaginary part with its gradient
 */
public record ComplexUncertainResult(UncertainResult re, UncertainResult im) {
    /** Lists the warnings of both parts, without repeats.
     * @return the warning texts
     */
    public List<String> warnings() {
        var out = new ArrayList<String>(re.warnings());
        for (String w : im.warnings()) if (!out.contains(w)) out.add(w);
        return out;
    }

    /** Describes both parts and the warnings.
     * @return the text
     */
    @Override public String toString() {
        return "ComplexUncertainResult[re=" + re + ", im=" + im + ", warnings=" + warnings() + "]";
    }
}
