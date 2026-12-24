package outdoorsound

import (
	"bytes"
	"errors"
	"math"
	"os"
	"regexp"
	"strconv"
	"strings"
	"testing"
)

type propFn = func(v, s []float64, r [][]float64) (Propagated[float64], error)

// rows maps a function name of tests/data/uncertain_reference.tsv to its Propagate call and its plain call.
func complexPart(isIm bool, f func(v, s []float64, r [][]float64) (PropagatedComplex[float64], error)) propFn {
	return func(v, s []float64, r [][]float64) (Propagated[float64], error) {
		p, err := f(v, s, r)
		if isIm {
			return p.Im, err
		}
		return p.Re, err
	}
}

var smooth = map[string]propFn{
	"saturation_pressure_ratio":            SaturationPressureRatioPropagate[float64],
	"molar_concentration_water_vapour":     MolarConcentrationWaterVapourPropagate[float64],
	"relaxation_frequency_oxygen":          RelaxationFrequencyOxygenPropagate[float64],
	"relaxation_frequency_nitrogen":        RelaxationFrequencyNitrogenPropagate[float64],
	"attenuation_coefficient":              AttenuationCoefficientPropagate[float64],
	"fresnel_number":                       FresnelNumberPropagate[float64],
	"barrier_attenuation":                  BarrierAttenuationPropagate[float64],
	"barrier_path_difference":              BarrierPathDifferencePropagate[float64],
	"path_length_difference":               PathLengthDifferencePropagate[float64],
	"specular_cos_angle":                   SpecularCosAnglePropagate[float64],
	"two_ray_excess_attenuation":           TwoRayExcessAttenuationPropagate[float64],
	"delany_bazley_impedance.re":           complexPart(false, DelanyBazleyImpedancePropagate[float64]),
	"delany_bazley_impedance.im":           complexPart(true, DelanyBazleyImpedancePropagate[float64]),
	"plane_wave_reflection_coefficient.re": complexPart(false, PlaneWaveReflectionCoefficientPropagate[float64]),
	"plane_wave_reflection_coefficient.im": complexPart(true, PlaneWaveReflectionCoefficientPropagate[float64]),
	"ray_radius_of_curvature":              RayRadiusOfCurvaturePropagate[float64],
	"ray_height":                           RayHeightPropagate[float64],
	"shadow_zone_distance":                 ShadowZoneDistancePropagate[float64],
	"kurze_anderson_attenuation":           KurzeAndersonAttenuationPropagate[float64],
	"meteorological_correction":            MeteorologicalCorrectionPropagate[float64],
	"ground_attenuation_alternative":       GroundAttenuationAlternativePropagate[float64],
	"point_source_level":                   PointSourceLevelPropagate[float64],
	"divergence_between":                   DivergenceBetweenPropagate[float64],
	"line_source_level":                    LineSourceLevelPropagate[float64],
	"finite_line_source_level":             FiniteLineSourceLevelPropagate[float64],
}

func nums(t *testing.T, s string) []float64 {
	t.Helper()
	parts := strings.Split(s, ",")
	out := make([]float64, 0, len(parts))
	for _, f := range parts {
		x, err := strconv.ParseFloat(f, 64)
		if err != nil {
			t.Fatal(err)
		}
		out = append(out, x)
	}
	return out
}

// TestReferenceCopyIsByteIdentical keeps the standalone copy equal to the canonical table.
func TestReferenceCopyIsByteIdentical(t *testing.T) {
	copyData, err := os.ReadFile("testdata/uncertain_reference.tsv")
	if err != nil {
		t.Fatal(err)
	}
	canon, err := os.ReadFile("../tests/data/uncertain_reference.tsv")
	if err != nil {
		t.Skip("canonical file not present (standalone module)")
	}
	if !bytes.Equal(copyData, canon) {
		t.Error("go/testdata/uncertain_reference.tsv differs from tests/data/uncertain_reference.tsv")
	}
}

