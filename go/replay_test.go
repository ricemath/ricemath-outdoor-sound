package outdoorsound

// The fixture replay helper, the Go side of tests/common/mod.rs. replay runs one function
// over all its rows of ../tests/fixtures/values.tsv (float64) or values_f32.tsv (float32).
// A function under test is a Go function value f(variant, args): variant is the text of the
// column variant and args holds the numeric arguments of the row in the order of the
// signature. The helpers complex, point, halves and part turn them into arguments or parts.
// Rules of the routes O and X:
//   - column error: NoValue must give a NoValueError; InvalidInput:<name> must give an
//     InvalidInputError with that name.
//   - route O: |y - o| <= k * eps * scale (scale 0 gives exactly o).
//   - route X, where the row has an x: |y - x| <= k * eps * scale + |x - o|.

import (
	"errors"
	"fmt"
	"math"
	"strings"
	"testing"

	"github.com/ricemath/ricemath-outdoor-sound/go/internal/fixture"
)

type table struct {
	name string
	*fixture.Table
}

func readTable[T Float](t testing.TB) table {
	t.Helper()
	name := "values.tsv"
	if is32[T]() {
		name = "values_f32.tsv"
	}
	tb, err := fixture.Read("../tests/fixtures/" + name)
	if err != nil {
		t.Fatalf("%s: %v", name, err)
	}
	return table{name, tb}
}

func (tb table) col(t testing.TB, column string) int {
	t.Helper()
	i := tb.Col(column)
	if i < 0 {
		t.Fatalf("%s: no column %s", tb.name, column)
	}
	return i
}

func num(t testing.TB, field string) float64 {
	t.Helper()
	v, ok, err := fixture.Float(field)
	if err != nil || !ok {
		t.Fatalf("bad number %q: %v", field, err)
	}
	return v
}

func opt(t testing.TB, field string) (float64, bool) {
	t.Helper()
	if field == "-" {
		return 0, false
	}
	return num(t, field), true
}

func args[T Float](t testing.TB, field string) []T {
	t.Helper()
	out := []T{}
	if field == "-" {
		return out
	}
	for _, v := range strings.Split(field, ";") {
		out = append(out, T(num(t, v)))
	}
	return out
}

func within(err, bound float64) bool { return err <= bound }

func eps[T Float]() float64 { return float64(epsilon[T]()) }

//nolint:revive // the name is that of the Rust helper in tests/common/mod.rs
func complex[T Float](parts []T) Complex[T] { return NewComplex(parts[0], parts[1]) }

func point[T Float](xy []T) [2]T { return [2]T{xy[0], xy[1]} }

func halves[T Float](a []T) ([]T, []T) { return a[:len(a)/2], a[len(a)/2:] }

func part[T Float](t testing.TB, variant string, z Complex[T]) T {
	t.Helper()
	switch variant {
	case "re":
		return z.Re
	case "im":
		return z.Im
	}
	t.Fatalf("not a part of a complex value: %s", variant)
	return 0
}

func failureText(file string, failures []string) string {
	if len(failures) == 0 {
		return ""
	}
	return fmt.Sprintf("failed rows: %s: %d failed rows:\n%s", file, len(failures), strings.Join(failures, "\n"))
}

func finish(t testing.TB, file string, failures []string) {
	t.Helper()
	if s := failureText(file, failures); s != "" {
		t.Errorf("%s", s)
	}
}

//nolint:revive // the name is that of the Rust helper in tests/common/mod.rs
func close[T Float](a, b T, k float64) bool {
	return within(math.Abs(float64(a)-float64(b)), k*eps[T]()*math.Abs(float64(b)))
}

// report is what a replay did.
type report struct {
	Rows      int     // the rows of the function
	ErrorRows int     // the rows that must give an error
	XRows     int     // the rows with a route X value
	Worst     float64 // the largest route O error in units of eps * scale
}

func errorOK(want string, err error) bool {
	if name, ok := strings.CutPrefix(want, "InvalidInput:"); ok {
		var in *InvalidInputError
		return errors.As(err, &in) && in.Name == name
	}
	return errors.Is(err, ErrNoValue)
}

