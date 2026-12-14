package outdoorsound

// Complex is the complex number Re + i Im, the type of impedances and reflection
// coefficients. It holds data only: unit is that of the quantity it carries; no errors.
//
// Time convention: a harmonic quantity is the real part of A exp(+i omega t), so a wave that
// travels the distance r has the factor exp(-i k r), and a passive ground impedance has a
// negative imaginary part.
type Complex[T Float] struct {
	Re T // the real part
	Im T // the imaginary part
}

// NewComplex gives the complex number re + i im. Formula: none; unit: that of the parts;
// errors: none.
func NewComplex[T Float](re, im T) Complex[T] { return Complex[T]{Re: re, Im: im} }
