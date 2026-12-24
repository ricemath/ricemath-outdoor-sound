package com.ricemath.outdoorsound;

/** A complex output of an uncertainty propagation.
 * @param re the real part with its gradient
 * @param im the imaginary part with its gradient
 */
public record ComplexUncertainResult(UncertainResult re, UncertainResult im) { }
