package outdoorsound

// Numbers with an uncertainty, the Go side of src/uncertain.rs.
//
// A Measured number holds a value and a standard deviation. A U function takes one Measured for each
// real input, in the order of the plain function, and gives an Uncertain result. A Propagate function
// takes slices of values and standard deviations and an optional correlation matrix, and gives a
// Propagated result with the full gradient. The output variance is the sum over i and j of
// g[i] g[j] u[i] u[j] r[i][j]. The plain calls do not change: the value has the bits of the plain result.
//
// A warning near_limit says that the nominal value plus or minus 2 standard deviations of an input
// leaves the range of that input. The result is complete. The gradient is calculated in float64.

import (
	"fmt"
	"math"
)

// Measured is a value with a standard deviation.
type Measured[T Float] struct {
	Value  T // the value; its range is checked by the function that gets it
	StdDev T // the standard deviation; at least 0 and finite
}

// NewMeasured makes a measured number. Errors: *BadStdDevError (with an empty Input) when stdDev is
// negative, infinite or NaN.
func NewMeasured[T Float](value, stdDev T) (Measured[T], error) {
	if isFinite(stdDev) && stdDev >= 0 {
		return Measured[T]{Value: value, StdDev: stdDev}, nil
	}
	return Measured[T]{}, &BadStdDevError{}
}

// Exact makes an exact number (standard deviation 0).
func Exact[T Float](value T) Measured[T] { return Measured[T]{Value: value} }

// MeasuredComplex is a complex input whose parts have a standard deviation each.
type MeasuredComplex[T Float] struct {
	Re, Im Measured[T]
}

// WarningKind is the kind of a warning.
type WarningKind int

// NearLimit says that the nominal value plus or minus 2 standard deviations of an input leaves its range.
const NearLimit WarningKind = iota + 1

// Warning names an input.
type Warning struct {
	Kind  WarningKind
	Input string
}

// String gives the text of the Rust Display: "near_limit: <input>".
func (w Warning) String() string { return "near_limit: " + w.Input }

// Uncertain is a result with a standard deviation and an optional warning.
type Uncertain[T Float] struct {
	Value   T        // the value; the same bits as the plain result
	StdDev  T        // the standard deviation of the value
	Warning *Warning // a warning, or nil
	Err     error    // the reason when this output is unavailable, else nil
}

// String gives the text "value +/- std_dev" and, with a warning, " (warning: near_limit: input)".
func (u Uncertain[T]) String() string {
	if u.Err != nil {
		return "unavailable: " + u.Err.Error()
	}
	s := fmt.Sprintf("%v +/- %v", u.Value, u.StdDev)
	if u.Warning != nil {
		s += " (warning: " + u.Warning.String() + ")"
	}
	return s
}

// Propagated is the result of a Propagate call with one output.
type Propagated[T Float] struct {
	Output   Uncertain[T] // the output with its standard deviation
	Gradient []T          // the partial derivative of the output for each input, also of an exact input
}

// UncertainComplex is a complex output; each part has a standard deviation.
type UncertainComplex[T Float] struct {
	Re, Im Uncertain[T]
}

// PropagatedComplex is the result of a Propagate call with a complex output.
type PropagatedComplex[T Float] struct {
	Re, Im Propagated[T]
}

// Typed errors of the uncertain calls; read them with errors.As.

// BadStdDevError says that a standard deviation is negative, infinite or NaN.
type BadStdDevError struct {
	Input string // the name of the input; empty when not known
}

// Error gives the text of the Rust Display.
func (e *BadStdDevError) Error() string {
	if e.Input == "" {
		return "std_dev is negative, infinite or NaN"
	}
	return "std_dev of input `" + e.Input + "` is negative, infinite or NaN"
}

// BadCorrelationError says that the correlation matrix, or a slice, is not valid.
type BadCorrelationError struct {
	Reason string
}

// Error gives the text of the Rust Display.
func (e *BadCorrelationError) Error() string { return "correlation matrix " + e.Reason }

// UnavailableError says that the output has no correct standard deviation.
type UnavailableError struct {
	Reason string
}

// Error gives the text of the Rust Display.
func (e *UnavailableError) Error() string { return "unavailable: " + e.Reason }

// PlainError holds the error of the plain call. errors.As finds the *InvalidInputError or
// *NoValueError inside it.
type PlainError struct {
	Err error
}

// Error gives the text of the plain error.
func (e *PlainError) Error() string { return e.Err.Error() }

