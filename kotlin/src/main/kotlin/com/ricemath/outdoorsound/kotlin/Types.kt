// DO NOT EDIT. Written by tools/gen_kotlin.py from the Java sources.
// Run: python3 tools/gen_kotlin.py

package com.ricemath.outdoorsound.kotlin

/** A measured input: a value and its standard deviation. */
typealias Measured = com.ricemath.outdoorsound.Measured

/** One output with its value, standard deviation, note and gradient. */
typealias UncertainResult = com.ricemath.outdoorsound.UncertainResult

/** A complex output: the parts re and im, each an UncertainResult. */
typealias ComplexUncertainResult = com.ricemath.outdoorsound.ComplexUncertainResult

/** The error of a rejected calculation. */
typealias OutdoorSoundException = com.ricemath.outdoorsound.OutdoorSoundException

/** The kind of an error. */
typealias ErrorKind = com.ricemath.outdoorsound.OutdoorSoundException.Kind

/** A double precision complex result. */
typealias Complex = com.ricemath.outdoorsound.OutdoorSound.Complex

/** A single precision complex result. */
typealias ComplexF32 = com.ricemath.outdoorsound.OutdoorSound.ComplexF32
