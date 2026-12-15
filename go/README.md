# Estimate outdoor sound with ricemath-outdoor-sound for Go

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#js) | [C (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#c) | [R (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#r) | [Perl (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#perl) | [Java (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#java) | [Ada (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
Engineers and programmers can use it to build noise tools.
For example, you can estimate how much a pump can be heard at a nearby house.
You supply the sound from the pump, the distances, and the air conditions.
You can then compare the result with a case that has a wall between the pump and the house.

This page tells you how to use the Go package `outdoorsound`. It has 25 sound functions and one helper type for complex numbers.
Each sound function returns a result and an error. Always check the error first.

## Install

The package needs Go 1.24 or newer. It runs on every platform that Go supports. It uses only the Go standard library.

The Go module is not yet on a public module proxy. Clone the repository. Then add a `replace` line to the `go.mod` file of your program. Change the path to match your clone:

```gomod
require github.com/ricemath/ricemath-outdoor-sound/go v0.0.0

replace github.com/ricemath/ricemath-outdoor-sound/go => ../ricemath-outdoor-sound/go
```

Import the package in your code:

```go
import outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
```

## Quick start

This program finds the air loss at 1000 Hz over a path of 50 m. It prints the loss in dB.

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	perMetre, err := outdoorsound.AttenuationCoefficient(1000.0, 293.15, 50.0, 101325.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Air loss: %.10g dB\n", perMetre*50.0)
}
```

Output:

```text
Air loss: 0.2332365937 dB
```

This program shows how to catch an error. A temperature of 0 K is not valid.

```go
package main