// Unwrap gives the plain error.
func (e *PlainError) Unwrap() error { return e.Err }

// BadLengthError says that a values or std_devs slice has not the length of the inputs.
type BadLengthError struct {
	Name      string
	Want, Got int
}

// Error gives the text.
func (e *BadLengthError) Error() string {
	return fmt.Sprintf("%s has %d entries, the function has %d inputs", e.Name, e.Got, e.Want)
}

// limit is the range of an input, for the warning.
type limit struct {
	lo, hi             float64
	loClosed, hiClosed bool
}

var (
	limFree       = limit{lo: math.Inf(-1), hi: math.Inf(1)}
	limPositive   = limit{lo: 0, hi: math.Inf(1)}
	limNonNeg     = limit{lo: 0, loClosed: true, hi: math.Inf(1)}
	limPercent    = limit{lo: 0, loClosed: true, hi: 100, hiClosed: true}
	limUnitHalf   = limit{lo: 0, hi: 1, hiClosed: true}
	limClosedUnit = limit{lo: 0, loClosed: true, hi: 1, hiClosed: true}
	limNegative   = limit{lo: math.Inf(-1), hi: 0}
	limAngle      = limit{lo: -math.Pi / 2, hi: math.Pi / 2}
)

func (l limit) leftBy(v, sd float64) bool {
	a, b := v-2*sd, v+2*sd
	var below, above bool
	if l.loClosed {
		below = a < l.lo
	} else {
		below = a <= l.lo
	}
	if l.hiClosed {
		above = b > l.hi
	} else {
		above = b >= l.hi
	}
	return below || above
}

// ctx holds the standard deviations and correlations in float64.
type ctx struct {
	u []float64
	r [][]float64
}

// std is the standard deviation of the linear form with gradient g.
func (c *ctx) std(g []float64) float64 {
	var variance float64
	for i, gi := range g {
		for j, gj := range g {
			variance += gi * gj * c.u[i] * c.u[j] * c.r[i][j]
		}
	}
	if variance > 0 {
		return math.Sqrt(variance)
	}
	return 0
}

func checkCorrelation(r [][]float64) error {
	n := len(r)
	bad := func(reason string) error { return &BadCorrelationError{Reason: reason} }
	for i, row := range r {
		if len(row) != n {
			return bad("is not square")
		}
		for j, e := range row {
			if math.IsNaN(e) || math.IsInf(e, 0) || math.Abs(e) > 1 {
				return bad("has an entry that is not finite or not in [-1, 1]")
			}
			if len(r[j]) != n || e != r[j][i] {
				return bad("is not symmetric")
			}
		}
		if math.Float64bits(row[i]) != math.Float64bits(1) {
			return bad("has a diagonal other than 1")
		}
	}
	// Cholesky with a tolerance: a negative pivot means that the matrix is not semidefinite.
	l := make([][]float64, n)
	for i := range l {
		l[i] = make([]float64, n)
	}
	for j := 0; j < n; j++ {
		s := 1.0
		for k := 0; k < j; k++ {
			s -= l[j][k] * l[j][k]
		}
		if s < -1e-12 {
			return bad("is not positive semidefinite")
		}
		d := 0.0
		if s > 1e-12 {
			d = math.Sqrt(s)
		}
		l[j][j] = d
		for i := j + 1; i < n; i++ {
			t := r[i][j]
			for k := 0; k < j; k++ {
				t -= l[i][k] * l[j][k]
			}
			if d > 0 {
				l[i][j] = t / d
			} else if math.Abs(t) > 1e-9 {
				return bad("is not positive semidefinite")
			}
		}
	}
	return nil
}

// nearEdge gives the input that moves the quantity q most, when q (which must stay above 0) is within
// 2 standard deviations of 0, else -1. Used for an edge of the range that depends on several inputs.
func (c *ctx) nearEdge(q float64, gq []float64) int {
	sd := c.std(gq)
	if !(sd > 0 && q <= 2*sd) {
		return -1
	}
	idx, best := 0, -1.0
	for i, slope := range gq {
		if m := math.Abs(slope * c.u[i]); m > best {
			best, idx = m, i
		}
	}
	return idx
}

// unit is the unit tangent of input i: 1 at i, else 0.
func unit(n, i int) []float64 {
	t := make([]float64, n)
	t[i] = 1
	return t
}