// TestDocsGoHoldsTheUncertainExample checks that docs/go.md has the uncertain example, after the plain one.
func TestDocsGoHoldsTheUncertainExample(t *testing.T) {
	doc := readDocFile(t, "docs/go.md")
	source := readDocFile(t, "go/example_test.go")
	m := regexp.MustCompile(`(?s)// uncertain-docs:start\n(.*?\n)\t// uncertain-docs:end`).FindStringSubmatch(source)
	if m == nil {
		t.Fatal("example_test.go: no uncertain-docs block")
	}
	code := unindentExample(m[1])
	if !strings.Contains(doc, "```go\n"+code+"```") {
		t.Errorf("docs/go.md: missing Go block:\n%s", code)
	}
	plain := strings.Index(doc, "## Example")
	later := strings.Index(doc, "## Numbers with an uncertainty")
	if plain < 0 || later < plain {
		t.Fatal("docs/go.md: the uncertainty section must come after the plain example")
	}
	if strings.Contains(strings.ToLower(doc[:later]), "uncertain") {
		t.Error("docs/go.md: uncertainty discussed before its section")
	}
	if !strings.Contains(doc[later:], "The plain calls do not change") {
		t.Error("docs/go.md: missing the statement that plain calls do not change")
	}
}

func closeTo(a, b, tol float64) bool { return math.Abs(a-b) <= tol*math.Max(math.Abs(b), 1e-300) }

func TestSmoothReferenceParity(t *testing.T) {
	data, err := os.ReadFile("testdata/uncertain_reference.tsv")
	if err != nil {
		t.Fatal(err)
	}
	seen := map[string]bool{}
	for _, line := range strings.Split(string(data), "\n") {
		if line == "" || strings.HasPrefix(line, "#") {
			continue
		}
		c := strings.Split(line, "\t")
		f, ok := smooth[c[0]]
		if !ok {
			t.Errorf("row for %s has no Go function", c[0])
			continue
		}
		seen[c[0]] = true
		v, s, g := nums(t, c[1]), nums(t, c[2]), nums(t, c[3])
		sd, perr := strconv.ParseFloat(c[4], 64)
		if perr != nil {
			t.Fatalf("bad standard deviation %q: %v", c[4], perr)
		}
		p, err := f(v, s, nil)
		if err != nil {
			t.Fatalf("%s: %v", c[0], err)
		}
		if len(p.Gradient) != len(g) {
			t.Fatalf("%s: gradient length %d", c[0], len(p.Gradient))
		}
		for i, got := range p.Gradient {
			if !(closeTo(got, g[i], 1e-9) || (g[i] == 0 && math.Abs(got) < 1e-12)) {
				t.Errorf("%s gradient %d: %v vs %v", c[0], i, got, g[i])
			}
		}
		if !closeTo(p.Output.StdDev, sd, 1e-9) {
			t.Errorf("%s std_dev %v vs %v", c[0], p.Output.StdDev, sd)
		}
	}
	for name := range smooth {
		if !seen[name] {
			t.Errorf("no reference row for %s", name)
		}
	}
}

// bits checks that the U value has the bits of the plain value, and that Propagate agrees with U.
func mm(v, s float64) Measured[float64] { return Measured[float64]{Value: v, StdDev: s} }

func checkU(t *testing.T, name string, u Uncertain[float64], err error, plain float64, perr error) {
	t.Helper()
	if err != nil || perr != nil {
		t.Fatalf("%s: %v %v", name, err, perr)
	}
	if math.Float64bits(u.Value) != math.Float64bits(plain) {
		t.Errorf("%s: bits differ", name)
	}
	if u.StdDev <= 0 {
		t.Errorf("%s: std_dev %v", name, u.StdDev)
	}
}

