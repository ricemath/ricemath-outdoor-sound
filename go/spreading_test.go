package outdoorsound

import (
	"io/fs"
	"math"
	"os"
	"path/filepath"
	"reflect"
	"regexp"
	"runtime"
	"strings"
	"testing"
)

func replaySpreading[T Float](t *testing.T) [4][2]int {
	t.Helper()
	var c [4][2]int
	set := func(i int, r report) { c[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "point_source_level", func(_ string, a []T) (T, error) { return PointSourceLevel(a[0], a[1], a[2]) }))
	set(1, replay(t, "divergence_between", func(_ string, a []T) (T, error) { return DivergenceBetween(a[0], a[1]) }))
	set(2, replay(t, "line_source_level", func(_ string, a []T) (T, error) { return LineSourceLevel(a[0], a[1]) }))
	set(3, replay(t, "finite_line_source_level", func(_ string, a []T) (T, error) { return FiniteLineSourceLevel(a[0], a[1], a[2], a[3]) }))
	return c
}

var wantSpreading = [4][2]int{{73, 10}, {17, 8}, {21, 6}, {30, 12}}

func TestPointSourceLevelDivergenceBetweenLineSourceLevelFiniteLineSourceLevelReplayF64(t *testing.T) {
	ensure(t, replaySpreading[float64](t) == wantSpreading, "counts")
}

func TestPointSourceLevelDivergenceBetweenLineSourceLevelFiniteLineSourceLevelReplayF32(t *testing.T) {
	ensure(t, replaySpreading[float32](t) == wantSpreading, "counts")
}

func TestPointSourceLevelLineSourceLevelDoublingDistanceAndDirectivity(t *testing.T) {
	l2 := math.Log10(2)
	for _, d := range []float64{0.125, 1, 10, 1e20} {
		p, p2 := must(PointSourceLevel(90.0, 1, d)), must(PointSourceLevel(90.0, 1, 2*d))
		ensure(t, math.Abs((p-p2)/(20*l2)-1) <= 1e-12, "point %g", d)
		l, l2d := must(LineSourceLevel(90.0, d)), must(LineSourceLevel(90.0, 2*d))
		ensure(t, math.Abs((l-l2d)/(10*l2)-1) <= 1e-12, "line %g", d)
		ensure(t, math.Abs((must(PointSourceLevel(90.0, 2, d))-p)/(10*l2)-1) <= 1e-12, "directivity %g", d)
	}
}

func TestFiniteLineSourceLevelSymmetricSegmentApproachesInfiniteLine(t *testing.T) {
	infinite := must(LineSourceLevel(90.0, 1))
	prev := math.Inf(1)
	for _, n := range []float64{1, 10, 100, 1e4} {
		gap := infinite - must(FiniteLineSourceLevel(90.0, 1, -n, n))
		ensure(t, gap > 0 && gap < prev, "gap %g", gap)
		prev = gap
	}
	ensure(t, prev <= 1e-3, "final gap %g", prev)
}

func TestDivergenceBetweenIsAntisymmetric(t *testing.T) {
	for _, p := range [][2]float64{{1, 2}, {0.1, 1000}, {1e-300, 1e300}} {
		ensure(t, math.Abs(must(DivergenceBetween(p[0], p[1]))+must(DivergenceBetween(p[1], p[0]))) <= 1e-12, "%v", p)
	}
}

func TestFiniteLineSourceLevelSegmentEndMustFollowStart(t *testing.T) {
	for _, end := range []float64{-2, -1} {
		_, err := FiniteLineSourceLevel(90.0, 1, -1, end)
		namedInvalid(t, err, "end")
	}
}

func TestEveryRustFunctionHasAGoFunction(t *testing.T) {
	ports := map[string]any{
		"saturation_pressure_ratio":         SaturationPressureRatio[float64],
		molarConcentrationFixture:           MolarConcentrationWaterVapour[float64],
		"relaxation_frequency_oxygen":       RelaxationFrequencyOxygen[float64],
		"relaxation_frequency_nitrogen":     RelaxationFrequencyNitrogen[float64],
		"attenuation_coefficient":           AttenuationCoefficient[float64],
		"barrier_path_difference":           BarrierPathDifference[float64],
		"fresnel_number":                    FresnelNumber[float64],
		"barrier_attenuation":               BarrierAttenuation[float64],
		"kurze_anderson_attenuation":        KurzeAndersonAttenuation[float64],
		"receiver_level":                    ReceiverLevel[float64],
		"meteorological_correction":         MeteorologicalCorrection[float64],
		"a_weighted_level":                  AWeightedLevel[float64],
		"ground_attenuation_alternative":    GroundAttenuationAlternative[float64],
		"path_length_difference":            PathLengthDifference[float64],
		"specular_cos_angle":                SpecularCosAngle[float64],
		"two_ray_excess_attenuation":        TwoRayExcessAttenuation[float64],
		"delany_bazley_impedance":           DelanyBazleyImpedance[float64],
		"plane_wave_reflection_coefficient": PlaneWaveReflectionCoefficient[float64],
		"ray_radius_of_curvature":           RayRadiusOfCurvature[float64],
		"ray_height":                        RayHeight[float64],
		"shadow_zone_distance":              ShadowZoneDistance[float64],
		"point_source_level":                PointSourceLevel[float64],
		"divergence_between":                DivergenceBetween[float64],
		"line_source_level":                 LineSourceLevel[float64],
		"finite_line_source_level":          FiniteLineSourceLevel[float64],
	}
	src, err := os.ReadFile(filepath.Join("testdata", "lib.rs"))
	ensure(t, err == nil, "read lib.rs: %v", err)
	// Generated forms follow the plain function; other language tasks supply their bindings.
	generated := map[string]bool{}
	dir := filepath.Join("..", "src", "generated")
	entries, err := os.ReadDir(dir)
	ensure(t, err == nil || os.IsNotExist(err), "read generated forms: %v", err)
	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".rs") {
			continue
		}
		body, readErr := fs.ReadFile(os.DirFS(dir), entry.Name())
		ensure(t, readErr == nil, "read generated form: %v", readErr)
		for _, match := range regexp.MustCompile(`(?m)^pub fn ([a-z_0-9]+)`).FindAllStringSubmatch(string(body), -1) {
			generated[match[1]] = true
		}
	}
	names := map[string]bool{}
	for _, m := range regexp.MustCompile(`(?s)pub use [a-z_]+::(\{[^}]*\}|[A-Za-z_]+);`).FindAllStringSubmatch(string(src), -1) {
		for _, n := range strings.Split(strings.Trim(m[1], "{}"), ",") {
			if n = strings.TrimSpace(n); n != "" && n != "Error" && n != "Float" && n != "Complex" && !generated[n] {
				names[n] = true
			}
		}
	}
	for n := range names {
		_, ok := ports[n]
		ensure(t, ok, "Rust function %s has no Go function", n)
	}
	for n, f := range ports {
		ensure(t, names[n] && reflect.ValueOf(f).Kind() == reflect.Func && runtime.FuncForPC(reflect.ValueOf(f).Pointer()) != nil, "port %s is not a public Rust function", n)
	}
	ensure(t, len(names) == 25 && len(ports) == 25, "counts %d %d", len(names), len(ports))
}