// model gives the gradient and the index of the input of a near-edge warning (-1 for none), or an error
// when the output is unavailable.
type model func(v []float64, c *ctx) (grad []float64, seam int, err error)

// newCtx checks the lengths, the standard deviations and the correlation matrix, in this order.
func newCtx[T Float](names []string, values, stdDevs []T, correlation [][]T) (*ctx, error) {
	n := len(names)
	if len(values) != n {
		return nil, &BadLengthError{Name: "values", Want: n, Got: len(values)}
	}
	if len(stdDevs) != n {
		return nil, &BadLengthError{Name: "std_devs", Want: n, Got: len(stdDevs)}
	}
	u := make([]float64, n)
	for i, s := range stdDevs {
		if !isFinite(s) || s < 0 {
			return nil, &BadStdDevError{Input: names[i]}
		}
		u[i] = float64(s)
	}
	r := make([][]float64, n)
	for i := range r {
		r[i] = make([]float64, n)
		r[i][i] = 1
	}
	if correlation != nil {
		if len(correlation) != n {
			return nil, &BadCorrelationError{Reason: "has the wrong size"}
		}
		for i, row := range correlation {
			if len(row) != n {
				return nil, &BadCorrelationError{Reason: "has the wrong size"}
			}
			for j, e := range row {
				r[i][j] = float64(e)
			}
		}
		if err := checkCorrelation(r); err != nil {
			return nil, err
		}
	}
	return &ctx{u: u, r: r}, nil
}

// notFinite is true when the standard deviation or a gradient entry is not finite.
func notFinite(sd float64, grad []float64) bool {
	bad := math.IsNaN(sd) || math.IsInf(sd, 0)
	for _, g := range grad {
		bad = bad || math.IsNaN(g) || math.IsInf(g, 0)
	}
	return bad
}

// warningInput names the first input that leaves its range by 2 standard deviations, else the input
// of the seam (-1 for none), else "".
func warningInput(names []string, limits []limit, v []float64, c *ctx, seam int) string {
	for i, l := range limits {
		if l.leftBy(v[i], c.u[i]) {
			return names[i]
		}
	}
	if seam >= 0 && seam < len(names) {
		return names[seam]
	}
	return ""
}

// run is the common part of every Propagate function.
func run[T Float](names []string, limits []limit, values, stdDevs []T, correlation [][]T,
	plain func() (T, error), mdl model,
) (Propagated[T], error) {
	c, err := newCtx(names, values, stdDevs, correlation)
	if err != nil {
		return Propagated[T]{}, err
	}
	val, err := plain()
	if err != nil {
		return Propagated[T]{}, &PlainError{Err: err}
	}
	v := make([]float64, len(values))
	for i, x := range values {
		v[i] = float64(x)
	}
	grad, seam, err := mdl(v, c)
	if err != nil {
		return Propagated[T]{}, err
	}
	sd := c.std(grad)
	if notFinite(sd, grad) {
		return Propagated[T]{}, &UnavailableError{Reason: "the std_dev or the gradient is not finite"}
	}
	name := warningInput(names, limits, v, c, seam)
	out := Uncertain[T]{Value: val, StdDev: T(sd)}
	if name != "" {
		out.Warning = &Warning{Kind: NearLimit, Input: name}
	}
	gradient := make([]T, len(grad))
	for i, g := range grad {
		gradient[i] = T(g)
	}
	return Propagated[T]{Output: out, Gradient: gradient}, nil
}

// measuredSlices splits Measured inputs into values and standard deviations.
func measuredSlices[T Float](m ...Measured[T]) (values, stdDevs []T) {
	values, stdDevs = make([]T, len(m)), make([]T, len(m))
	for i, x := range m {
		values[i], stdDevs[i] = x.Value, x.StdDev
	}
	return values, stdDevs
}

// output gives the Uncertain of a Propagate call, the form of the U functions.
func output[T Float](p Propagated[T], err error) (Uncertain[T], error) {
	if err != nil {
		return Uncertain[T]{Err: err}, err
	}
	return p.Output, nil
}

// outputComplex gives the UncertainComplex of a Propagate call.
func outputComplex[T Float](p PropagatedComplex[T], err error) (UncertainComplex[T], error) {
	if err != nil {
		return UncertainComplex[T]{Re: Uncertain[T]{Err: err}, Im: Uncertain[T]{Err: err}}, err
	}
	return UncertainComplex[T]{Re: p.Re.Output, Im: p.Im.Output}, nil
}