import (
	"errors"
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	_, err := outdoorsound.SaturationPressureRatio(0.0)
	fmt.Printf("Invalid input: %t\n", errors.Is(err, outdoorsound.ErrInvalidInput))
	var input *outdoorsound.InvalidInputError
	if errors.As(err, &input) {
		fmt.Printf("Argument: %s\nReason: %s\n", input.Name, input.Reason)
	}
	fmt.Printf("Error: %v\n", err)
}
```

Output:

```text
Invalid input: true
Argument: temperature
Reason: must be greater than 0
Error: invalid input temperature: must be greater than 0
```

## Functions

Every function takes the type parameter `T`, which is `float32` or `float64`. Go finds `T` from your arguments. Every argument of one call has the same `T`.

| Function | What it does |
|---|---|
| [`SaturationPressureRatio`](#saturationpressureratio) | Tells you how much water vapour the air can hold at a given temperature. |
| [`MolarConcentrationWaterVapour`](#molarconcentrationwatervapour) | Tells you what share of the air molecules are water. |
| [`RelaxationFrequencyOxygen`](#relaxationfrequencyoxygen) | Tells you the frequency that describes how oxygen takes up sound energy. |
| [`RelaxationFrequencyNitrogen`](#relaxationfrequencynitrogen) | Tells you the frequency that describes how nitrogen takes up sound energy. |
| [`AttenuationCoefficient`](#attenuationcoefficient) | Tells you how much sound the air removes per metre at one frequency. |
| [`PointSourceLevel`](#pointsourcelevel) | Tells you the sound level at a chosen distance from a small source. |
| [`DivergenceBetween`](#divergencebetween) | Tells you how much the level from a small source drops when the listener moves. |
| [`LineSourceLevel`](#linesourcelevel) | Tells you the sound level beside a very long line of sources. |
| [`FiniteLineSourceLevel`](#finitelinesourcelevel) | Tells you the sound level beside a line of sources with two ends. |
| [`DelanyBazleyImpedance`](#delanybazleyimpedance) | Estimates how a porous ground surface responds to sound. |
| [`PlaneWaveReflectionCoefficient`](#planewavereflectioncoefficient) | Tells you how much of a wave a ground surface reflects and how its timing changes. |
| [`PathLengthDifference`](#pathlengthdifference) | Tells you how much farther sound travels when it reflects from flat ground. |
| [`SpecularCosAngle`](#specularcosangle) | Tells you the angle measure needed to calculate a flat ground reflection. |
| [`TwoRayExcessAttenuation`](#tworayexcessattenuation) | Tells you how a ground reflection changes the sound level at a listener. |
| [`BarrierPathDifference`](#barrierpathdifference) | Tells you how much farther sound must travel over a wall edge. |
| [`FresnelNumber`](#fresnelnumber) | Tells you how large the detour over an edge is compared with a sound wave. |
| [`BarrierAttenuation`](#barrierattenuation) | Estimates how much a barrier reduces sound at the listener. |
| [`KurzeAndersonAttenuation`](#kurzeandersonattenuation) | Estimates the sound reduction from a screen. |
| [`RayRadiusOfCurvature`](#rayradiusofcurvature) | Tells you how tightly a sound path bends when sound speed changes steadily with height. |
| [`RayHeight`](#rayheight) | Tells you how far a sound path rises or falls at a chosen distance. |
| [`ShadowZoneDistance`](#shadowzonedistance) | Tells you where direct sound stops reaching the ground-level region in the upward-bending model. |
| [`ReceiverLevel`](#receiverlevel) | Tells you the level left at the listener after the losses you supply. |
| [`MeteorologicalCorrection`](#meteorologicalcorrection) | Tells you the weather correction for a source and listener at a chosen distance. |
| [`AWeightedLevel`](#aweightedlevel) | Combines sound levels from several frequency bands into one level adjusted for human hearing. |
| [`GroundAttenuationAlternative`](#groundattenuationalternative) | Estimates the sound reduction due to ground with a simple height-and-distance model. |

The type `Complex[T]` holds a complex number. It has the fields `Re` and `Im`. Make one with `outdoorsound.NewComplex(re, im)`. This helper does not check its input and gives no error.

Not in this language: new from_f64 to_f64 abs min max sqrt exp exp_m1 ln ln_1p log10 exp10 powf sin cos tanh atan2 hypot is_nan is_finite

### `SaturationPressureRatio`

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `func SaturationPressureRatio[T Float](temperature T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `temperature` | `T` | K | air temperature | finite and greater than 0 |

**Result:** A value of type `T`. Saturation pressure divided by 101325 Pa, with no unit.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.SaturationPressureRatio(293.15)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 0.0230607496
```

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### `MolarConcentrationWaterVapour`

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `func MolarConcentrationWaterVapour[T Float](relativeHumidity T, temperature T, pressure T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `relativeHumidity` | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

**Result:** A value of type `T`. Water vapour molar concentration, in percent.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.MolarConcentrationWaterVapour(50.0, 293.15, 101325.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 1.15303748
```

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `RelaxationFrequencyOxygen`

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `func RelaxationFrequencyOxygen[T Float](molarConcentration T, pressure T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molarConcentration` | `T` | % | water molecule share | finite and at least 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

**Result:** A value of type `T`. Oxygen relaxation frequency, in Hz.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.RelaxationFrequencyOxygen(1.0, 101325.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 29648.73041
```

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `RelaxationFrequencyNitrogen`

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `func RelaxationFrequencyNitrogen[T Float](molarConcentration T, temperature T, pressure T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molarConcentration` | `T` | % | water molecule share | finite and at least 0 |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

**Result:** A value of type `T`. Nitrogen relaxation frequency, in Hz.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.RelaxationFrequencyNitrogen(1.0, 293.15, 101325.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 289
```

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `AttenuationCoefficient`

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `func AttenuationCoefficient[T Float](frequency T, temperature T, relativeHumidity T, pressure T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `T` | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `relativeHumidity` | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

**Result:** A value of type `T`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.AttenuationCoefficient(1000.0, 293.15, 50.0, 101325.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 0.004664731874
```

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

## Spreading

### `PointSourceLevel`

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `func PointSourceLevel[T Float](soundPowerLevel T, directivityFactor T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | `T` | dB re 1 pW | source sound power level | any finite value |
| `directivityFactor` | `T` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

**Result:** A value of type `T`. Sound pressure level in dB re 20 micropascals.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 55.02850127
```

**Method:** Uses spherical spreading with the supplied directivity factor.

### `DivergenceBetween`

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `func DivergenceBetween[T Float](referenceDistance T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `referenceDistance` | `T` | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

**Result:** A value of type `T`. Spreading loss in dB; negative when the new distance is smaller.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.DivergenceBetween(10.0, 50.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 13.97940009
```

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `LineSourceLevel`

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `func LineSourceLevel[T Float](soundPowerLevel T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `T` | m | perpendicular distance to the line | finite and greater than 0 |

**Result:** A value of type `T`. Sound pressure level in dB re 20 micropascals.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.LineSourceLevel(80.0, 30.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 59.20818754
```

**Method:** Adds the sound energy of an infinite line of independent point sources.

### `FiniteLineSourceLevel`

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `func FiniteLineSourceLevel[T Float](soundPowerLevel T, distance T, start T, end T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `T` | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `T` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `T` | m | second endpoint in the same coordinates | finite and greater than `start` |

**Result:** A value of type `T`. Sound pressure level in dB re 20 micropascals.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.FiniteLineSourceLevel(80.0, 30.0, -50.0, 50.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 57.3769496
```

**Method:** Adds the sound energy over the segment using a stable angle difference.

## Ground reflection

### `DelanyBazleyImpedance`

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `func DelanyBazleyImpedance[T Float](frequency T, flowResistivity T) (Complex[T], error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `T` | Hz | sound frequency | finite and greater than 0 |
| `flowResistivity` | `T` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

**Result:** Complex normalized ground impedance, with no unit. The type is `Complex[T]`: `Re` is the real part and `Im` is the imaginary part.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.DelanyBazleyImpedance(500.0, 20000.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Re: %.10g\nIm: %.10g\n", result.Re, result.Im)
}
```

Output:

```text
Re: 1.812139889
Im: -1.13514347
```

**Method:** Uses the one-parameter Delany-Bazley ground model.

### `PlaneWaveReflectionCoefficient`

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `func PlaneWaveReflectionCoefficient[T Float](impedance Complex[T], cosAngle T) (Complex[T], error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `impedance` | `Complex[T]` | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cosAngle` | `T` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

**Result:** Complex reflection coefficient, with no unit. The type is `Complex[T]`: `Re` is the real part and `Im` is the imaginary part.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.PlaneWaveReflectionCoefficient(outdoorsound.NewComplex(3.0, -2.0), 0.3)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Re: %.10g\nIm: %.10g\n", result.Re, result.Im)
}
```

Output:

```text
Re: 0.04282115869
Im: -0.3022670025
```

**Method:** Uses the plane-wave impedance relation with stable complex division.

## Ground paths

### `PathLengthDifference`

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `func PathLengthDifference[T Float](sourceHeight T, receiverHeight T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | `T` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** A value of type `T`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.PathLengthDifference(1.5, 1.5, 10.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 0.4403065089
```

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `SpecularCosAngle`

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `func SpecularCosAngle[T Float](sourceHeight T, receiverHeight T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | `T` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** A value of type `T`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.SpecularCosAngle(1.5, 1.5, 10.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 0.2873478856
```

**Method:** Uses the source and receiver heights and the reflected path length.

### `TwoRayExcessAttenuation`

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `func TwoRayExcessAttenuation[T Float](sourceHeight T, receiverHeight T, distance T, wavenumber T, reflection Complex[T]) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | `T` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `T` | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `Complex[T]` | no unit | complex reflected-wave coefficient | each part can be any finite value |

**Result:** A value of type `T`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**Errors:** An input breaks a limit above, the waves cancel exactly, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.TwoRayExcessAttenuation(1.5, 1.5, 50.0, 9.2, outdoorsound.NewComplex(0.5, -0.2))
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: -2.229089805
```

**Method:** Adds the direct and reflected complex waves using a stable path difference.

## Barriers

### `BarrierPathDifference`

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `func BarrierPathDifference[T Float](source [2]T, edge [2]T, receiver [2]T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source` | `[2]T` | m | source coordinates `[x, y]` | each coordinate finite |
| `edge` | `[2]T` | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| `receiver` | `[2]T` | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |

**Result:** A value of type `T`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.BarrierPathDifference([2]float64{0, 1}, [2]float64{20, 4}, [2]float64{50, 1.5})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 0.3252349256
```

**Method:** Uses cross products to avoid loss of precision near the direct line.

### `FresnelNumber`

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `func FresnelNumber[T Float](pathDifference T, wavelength T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `pathDifference` | `T` | m | signed extra path length | any finite value |
| `wavelength` | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

**Result:** A value of type `T`. Signed Fresnel number, with no unit; negative values are retained.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.FresnelNumber(0.4, 0.686)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 1.166180758
```

**Method:** Scales the path difference by the wavelength.

### `BarrierAttenuation`

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `func BarrierAttenuation[T Float](pathDifference T, wavelength T, c2 T, c3 T, meteorologicalFactor T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `pathDifference` | `T` | m | signed extra path length | any finite value |
| `wavelength` | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorologicalFactor` | `T` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

**Result:** A value of type `T`. Barrier attenuation in dB; no upper limit is applied.

**Errors:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.BarrierAttenuation(0.4, 0.686, 20.0, 40.0, 1.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 26.71609976
```

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `KurzeAndersonAttenuation`

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `func KurzeAndersonAttenuation[T Float](fresnelNumber T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `fresnelNumber` | `T` | no unit | extra path measure relative to the wavelength | finite and at least 0 |

**Result:** A value of type `T`. Barrier attenuation in dB; the value at zero is 5 dB.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.KurzeAndersonAttenuation(1.2)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 13.84519435
```

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

## Bent sound paths

### `RayRadiusOfCurvature`

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `func RayRadiusOfCurvature[T Float](soundSpeed T, gradient T, launchAngle T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundSpeed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |
| `launchAngle` | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

**Result:** A value of type `T`. Ray radius in m.

**Errors:** An input breaks a limit above, the gradient is zero, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.RayRadiusOfCurvature(343.0, -0.1, 0.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 3430
```

**Method:** Uses the circular ray relation for a linear sound speed profile.

### `RayHeight`

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `func RayHeight[T Float](soundSpeed T, gradient T, launchAngle T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundSpeed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |
| `launchAngle` | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `T` | m | horizontal distance from the launch point | finite and at least 0 |

**Result:** A value of type `T`. Ray height relative to the launch point in m; it can be negative.

**Errors:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.RayHeight(343.0, -0.1, 0.0, 100.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 1.458035841
```

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `ShadowZoneDistance`

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `func ShadowZoneDistance[T Float](sourceHeight T, receiverHeight T, soundSpeed T, gradient T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | `T` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `T` | m | receiver height above ground | finite and at least 0 |
| `soundSpeed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |

**Result:** A value of type `T`. Start distance of the shadow zone in m.

**Errors:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.ShadowZoneDistance(2.0, 1.5, 343.0, -0.1)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 218.5438741
```

**Method:** Uses the limiting circular rays for a linear sound speed profile.

## Combined sound levels

### `ReceiverLevel`

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `func ReceiverLevel[T Float](soundPowerLevel T, directivityCorrection T, attenuations []T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | `T` | dB re 1 pW | source sound power level | any finite value |
| `directivityCorrection` | `T` | dB | level change in the receiver direction | any finite value |
| `attenuations` | `[]T` | dB | list of level losses | each entry finite, including negative values; an empty list is valid |

**Result:** A value of type `T`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.ReceiverLevel(100.0, 3.0, []float64{34, 2, 1.5})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 65.5
```

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `MeteorologicalCorrection`

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `func MeteorologicalCorrection[T Float](c0 T, sourceHeight T, receiverHeight T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `c0` | `T` | dB | caller-supplied weather constant | finite and at least 0 |
| `sourceHeight` | `T` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** A value of type `T`. Weather correction in dB.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.MeteorologicalCorrection(2.0, 2.0, 1.5, 200.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 1.65
```

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `AWeightedLevel`

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `func AWeightedLevel[T Float](bandLevels []T, aCorrections []T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `bandLevels` | `[]T` | dB | nonempty list of sound levels | each entry finite |
| `aCorrections` | `[]T` | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |

**Result:** A value of type `T`. Combined A-weighted level in dB, with the same reference as the band levels.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.AWeightedLevel([]float64{60, 55, 50}, []float64{-26.2, -8.6, 0})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 51.64502799
```

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `GroundAttenuationAlternative`

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `func GroundAttenuationAlternative[T Float](meanHeight T, distance T) (T, error)`. Pass `float32` or `float64` values. Check the error before you use the result.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `meanHeight` | `T` | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

**Result:** A value of type `T`. Ground attenuation in dB, at least 0.

**Errors:** An input breaks a limit above, or the result is not finite. The function returns `*InvalidInputError` when an input breaks a limit in the table. Its `Name` field names the first bad argument, and `Reason` says why. Change that input to a value inside the limit. The function returns `*NoValueError` when valid inputs have no finite result. Then change the input values so that the case does not occur. Test for the kind with `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)`. Read the details with `errors.As`.

**Example:**

```go
package main

import (
	"fmt"

	outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
)

func main() {
	result, err := outdoorsound.GroundAttenuationAlternative(1.5, 200.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Result: %.10g\n", result)
}
```

Output:

```text
Result: 4.5225
```

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Complex numbers

## Errors

Every sound function returns `(result, error)`. A good call returns a nil error. On error, do not use the result.

There are two kinds of error:

- `*InvalidInputError` has the fields `Name` and `Reason`. It means that an input is not valid. The check names the first bad argument in argument order.
- `*NoValueError` has the field `Reason`. It means that the inputs are valid, but the quantity has no finite value. One case is a straight ray that has no finite radius.

Use `errors.Is(err, outdoorsound.ErrInvalidInput)` or `errors.Is(err, outdoorsound.ErrNoValue)` to find the kind. It also works when you wrap the error with `%w`. Use `errors.As` to read the fields. The error text is `invalid input {name}: {reason}` or `no value: {reason}`.

## Number types

The functions use the type parameter `Float`, which is `~float32 | ~float64`. Named types that are based on `float32` or `float64` also work. Slices are `[]T`. Points are `[2]T`. Complex values are `Complex[T]`. Use `float64` unless you must save memory.

Units are SI. Frequency is in Hz, temperature is in K, and pressure is in Pa. Distances and heights are in m. Sound speed is in m/s. The speed gradient is in 1/s. Angles are in radians. Humidity and molar concentration are in percent. Flow resistivity is in Pa s/m². Levels are in dB. Sound power is relative to 1 pW. Sound pressure is relative to 20 µPa. Impedance has no unit. A passive ground has an impedance with a negative imaginary part.

## Accuracy

Go and Rust use different algorithms for functions such as `exp` and `log`. A Go result can differ from a Rust result in the last bits. The results are not bit-identical. A `float32` call is computed in `float64` and rounded back to `float32`.

The library checks each result against reference values. You must still check that the physical model is valid for your case. Table coefficients and band corrections are inputs that you supply.

## Release notes

- 0.1.0: first release. The Go package has all 25 sound functions and the `Complex[T]` type.

## Help

Report a problem or ask a question in the issue tracker of the repository at https://github.com/ricemath/ricemath-outdoor-sound. Say which function you called, the input values, and the result or error that you got.

## Technical notes

The tests in the `go/` folder replay reference values for all 25 functions, and they check the examples on this page. Run `go test ./...` in the `go/` folder to run them. The file `docs/go.md` has the full developer notes.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