func TestUValuesHaveThePlainBits(t *testing.T) {
	m := mm
	check := func(name string, u Uncertain[float64], err error, plain float64, perr error) {
		t.Helper()
		checkU(t, name, u, err, plain, perr)
	}
	{
		u, err := SaturationPressureRatioU(m(293.15, 0.5))
		p, perr := SaturationPressureRatio(293.15)
		check("saturation", u, err, p, perr)
	}
	{
		u, err := MolarConcentrationWaterVapourU(m(50, 2), m(293.15, 0.5), Exact(101325.0))
		p, perr := MolarConcentrationWaterVapour(50.0, 293.15, 101325)
		check("molar", u, err, p, perr)
	}
	{
		u, err := RelaxationFrequencyOxygenU(m(1, 0.1), Exact(101325.0))
		p, perr := RelaxationFrequencyOxygen(1.0, 101325)
		check("oxygen", u, err, p, perr)
	}
	{
		u, err := RelaxationFrequencyNitrogenU(m(1, 0.1), m(293.15, 0.5), Exact(101325.0))
		p, perr := RelaxationFrequencyNitrogen(1.0, 293.15, 101325)
		check("nitrogen", u, err, p, perr)
	}
	{
		u, err := AttenuationCoefficientU(Exact(4000.0), m(283.15, 0.5), m(70, 2), Exact(101325.0))
		p, perr := AttenuationCoefficient(4000.0, 283.15, 70, 101325)
		check("attenuation", u, err, p, perr)
	}
	{
		u, err := FresnelNumberU(m(1, 0.05), m(0.5, 0.01))
		p, perr := FresnelNumber(1.0, 0.5)
		check("fresnel", u, err, p, perr)
	}
	{
		u, err := BarrierAttenuationU(m(1, 0.05), m(0.5, 0.01), m(20, 1), m(1, 0.1), m(0.9, 0.02))
		p, perr := BarrierAttenuation(1.0, 0.5, 20, 1, 0.9)
		check("barrier", u, err, p, perr)
	}
	{
		u, err := PathLengthDifferenceU(m(2, 0.1), m(2, 0.1), m(50, 0.5))
		p, perr := PathLengthDifference(2.0, 2, 50)
		check("path", u, err, p, perr)
	}
	{
		u, err := SpecularCosAngleU(m(2, 0.1), m(1, 0.1), m(50, 0.5))
		p, perr := SpecularCosAngle(2.0, 1, 50)
		check("cos", u, err, p, perr)
	}
}

func TestUValuesHaveThePlainBitsReflectionAndRay(t *testing.T) {
	m := mm
	check := func(name string, u Uncertain[float64], err error, plain float64, perr error) {
		t.Helper()
		checkU(t, name, u, err, plain, perr)
	}
	{
		u, err := TwoRayExcessAttenuationU(m(2, 0.1), m(1, 0.1), m(50, 0.5), Exact(3.0),
			MeasuredComplex[float64]{Re: m(0.5, 0.05), Im: m(-0.2, 0.05)})
		p, perr := TwoRayExcessAttenuation(2.0, 1, 50, 3, NewComplex(0.5, -0.2))
		check("two ray", u, err, p, perr)
	}
	{
		u, err := DelanyBazleyImpedanceU(m(1000, 10), m(1e6, 1e4))
		p, perr := DelanyBazleyImpedance(1000.0, 1e6)
		check("delany re", u.Re, err, p.Re, perr)
		check("delany im", u.Im, err, p.Im, perr)
	}
	{
		u, err := PlaneWaveReflectionCoefficientU(MeasuredComplex[float64]{Re: m(10, 0.5), Im: m(-12, 0.5)}, m(0.6, 0.01))
		p, perr := PlaneWaveReflectionCoefficient(NewComplex(10.0, -12), 0.6)
		check("reflection re", u.Re, err, p.Re, perr)
		check("reflection im", u.Im, err, p.Im, perr)
	}
	{
		u, err := RayRadiusOfCurvatureU(m(340, 2), m(0.1, 0.01), m(0.2, 0.01))
		p, perr := RayRadiusOfCurvature(340.0, 0.1, 0.2)
		check("radius", u, err, p, perr)
	}
	{
		u, err := RayHeightU(m(340, 2), m(-0.05, 0.005), m(0.1, 0.01), m(500, 1))
		p, perr := RayHeight(340.0, -0.05, 0.1, 500)
		check("ray height", u, err, p, perr)
	}
	{
		u, err := ShadowZoneDistanceU(m(2, 0.1), m(1.5, 0.1), m(340, 2), m(-0.1, 0.01))
		p, perr := ShadowZoneDistance(2.0, 1.5, 340, -0.1)
		check("shadow", u, err, p, perr)
	}
	{
		u, err := PointSourceLevelU(m(100, 1), m(2, 0.1), m(50, 0.5))
		p, perr := PointSourceLevel(100.0, 2, 50)
		check("point", u, err, p, perr)
	}
	{
		u, err := DivergenceBetweenU(m(10, 0.1), m(100, 1))
		p, perr := DivergenceBetween(10.0, 100)
		check("divergence", u, err, p, perr)
	}
	{
		u, err := LineSourceLevelU(m(100, 1), m(50, 0.5))
		p, perr := LineSourceLevel(100.0, 50)
		check("line", u, err, p, perr)
	}
	{
		u, err := FiniteLineSourceLevelU(m(100, 1), m(50, 0.5), m(-20, 0.1), m(30, 0.1))
		p, perr := FiniteLineSourceLevel(100.0, 50, -20, 30)
		check("finite line", u, err, p, perr)
	}
}

