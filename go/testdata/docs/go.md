# Go package outdoorsound

This file holds the developer notes. The user page, with one section for each function, is [go/README.md](../go/README.md).

## Status

| Part | Content | Status |
|---|---|---|
| 1 | Package, float types, errors and fixture helpers | done |
| 2 | Atmospheric absorption | done |
| 3 | Impedance and plane-wave reflection | done |
| 4 | Two-ray ground effect | done |
| 5 | Barriers and combination equations | done |
| 6 | Refraction and spreading; all 25 functions | done |
| 7 | Document, checked examples and README link | done |

## Use

Module `ricemath.com/outdoor-sound`, package `outdoorsound`: Go 1.24 or newer, standard library only.

The Go module is not published. Clone this repository and use a local `replace` line in your application's `go.mod`, adjusting the path to your clone:

```gomod
require ricemath.com/outdoor-sound v0.0.0

replace ricemath.com/outdoor-sound => ../ricemath-outdoor-sound/go
```

## API

Each sound function returns `(result, error)`. `Float` is `~float32 | ~float64`, including named types with either underlying type. Slices are `[]T`,
points are `[2]T`, and complex values are `Complex[T]`.

| Rust function | Go function | Result unit |
|---|---|---|
| `saturation_pressure_ratio` | `SaturationPressureRatio` | dimensionless Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `molar_concentration_water_vapour` | `MolarConcentrationWaterVapour` | percent |
| `relaxation_frequency_oxygen` | `RelaxationFrequencyOxygen` | Hz Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `relaxation_frequency_nitrogen` | `RelaxationFrequencyNitrogen` | Hz Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `attenuation_coefficient` | `AttenuationCoefficient` | dB/m Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `point_source_level` | `PointSourceLevel` | dB |
| `divergence_between` | `DivergenceBetween` | dB |
| `line_source_level` | `LineSourceLevel` | dB |
| `finite_line_source_level` | `FiniteLineSourceLevel` | dB |
| `delany_bazley_impedance` | `DelanyBazleyImpedance` | dimensionless complex impedance |
| `plane_wave_reflection_coefficient` | `PlaneWaveReflectionCoefficient` | dimensionless complex coefficient |
| `path_length_difference` | `PathLengthDifference` | length |
| `specular_cos_angle` | `SpecularCosAngle` | dimensionless |
| `two_ray_excess_attenuation` | `TwoRayExcessAttenuation` | dB |
| `barrier_path_difference` | `BarrierPathDifference` | signed length |
| `fresnel_number` | `FresnelNumber` | dimensionless |
| `barrier_attenuation` | `BarrierAttenuation` | dB |
| `kurze_anderson_attenuation` | `KurzeAndersonAttenuation` | dB |
| `ray_radius_of_curvature` | `RayRadiusOfCurvature` | m |
| `ray_height` | `RayHeight` | m |
| `shadow_zone_distance` | `ShadowZoneDistance` | m |
| `receiver_level` | `ReceiverLevel` | dB |
| `meteorological_correction` | `MeteorologicalCorrection` | dB Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `a_weighted_level` | `AWeightedLevel` | dB |
| `ground_attenuation_alternative` | `GroundAttenuationAlternative` | dB |

| Rust type, constructor or error variant | Go name |
|---|---|
| `Float` | `Float` |
| `f32`, `f64` | `float32`, `float64` |
| `Complex<T>` with `re`, `im` | `Complex[T]` with `Re`, `Im` |
| `Complex::new` | `NewComplex` |
| `Error` / `Result<T, Error>` | `error` / `(T, error)` |
| `Error::InvalidInput { name, reason }` | `*InvalidInputError { Name, Reason }`, `ErrInvalidInput` |
| `Error::NoValue { reason }` | `*NoValueError { Reason }`, `ErrNoValue` |

Units are SI: frequency in Hz, temperature in K, pressure in Pa, distances and heights in m, sound speed in m/s, gradient in 1/s and angles in
radians. Relative humidity and molar concentration are in percent. Geometry path functions accept any consistent length unit; wavelength and
wavenumber must use that unit (m and rad/m in SI). Flow resistivity is in Pa s/m². Impedance is normalized. Levels use sound power re 1 pW (line power
per metre) and sound pressure re 20 µPa, with the spreading model assuming `rho c = 400 rayl`. The complex time convention is `exp(+i omega t)`;
passive impedance has a negative imaginary part. Table coefficients and band corrections are caller inputs. See the function comments for input
domains and error conditions. The caller checks the validity range of the underlying acoustic model.

## Errors

Use `errors.Is` with `outdoorsound.ErrInvalidInput` or `outdoorsound.ErrNoValue` to identify the variant, also through `%w` wrappers.
Use `errors.As` with `var input *outdoorsound.InvalidInputError` or `var missing *outdoorsound.NoValueError` to read details.
`InvalidInputError` holds `Name` and `Reason`; `NoValueError` holds `Reason`. Checks name the first invalid argument in argument order.
Valid inputs can produce `NoValueError`, such as a straight ray with no finite radius.

The error texts match Rust `Display`:

- `invalid input {name}: {reason}`
- `no value: {reason}`

A successful call returns a nil error. Check the error before using the result. The error example below uses the first error row of `values.tsv`:
`saturation_pressure_ratio(0)`, `InvalidInput:temperature`.

## Results and bits

The Go functions take the steps of the Rust code, including the stable forms for cancelling differences and large inputs. The transcendental functions
of Go's `math` package use different algorithms from Rust's `libm`. Go computes the `float32` transcendental functions in `float64` and rounds back to
`float32`. A Go result can therefore differ from Rust in the last bits: results are not bit-identical to the Rust results.

The Go tests hold every result within each fixture row’s tolerance, using the same bounds as the Rust tests.
Route O checks `|y - o| <= k * eps * scale`; route X checks `|y - x| <= k * eps * scale + |x - o|` where X exists.
Rows supply `k` and `scale`; `eps` is `2^-52` for `float64`, `2^-23` for `float32`. Properties check limits and error ordering.

Products that feed a sum are written `T(x*y) + z`. The explicit rounding to `T` prevents an architecture from fusing the product and sum into an FMA.

## Tests

Tests replay `tests/fixtures/values.tsv` and `tests/fixtures/values_f32.tsv` for all 25 functions and errors. Examples use each function’s first
successful `values.tsv` row. `TestDocsGoHoldsTheExample` checks the marked code and output against `go/example_test.go`;
`TestDocsGoNamesEveryFunction` checks API names against the map in `TestEveryRustFunctionHasAGoFunction`.

Run `nice -n 10 tools/gate.sh` from the clone root. Its Go steps run these commands from `go/`, using the local toolchain with the proxy disabled:

```sh
go build ./...
go vet ./...
gofumpt -l .
goimports -l .
staticcheck ./...
golangci-lint run ./...
CGO_ENABLED=1 go test -race -count=1 ./...
CGO_ENABLED=1 go test -run '^$' -bench . -benchtime 1x ./...
for pair in linux/arm64 darwin/arm64 windows/amd64 js/wasm linux/s390x; do
    CGO_ENABLED=0 GOOS=${pair%/*} GOARCH=${pair#*/} go build ./...
done
CGO_ENABLED=0 GOOS=linux GOARCH=s390x go vet ./...
```

`golangci-lint` reads `go/.golangci.yml`. Both formatters must print nothing. Cross builds include big-endian linux/s390x and do not run tests.
The gate explicitly skips missing Go tools; without a C compiler, it runs tests without the race detector, with `CGO_ENABLED=0`.

For just the document and examples, run:

```sh
cd go && go test -race -run 'Example|Docs' -v ./...
```

## Example

These snippets are function bodies from `go/example_test.go`. Put them in a function with imports `"fmt"`, `"errors"` (for the error snippet), and
`outdoorsound "ricemath.com/outdoor-sound"`. Values print to 10 significant digits.

```go
level, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
if err != nil {
	panic(err)
}
fmt.Printf("Receiver level: %.10g dB\n", level)
```

```go
_, err := outdoorsound.PointSourceLevel(100.0, 1.0, 0.0)
fmt.Printf("Invalid input: %t\n", errors.Is(err, outdoorsound.ErrInvalidInput))
var input *outdoorsound.InvalidInputError
if errors.As(err, &input) {
	fmt.Printf("Argument: %s\nReason: %s\n", input.Name, input.Reason)
}
fmt.Printf("Error: %v\n", err)
```

<!-- expected output of go/example_test.go -->

```text
Receiver level: 55.02850127 dB
Invalid input: true
Argument: distance
Reason: must be greater than 0
Error: invalid input distance: must be greater than 0
```

## Numbers with an uncertainty

Each function has a `U` form that takes `Measured` inputs (a value and a standard deviation) and returns an `Uncertain` result, and a `Propagate`
form that also returns the gradient. The plain calls do not change: their signatures, errors, return types and result bits stay as they were. The
`U` form gives the same value, with the bits of the plain result, plus a standard deviation. The example calls the plain function and the `U`
function with the same inputs. It is the body of `ExamplePointSourceLevelU` in `go/example_test.go`.

```go
plain, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
if err != nil {
	panic(err)
}
u, err := outdoorsound.PointSourceLevelU(outdoorsound.Measured[float64]{Value: 100.0, StdDev: 0.0}, outdoorsound.Measured[float64]{Value: 1.0, StdDev: 0.0}, outdoorsound.Measured[float64]{Value: 50.0, StdDev: 0.5})
if err != nil {
	panic(err)
}
fmt.Printf("Plain: %.10g\n", plain)
fmt.Printf("Value: %.10g\n", u.Value)
fmt.Printf("Standard deviation: %.6g\n", u.StdDev)
```

<!-- expected output of ExampleSaturationPressureRatioU -->

```text
Plain: 55.02850127
Value: 55.02850127
Standard deviation: 0.0868589
```

The tests replay every row of `tests/data/uncertain_reference.tsv` (copied unchanged to `go/testdata/uncertain_reference.tsv`, with a byte-equality
test) for all functions with a `Propagate` form.