// replayRows runs the rows of function and gives the report and the failure lines.
func replayRows[T Float](t testing.TB, function string, f func(variant string, a []T) (T, error)) (report, []string) {
	t.Helper()
	tb := readTable[T](t)
	cf, cv, ca := tb.col(t, "function"), tb.col(t, "variant"), tb.col(t, "args")
	ce, co, cs, ck, cx := tb.col(t, "error"), tb.col(t, "o"), tb.col(t, "scale"), tb.col(t, "k"), tb.col(t, "x")
	var rep report
	var failures []string
	for _, r := range tb.Rows {
		if r[cf] != function {
			continue
		}
		rep.Rows++
		at := fmt.Sprintf("%s %s variant=%s args=%s", tb.name, function, r[cv], r[ca])
		got, err := f(r[cv], args[T](t, r[ca]))
		if r[ce] != "-" {
			rep.ErrorRows++
			if !errorOK(r[ce], err) {
				failures = append(failures, fmt.Sprintf("%s: expected %s, got %v, %v", at, r[ce], got, err))
			}
			continue
		}
		if err != nil {
			failures = append(failures, fmt.Sprintf("%s: expected a value, got the error %v", at, err))
			continue
		}
		failures = append(failures, checkValue(t, at, r, [4]int{co, cs, ck, cx}, float64(got), eps[T](), &rep)...)
	}
	if rep.Rows == 0 {
		t.Fatalf("%s: no rows of %s", tb.name, function)
	}
	return rep, failures
}

// checkValue checks route O and route X of one row; cols are the columns o, scale, k, x.
func checkValue(t testing.TB, at string, r []string, cols [4]int, y, e float64, rep *report) []string {
	t.Helper()
	var failures []string
	o := num(t, r[cols[0]])
	unit := e * num(t, r[cols[1]])
	bound := num(t, r[cols[2]]) * unit
	if unit > 0 {
		rep.Worst = math.Max(rep.Worst, math.Abs(y-o)/unit)
	}
	if !within(math.Abs(y-o), bound) {
		failures = append(failures, fmt.Sprintf("%s: route O: got %g, oracle %g, error %g, bound %g", at, y, o, math.Abs(y-o), bound))
	}
	if x, ok := opt(t, r[cols[3]]); ok {
		rep.XRows++
		if !within(math.Abs(y-x), bound+math.Abs(x-o)) {
			failures = append(failures, fmt.Sprintf("%s: route X: got %g, x %g", at, y, x))
		}
	}
	return failures
}

// replay replays function, reports all failures in one t.Errorf and logs the report.
func replay[T Float](t *testing.T, function string, f func(variant string, a []T) (T, error)) report {
	t.Helper()
	rep, failures := replayRows(t, function, f)
	finish(t, readTable[T](t).name, failures)
	t.Logf("%s: %+v", function, rep)
	return rep
}

func TestReplayHelpers(t *testing.T) {
	if _, ok := opt(t, "-"); ok || len(args[float64](t, "1;2.5")) != 2 || len(args[float64](t, "-")) != 0 {
		t.Fatal("opt or args")
	}
	if complex([]float64{1, -2}) != NewComplex(1.0, -2.0) || point([]float32{3, 4}) != [2]float32{3, 4} {
		t.Fatal("complex or point")
	}
	if a, b := halves([]float64{1, 2, 3, 4}); len(a) != 2 || b[0] != 3 || part(t, "re", NewComplex(1.0, 2.0)) != 1 {
		t.Fatal("halves or part")
	}
	if !close(2.0, 2.0, 0) || !strings.HasPrefix(failureText("f", []string{"a"}), "failed rows") {
		t.Fatal("close or failure text")
	}
	finish(t, "none", nil)
}

func TestReplayRejectsWrongResults(t *testing.T) {
	wrong := func(_ string, a []float64) (float64, error) {
		y, err := SaturationPressureRatio(a[0])
		return y * (1 + 1e-6), err
	}
	rep, failures := replayRows(t, "saturation_pressure_ratio", wrong)
	if rep.Rows == 0 || len(failures) == 0 {
		t.Fatalf("a wrong function passed: %+v", rep)
	}
}