func TestExactInputsGiveZeroStdDev(t *testing.T) {
	u, err := LineSourceLevelU(Exact(100.0), Exact(50.0))
	if err != nil || u.StdDev != 0 || u.Warning != nil {
		t.Fatalf("%v %v", u, err)
	}
	p, err := LineSourceLevelPropagate([]float64{100, 50}, []float64{0, 0}, nil)
	if err != nil || len(p.Gradient) != 2 || p.Gradient[0] != 1 || p.Gradient[1] == 0 {
		t.Fatalf("the gradient of an exact input must be there: %v %v", p, err)
	}
}

func TestLinkedInputs(t *testing.T) {
	// PointSourceLevel: g = [1, k/q, -2k/d]; linking the inputs 0 and 2 changes the variance.
	v, s := []float64{100, 2, 50}, []float64{1, 0.1, 0.5}
	ind, err := PointSourceLevelPropagate(v, s, nil)
	if err != nil {
		t.Fatal(err)
	}
	rho := 0.5
	r := [][]float64{{1, 0, rho}, {0, 1, 0}, {rho, 0, 1}}
	lin, err := PointSourceLevelPropagate(v, s, r)
	if err != nil {
		t.Fatal(err)
	}
	g := ind.Gradient
	a, b, c := g[0]*s[0], g[1]*s[1], g[2]*s[2]
	want := math.Sqrt(a*a + b*b + c*c + 2*rho*a*c)
	if !closeTo(lin.Output.StdDev, want, 1e-12) || closeTo(lin.Output.StdDev, ind.Output.StdDev, 1e-6) {
		t.Fatalf("linked %v independent %v want %v", lin.Output.StdDev, ind.Output.StdDev, want)
	}
}

func TestValidationParity(t *testing.T) {
	v := []float64{100, 50}
	for _, bad := range []float64{-1, math.NaN(), math.Inf(1)} {
		_, err := LineSourceLevelPropagate(v, []float64{1, bad}, nil)
		var e *BadStdDevError
		if !errors.As(err, &e) || e.Input != "distance" || !strings.Contains(err.Error(), "std_dev") {
			t.Errorf("std_dev %v: %v", bad, err)
		}
		_, err = LineSourceLevelU(Measured[float64]{Value: 100, StdDev: bad}, Exact(50.0))
		if !errors.As(err, &e) || e.Input != "sound_power_level" {
			t.Errorf("U std_dev %v: %v", bad, err)
		}
		if _, err := NewMeasured(1.0, bad); !errors.As(err, &e) || e.Input != "" {
			t.Errorf("NewMeasured %v: %v", bad, err)
		}
	}
	if m, err := NewMeasured(1.0, 0.0); err != nil || m.StdDev != 0 {
		t.Errorf("NewMeasured ok: %v", err)
	}
}

