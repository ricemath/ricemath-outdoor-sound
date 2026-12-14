# Go package outdoorsound

## Status

Every public sound function of the Rust crate has a pure Go port.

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

The module path is `github.com/ricemath/ricemath-outdoor-sound/go` and the package name is `outdoorsound`. It
needs Go 1.24 or newer and uses the standard library only. There are no third-party module dependencies.

The Go module is not published. Clone this repository and use a local `replace` line in your application's
`go.mod`, adjusting the path to your clone:

```gomod
require github.com/ricemath/ricemath-outdoor-sound/go v0.0.0

replace github.com/ricemath/ricemath-outdoor-sound/go => ../ricemath-outdoor-sound/go
```

Import the package with:

```go
import outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"
```

## API

Each sound function returns `(result, error)`. The generic type set `Float` is `~float32 | ~float64`: use
either precision, or a named type with that underlying type. For example,
`SaturationPressureRatio(float32(293.15))` returns a `float32`. Slices are `[]T`, points are `[2]T`, and
complex values are `Complex[T]`.

| Rust function | Go function | Result unit |
|---|---|---|
| `saturation_pressure_ratio` | `SaturationPressureRatio` | dimensionless |
| `molar_concentration_water_vapour` | `MolarConcentrationWaterVapour` | percent |
| `relaxation_frequency_oxygen` | `RelaxationFrequencyOxygen` | Hz |
| `relaxation_frequency_nitrogen` | `RelaxationFrequencyNitrogen` | Hz |
| `attenuation_coefficient` | `AttenuationCoefficient` | dB/m |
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
| `meteorological_correction` | `MeteorologicalCorrection` | dB |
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

Units are SI: frequency in Hz, temperature in K, pressure in Pa, distances and heights in m, sound speed in
m/s, gradient in 1/s and angles in radians. Relative humidity and molar concentration are in percent. Geometry
path functions accept any consistent length unit; wavelength and wavenumber must use that unit (m and rad/m in
SI). Flow resistivity is in Pa s/m². Impedance is normalized. Levels use sound power re 1 pW (line power per
metre) and sound pressure re 20 µPa, with the spreading model assuming `rho c = 400 rayl`. The complex time
convention is `exp(+i omega t)`; passive impedance has a negative imaginary part. Table coefficients and band
corrections are caller inputs. See the function comments for input domains and error conditions. The caller
checks the validity range of the underlying acoustic model.

## Errors

The two sentinels are `ErrInvalidInput` and `ErrNoValue`. Use `errors.Is(err, outdoorsound.ErrInvalidInput)`
or `errors.Is(err, outdoorsound.ErrNoValue)` to identify the variant, including through an error wrapped with
`%w`.

Use `errors.As` with a `var input *outdoorsound.InvalidInputError` or `var missing *outdoorsound.NoValueError`
to read the details. `InvalidInputError` has `Name` and `Reason`; `NoValueError` has `Reason`. Inputs are
checked in argument order, and the first invalid argument is named. Valid inputs can still produce a
`NoValueError`, such as a straight ray with no finite radius.

The error texts match Rust `Display`:

- `invalid input {name}: {reason}`
- `no value: {reason}`

A successful call returns a nil error. Check the error before using the result. The error example below uses
the first error row of `values.tsv`: `saturation_pressure_ratio(0)`, `InvalidInput:temperature`.

## Results and bits

The Go functions take the steps of the Rust code, including the stable forms for cancelling differences and
large inputs. The transcendental functions of Go's `math` package use different algorithms from Rust's `libm`.
Go computes the `float32` transcendental functions in `float64` and rounds back to `float32`. A Go result can
therefore differ from Rust in the last bits: results are not bit-identical to the Rust results.

The Go tests hold every result within the tolerance of each fixture row, using the same bounds as the Rust
tests. Route O checks `|y - o| <= k * eps * scale`; route X checks `|y - x| <= k * eps * scale + |x - o|`
where an X value exists. The fixture row supplies `k` and `scale`; `eps` is `2^-52` for `float64` and `2^-23`
for `float32`. Property tests also exercise limits and error ordering.

Products that feed a sum are written `T(x*y) + z`. The explicit rounding to `T` prevents an architecture from
fusing the product and sum into an FMA.

## Tests

The tests replay `tests/fixtures/values.tsv` and `tests/fixtures/values_f32.tsv` for all 25 sound functions,
including error rows. The executable examples use the first successful `values.tsv` row for each function.
`TestDocsGoHoldsTheExample` keeps the marked code and output below equal to `go/example_test.go`;
`TestDocsGoNamesEveryFunction` checks the API names against the port map in
`TestEveryRustFunctionHasAGoFunction`.

Run the complete repository check from the clone root with `nice -n 10 tools/gate.sh`. The Go steps use these
commands (from `go/` unless noted), with the module proxy disabled and the local Go toolchain:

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

`golangci-lint` reads `go/.golangci.yml` (the `.golangci.yml` in that working directory). The two formatters
must print nothing. Cross builds include big-endian linux/s390x; they build the package and do not execute
tests on those platforms. The gate skips missing Go tools explicitly. Without a C compiler it runs the Go
tests without the race detector, with `CGO_ENABLED=0`.

For just the document and examples, run:

```sh
cd go && go test -race -run 'Example|Docs' -v ./...
```

## Example

These snippets are function bodies from `go/example_test.go`. Put them in a function with imports `"fmt"`,
`"errors"` (for the error snippet), and `outdoorsound "github.com/ricemath/ricemath-outdoor-sound/go"`. Values
print to 10 significant digits.

```go
ratio, err := outdoorsound.SaturationPressureRatio(100.0)
if err != nil {
	panic(err)
}
fmt.Printf("Saturation pressure ratio: %.10g\n", ratio)
```

```go
_, err := outdoorsound.SaturationPressureRatio(0.0)
fmt.Printf("Invalid input: %t\n", errors.Is(err, outdoorsound.ErrInvalidInput))
var input *outdoorsound.InvalidInputError
if errors.As(err, &input) {
	fmt.Printf("Argument: %s\nReason: %s\n", input.Name, input.Reason)
}
fmt.Printf("Error: %v\n", err)
```

<!-- expected output of go/example_test.go -->

```text
Saturation pressure ratio: 2.223511691e-20
Invalid input: true
Argument: temperature
Reason: must be greater than 0
Error: invalid input temperature: must be greater than 0
```
