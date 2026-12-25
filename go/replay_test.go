package outdoorsound

// The fixture replay helper, the Go side of tests/common/mod.rs: replay runs one function over its
// rows of values.tsv (float64) or values_f32.tsv (float32). Error column: NoValue gives a NoValueError,
// InvalidInput:<name> an InvalidInputError. Route O: |y-o| <= k eps scale; route X: |y-x| <= k eps scale + |x-o|.

import (
	"errors"
	"fmt"
	"math"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"ricemath.com/outdoor-sound/internal/fixture"
)

func ensure(t testing.TB, ok bool, format string, a ...any) {
	t.Helper()
	if !ok {
		t.Fatalf(format, a...)
	}
}

// withdrawn reads the names of docs/withdrawn.txt; a replay skips each of them.
func withdrawn(t testing.TB) map[string]bool {
	t.Helper()
	text, err := os.ReadFile(filepath.Join("..", "docs", "withdrawn.txt"))
	ensure(t, err == nil, "read docs/withdrawn.txt: %v", err)
	names := map[string]bool{}
	for _, line := range strings.Split(string(text), "\n") {
		if name, _, ok := strings.Cut(line, "\t"); ok {
			names[name] = true
		}
	}
	return names
}

type table struct {
	name string
	*fixture.Table
}

func readTable[T Float](t testing.TB) table {
	t.Helper()
	name := map[bool]string{false: "values.tsv", true: "values_f32.tsv"}[is32[T]()]
	tb, err := fixture.Read("testdata/" + name)
	ensure(t, err == nil, "%s: %v", name, err)
	return table{name, tb}
}

func (tb table) col(t testing.TB, column string) int {
	t.Helper()
	ensure(t, tb.Col(column) >= 0, "%s: no column %s", tb.name, column)
	return tb.Col(column)
}

func num(t testing.TB, field string) float64 {
	t.Helper()
	v, ok, err := fixture.Float(field)
	ensure(t, err == nil && ok, "bad number %q: %v", field, err)
	return v
}

func opt(t testing.TB, field string) (float64, bool) {
	if field == "-" {
		return 0, false
	}
	return num(t, field), true
}

func args[T Float](t testing.TB, field string) []T {
	t.Helper()
	out := []T{}
	for _, v := range strings.Split(field, ";") {
		if field != "-" {
			out = append(out, T(num(t, v)))
		}
	}
	return out
}

func within(err, bound float64) bool { return err <= bound }
func eps[T Float]() float64          { return float64(epsilon[T]()) }

func complexOf[T Float](parts []T) Complex[T]   { return NewComplex(parts[0], parts[1]) }
func point[T Float](xy []T) [2]T                { return [2]T{xy[0], xy[1]} }
func halves[T Float](a []T) (first, second []T) { return a[:len(a)/2], a[len(a)/2:] }

func part[T Float](t testing.TB, variant string, z Complex[T]) T {
	ensure(t, variant == "re" || variant == "im", "not a part of a complex value: %s", variant)
	if variant == "re" {
		return z.Re
	}
	return z.Im
}

func failureText(file string, failures []string) string {
	return fmt.Sprintf("failed rows: %s: %d failed rows:\n%s", file, len(failures), strings.Join(failures, "\n"))
}

func finish(t testing.TB, file string, failures []string) {
	t.Helper()
	if len(failures) > 0 {
		t.Errorf("%s", failureText(file, failures))
	}
}

func near[T Float](a, b T, k float64) bool {
	return within(math.Abs(float64(a)-float64(b)), k*eps[T]()*math.Abs(float64(b)))
}

type report struct {
	Rows, ErrorRows, XRows int     // rows of the function, error rows, rows with a route X value
	Worst                  float64 // the largest route O error in units of eps * scale
}

func errorOK(want string, err error) bool {
	if name, ok := strings.CutPrefix(want, "InvalidInput:"); ok {
		var in *InvalidInputError
		return errors.As(err, &in) && in.Name == name
	}
	return errors.Is(err, ErrNoValue)
}

func replayRows[T Float](t testing.TB, function string, f func(variant string, a []T) (T, error)) (summary report, lines []string) {
	t.Helper()
	if withdrawn(t)[function] {
		return report{}, nil // the function is closed: docs/WITHDRAWN.md
	}
	tb := readTable[T](t)
	c := func(name string) int { return tb.col(t, name) }
	cf, cv, ca, ce := c("function"), c("variant"), c("args"), c("error")
	cols := [4]int{c("o"), c("scale"), c("k"), c("x")}
	var rep report
	var failures []string
	for _, r := range tb.Rows {
		if r[cf] != function {
			continue
		}
		rep.Rows++
		at := fmt.Sprintf("%s %s variant=%s args=%s", tb.name, function, r[cv], r[ca])
		got, err := f(r[cv], args[T](t, r[ca]))
		switch {
		case r[ce] != "-":
			rep.ErrorRows++
			if !errorOK(r[ce], err) {
				failures = append(failures, fmt.Sprintf("%s: expected %s, got %v, %v", at, r[ce], got, err))
			}
		case err != nil:
			failures = append(failures, fmt.Sprintf("%s: expected a value, got the error %v", at, err))
		default:
			failures = append(failures, checkValue(t, at, r, cols, float64(got), eps[T](), &rep)...)
		}
	}
	ensure(t, rep.Rows > 0, "%s: no rows of %s", tb.name, function)
	return rep, failures
}

// checkValue checks route O and route X of one row; cols are the columns o, scale, k, x.
func checkValue(t testing.TB, at string, r []string, cols [4]int, y, e float64, rep *report) []string {
	t.Helper()
	var failures []string
	o, unit := num(t, r[cols[0]]), e*num(t, r[cols[1]])
	bound := num(t, r[cols[2]]) * unit
	if unit > 0 {
		rep.Worst = math.Max(rep.Worst, math.Abs(y-o)/unit)
	}
	if !within(math.Abs(y-o), bound) {
		failures = append(failures, fmt.Sprintf("%s: route O: got %g, oracle %g, bound %g", at, y, o, bound))
	}
	if x, ok := opt(t, r[cols[3]]); ok {
		rep.XRows++
		if !within(math.Abs(y-x), bound+math.Abs(x-o)) {
			failures = append(failures, fmt.Sprintf("%s: route X: got %g, x %g", at, y, x))
		}
	}
	return failures
}

func replay[T Float](t *testing.T, function string, f func(variant string, a []T) (T, error)) report {
	t.Helper()
	rep, failures := replayRows(t, function, f)
	finish(t, readTable[T](t).name, failures)
	t.Logf("%s: %+v", function, rep)
	return rep
}

func TestReplayHelpers(t *testing.T) {
	a, b := halves([]float64{1, 2, 3, 4})
	_, ok := opt(t, "-")
	ensure(t, !ok && len(args[float64](t, "1;2.5")) == 2 && complexOf([]float64{1, -2}).Im == -2 && len(a) == 2 && b[0] == 3 &&
		point([]float32{3, 4})[1] == 4 && part(t, "re", NewComplex(1.0, 2.0)) == 1, "a helper")
}

func TestReplayRejectsWrongResults(t *testing.T) {
	wrong := func(_ string, a []float64) (float64, error) {
		y, err := MolarConcentrationWaterVapour(a[0], a[1], a[2])
		return y * (1 + 1e-6), err
	}
	rep, failures := replayRows(t, molarConcentrationFixture, wrong)
	ensure(t, len(failures) > 0 && strings.HasPrefix(failureText("f", failures), "failed rows"), "a wrong function passed: %+v", rep)
}