func TestCorrelationValidationParity(t *testing.T) {
	v, s := []float64{100, 50}, []float64{1, 0.5}
	cases := map[string][][]float64{
		"not finite":     {{1, math.NaN()}, {math.NaN(), 1}},
		"out of [-1, 1]": {{1, 2}, {2, 1}},
		"not symmetric":  {{1, 0.1}, {0.2, 1}},
		"diagonal":       {{0.9, 0}, {0, 1}},
		"semidefinite":   {{1, 1, -1}, {1, 1, 1}, {-1, 1, 1}},
	}
	for name, r := range cases {
		vv, ss := v, s
		if len(r) == 3 {
			vv, ss = []float64{1, 2, 3}, []float64{1, 1, 1}
		}
		var err error
		if len(r) == 3 {
			_, err = PointSourceLevelPropagate(vv, ss, r)
		} else {
			_, err = LineSourceLevelPropagate(vv, ss, r)
		}
		var e *BadCorrelationError
		if !errors.As(err, &e) {
			t.Errorf("%s: %v", name, err)
		}
	}
}

func TestPlainAndUnavailableErrors(t *testing.T) {
	s := []float64{1, 0.5}
	// The plain error is kept and readable.
	_, err := LineSourceLevelPropagate([]float64{100, -1}, s, nil)
	var in *InvalidInputError
	if !errors.As(err, &in) || in.Name != "distance" || !errors.Is(err, ErrInvalidInput) {
		t.Errorf("plain error: %v", err)
	}
	_, err = LineSourceLevelPropagate([]float64{100}, s, nil)
	var le *BadLengthError
	if !errors.As(err, &le) {
		t.Errorf("length: %v", err)
	}
	// A height 0 with a standard deviation gives no result; an exact height 0 does.
	_, err = ShadowZoneDistanceU(Measured[float64]{Value: 0, StdDev: 0.1}, Exact(1.5), Exact(340.0), Exact(-0.1))
	var ue *UnavailableError
	if !errors.As(err, &ue) {
		t.Errorf("unavailable: %v", err)
	}
	if u, err := ShadowZoneDistanceU(Exact(0.0), Exact(1.5), Exact(340.0), Exact(-0.1)); err != nil || u.Err != nil {
		t.Errorf("exact height 0: %v", err)
	}
}

func TestRangeWarningParity(t *testing.T) {
	u, err := MolarConcentrationWaterVapourU(Measured[float64]{Value: 99, StdDev: 1}, Exact(293.15), Exact(101325.0))
	if err != nil || u.Warning == nil || u.Warning.Input != "relative_humidity" || u.Warning.Kind != NearLimit {
		t.Fatalf("%v %v", u, err)
	}
	if s := u.String(); !strings.Contains(s, "near_limit: relative_humidity") || !strings.Contains(s, " +/- ") {
		t.Errorf("String: %s", s)
	}
	u, err = MolarConcentrationWaterVapourU(Measured[float64]{Value: 50, StdDev: 1}, Exact(293.15), Exact(101325.0))
	if err != nil || u.Warning != nil || strings.Contains(u.String(), "warning") {
		t.Errorf("no warning expected: %v %v", u, err)
	}
	_, err = MolarConcentrationWaterVapourU(Measured[float64]{Value: 100.5, StdDev: 1}, Exact(293.15), Exact(101325.0))
	var in *InvalidInputError
	if !errors.As(err, &in) || in.Name != "relative_humidity" {
		t.Errorf("out of range: %v", err)
	}
	// The near edge of a quantity that depends on several inputs.
	u, err = FiniteLineSourceLevelU(Exact(100.0), Exact(50.0), Measured[float64]{Value: 0, StdDev: 1}, Measured[float64]{Value: 1, StdDev: 1})
	if err != nil || u.Warning == nil {
		t.Errorf("end near start: %v %v", u, err)
	}
}

func TestFloat32Forms(t *testing.T) {
	u, err := PointSourceLevelU(Measured[float32]{Value: 100, StdDev: 1}, Exact(float32(2)), Exact(float32(50)))
	p, perr := PointSourceLevel(float32(100), 2, 50)
	if err != nil || perr != nil || math.Float32bits(u.Value) != math.Float32bits(p) || !(u.StdDev >= 1) {
		t.Fatalf("%v %v", u, err)
	}
}
