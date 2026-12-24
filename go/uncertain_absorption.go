package outdoorsound

// U and Propagate forms of the absorption, barrier, ground and reflection functions (the Go side of the
// _u and _propagate functions of src/absorption.rs, src/barrier.rs, src/ground.rs and src/reflection.rs).
// Each U function takes one Measured for each input in the order of the plain function. Each Propagate
// function takes values, std_devs and an optional correlation matrix (nil for independent inputs) in
// the same order. Errors: *BadStdDevError, *BadCorrelationError, *BadLengthError, *UnavailableError and
// *PlainError (the error of the plain call, readable with errors.As).

import "math"

const ln10f = 2.302585092994046

func psatD(t float64) (p, dp float64) {
	x := math.Pow(TriplePointTemperature/t, 1.261)
	p = math.Pow(10, 4.6151-6.8346*x)
	return p, ln10f * p * 6.8346 * 1.261 * x / t
}

func molarD(rh, t, p float64) (h float64, g [3]float64) {
	ps, dps := psatD(t)
	k := ReferencePressure / p
	h = rh * ps * k
	return h, [3]float64{ps * k, rh * dps * k, -h / p}
}

func oxygenD(h, p float64) (v float64, g [2]float64) {
	a, b := 0.02+h, 0.391+h
	q := 40400.0 * h * a / b
	dq := 40400.0 * ((0.02+2.0*h)*b - h*a) / (b * b)
	k := p / ReferencePressure
	return k * (24.0 + q), [2]float64{k * dq, (24.0 + q) / ReferencePressure}
}

func nitrogenD(h, t, p float64) (v float64, g [3]float64) {
	tau := t / ReferenceTemperature
	e := math.Exp(-4.17 * (math.Pow(tau, -1.0/3.0) - 1.0))
	de := e * (4.17 / 3.0) * math.Pow(tau, -4.0/3.0) / ReferenceTemperature
	a := 9.0 + 280.0*h*e
	k := p / ReferencePressure
	ts := math.Pow(tau, -0.5)
	dt := 280.0*h*de*ts - 0.5*a*math.Pow(tau, -1.5)/ReferenceTemperature
	return k * a * ts, [3]float64{k * 280.0 * e * ts, k * dt, a * ts / ReferencePressure}
}

func debyeD(x, fr, f float64) (d, dx, dfr, df float64) {
	s := fr*fr + f*f
	return x * f * f * fr / s, f * f * fr / s, x * f * f * (f*f - fr*fr) / (s * s),
		2.0 * x * fr * fr * fr * f / (s * s)
}

func attenuationGrad(v []float64) []float64 {
	f, t, rh, p := v[0], v[1], v[2], v[3]
	h, dh := molarD(rh, t, p)
	_, og := oxygenD(h, p)
	fro, _ := oxygenD(h, p)
	frn, ng := nitrogenD(h, t, p)
	tau := t / ReferenceTemperature
	xo := 0.01275 * math.Exp(-2239.1/t)
	xn := 0.1068 * math.Exp(-3352.0/t)
	dxo, dxn := xo*2239.1/(t*t), xn*3352.0/(t*t)
	dO, oX, oR, oF := debyeD(xo, fro, f)
	dN, nX, nR, nF := debyeD(xn, frn, f)
	tm := math.Pow(tau, -2.5)
	ts := math.Sqrt(tau)
	cl := 1.84e-11 * (ReferencePressure / p)
	c := 8.686
	dF := c * (2.0*cl*ts*f + tm*(oF+nF))
	dT := c * (cl*f*f*0.5/ts/ReferenceTemperature -
		2.5*math.Pow(tau, -3.5)/ReferenceTemperature*(dO+dN) +
		tm*(oX*dxo+nX*dxn+oR*og[0]*dh[1]+nR*(ng[1]+ng[0]*dh[1])))
	dRH := c * tm * (oR*og[0] + nR*ng[0]) * dh[0]
	dP := c * (-cl/p*ts*f*f + tm*(oR*(og[1]+og[0]*dh[2])+nR*(ng[2]+ng[0]*dh[2])))
	return []float64{dF, dT, dRH, dP}
}

// fixed returns a model whose gradient does not depend on the context and has no seam.
func fixed(g func(v []float64) []float64) model {
	return func(v []float64, _ *ctx) ([]float64, int, error) { return g(v), -1, nil }
}

// SaturationPressureRatioPropagate gives the saturation pressure ratio, its standard deviation and the gradient.
func SaturationPressureRatioPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"temperature"}, []limit{limPositive}, values, stdDevs, correlation,
		func() (T, error) { return SaturationPressureRatio(values[0]) },
		fixed(func(v []float64) []float64 { _, d := psatD(v[0]); return []float64{d} }))
}

// SaturationPressureRatioU is SaturationPressureRatio for a measured temperature.
func SaturationPressureRatioU[T Float](temperature Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(temperature)
	return output(SaturationPressureRatioPropagate(v, s, nil))
}

// MolarConcentrationWaterVapourPropagate is the Propagate form of MolarConcentrationWaterVapour.
func MolarConcentrationWaterVapourPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"relative_humidity", "temperature", "pressure"},
		[]limit{limPercent, limPositive, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return MolarConcentrationWaterVapour(values[0], values[1], values[2]) },
		fixed(func(v []float64) []float64 { _, d := molarD(v[0], v[1], v[2]); return d[:] }))
}

// MolarConcentrationWaterVapourU is MolarConcentrationWaterVapour for measured inputs.
func MolarConcentrationWaterVapourU[T Float](relativeHumidity, temperature, pressure Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(relativeHumidity, temperature, pressure)
	return output(MolarConcentrationWaterVapourPropagate(v, s, nil))
}

// RelaxationFrequencyOxygenPropagate is the Propagate form of RelaxationFrequencyOxygen.
func RelaxationFrequencyOxygenPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"molar_concentration", "pressure"}, []limit{limNonNeg, limPositive}, values, stdDevs,
		correlation, func() (T, error) { return RelaxationFrequencyOxygen(values[0], values[1]) },
		fixed(func(v []float64) []float64 { _, d := oxygenD(v[0], v[1]); return d[:] }))
}

// RelaxationFrequencyOxygenU is RelaxationFrequencyOxygen for measured inputs.
func RelaxationFrequencyOxygenU[T Float](molarConcentration, pressure Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(molarConcentration, pressure)
	return output(RelaxationFrequencyOxygenPropagate(v, s, nil))
}

// RelaxationFrequencyNitrogenPropagate is the Propagate form of RelaxationFrequencyNitrogen.
func RelaxationFrequencyNitrogenPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"molar_concentration", "temperature", "pressure"},
		[]limit{limNonNeg, limPositive, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return RelaxationFrequencyNitrogen(values[0], values[1], values[2]) },
		fixed(func(v []float64) []float64 { _, d := nitrogenD(v[0], v[1], v[2]); return d[:] }))
}

// RelaxationFrequencyNitrogenU is RelaxationFrequencyNitrogen for measured inputs.
func RelaxationFrequencyNitrogenU[T Float](molarConcentration, temperature, pressure Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(molarConcentration, temperature, pressure)
	return output(RelaxationFrequencyNitrogenPropagate(v, s, nil))
}

// AttenuationCoefficientPropagate is the Propagate form of AttenuationCoefficient.
func AttenuationCoefficientPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"frequency", "temperature", "relative_humidity", "pressure"},
		[]limit{limPositive, limPositive, limPercent, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return AttenuationCoefficient(values[0], values[1], values[2], values[3]) },
		fixed(attenuationGrad))
}

// AttenuationCoefficientU is AttenuationCoefficient for measured inputs.
func AttenuationCoefficientU[T Float](frequency, temperature, relativeHumidity, pressure Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(frequency, temperature, relativeHumidity, pressure)
	return output(AttenuationCoefficientPropagate(v, s, nil))
}

// FresnelNumberPropagate is the Propagate form of FresnelNumber.
func FresnelNumberPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"path_difference", "wavelength"}, []limit{limFree, limPositive}, values, stdDevs,
		correlation, func() (T, error) { return FresnelNumber(values[0], values[1]) },
		fixed(func(v []float64) []float64 { return []float64{2.0 / v[1], -2.0 * v[0] / (v[1] * v[1])} }))
}

// FresnelNumberU is FresnelNumber for measured inputs.
func FresnelNumberU[T Float](pathDifference, wavelength Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(pathDifference, wavelength)
	return output(FresnelNumberPropagate(v, s, nil))
}

// BarrierAttenuationPropagate is the Propagate form of BarrierAttenuation.
func BarrierAttenuationPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"path_difference", "wavelength", "c2", "c3", "meteorological_factor"},
		[]limit{limFree, limPositive, limPositive, limPositive, limUnitHalf}, values, stdDevs, correlation,
		func() (T, error) { return BarrierAttenuation(values[0], values[1], values[2], values[3], values[4]) },
		fixed(func(v []float64) []float64 {
			pd, wl, c2, c3, mf := v[0], v[1], v[2], v[3], v[4]
			g := (((c2 / wl) * c3) * pd) * mf
			k := 10.0 / (ln10f * (3.0 + g))
			return []float64{
				k * c2 * c3 * mf / wl, -k * g / wl, k * c3 * pd * mf / wl,
				k * c2 * pd * mf / wl, k * c2 * c3 * pd / wl,
			}
		}))
}

// BarrierAttenuationU is BarrierAttenuation for measured inputs.
func BarrierAttenuationU[T Float](pathDifference, wavelength, c2, c3, meteorologicalFactor Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(pathDifference, wavelength, c2, c3, meteorologicalFactor)
	return output(BarrierAttenuationPropagate(v, s, nil))
}

// PathLengthDifferencePropagate is the Propagate form of PathLengthDifference.
func PathLengthDifferencePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"source_height", "receiver_height", "distance"},
		[]limit{limNonNeg, limNonNeg, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return PathLengthDifference(values[0], values[1], values[2]) },
		fixed(func(v []float64) []float64 {
			hs, hr, d := v[0], v[1], v[2]
			a, b := hs-hr, hs+hr
			r1, r2 := math.Hypot(d, a), math.Hypot(d, b)
			s := r1 + r2
			k := 4.0 * hs * hr / (s * s)
			return []float64{4.0*hr/s - k*(a/r1+b/r2), 4.0*hs/s - k*(-a/r1+b/r2), -k * d * (1.0/r1 + 1.0/r2)}
		}))
}

// PathLengthDifferenceU is PathLengthDifference for measured inputs.
func PathLengthDifferenceU[T Float](sourceHeight, receiverHeight, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(sourceHeight, receiverHeight, distance)
	return output(PathLengthDifferencePropagate(v, s, nil))
}

// SpecularCosAnglePropagate is the Propagate form of SpecularCosAngle.
func SpecularCosAnglePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"source_height", "receiver_height", "distance"},
		[]limit{limNonNeg, limNonNeg, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return SpecularCosAngle(values[0], values[1], values[2]) },
		fixed(func(v []float64) []float64 {
			d := v[2]
			sum := v[0] + v[1]
			r := math.Hypot(d, sum)
			r3 := r * r * r
			return []float64{d * d / r3, d * d / r3, -sum * d / r3}
		}))
}

// SpecularCosAngleU is SpecularCosAngle for measured inputs.
func SpecularCosAngleU[T Float](sourceHeight, receiverHeight, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(sourceHeight, receiverHeight, distance)
	return output(SpecularCosAnglePropagate(v, s, nil))
}

func twoRayDual(v, t []float64) float64 {
	hs, hr, d, k, qr, qi := v[0], v[1], v[2], v[3], v[4], v[5]
	dhs, dhr, dd, dk, dqr, dqi := t[0], t[1], t[2], t[3], t[4], t[5]
	a, b := hs-hr, hs+hr
	r1, r2 := math.Hypot(d, a), math.Hypot(d, b)
	dr1 := (a*(dhs-dhr) + d*dd) / r1
	dr2 := (b*(dhs+dhr) + d*dd) / r2
	rho := r1 / r2
	drho := (dr1 - rho*dr2) / r2
	delta := 4.0 * hs * (hr / (r1 + r2))
	phi := k * delta
	slopePhi := delta*dk + k*(dr2-dr1)
	c, s := math.Cos(phi), math.Sin(phi)
	aa := qr*c + qi*s
	bb := qi*c - qr*s
	daa := c*dqr + s*dqi + bb*slopePhi
	dbb := c*dqi - s*dqr - aa*slopePhi
	wr, wi := rho*aa, rho*bb
	dwr := drho*aa + rho*daa
	dwi := drho*bb + rho*dbb
	m := (1.0+wr)*(1.0+wr) + wi*wi
	return -(10.0 / ln10f) * (2.0*(1.0+wr)*dwr + 2.0*wi*dwi) / m
}

// TwoRayExcessAttenuationPropagate is the Propagate form of TwoRayExcessAttenuation. The inputs are
// source_height, receiver_height, distance, wavenumber, reflection_re and reflection_im.
func TwoRayExcessAttenuationPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"source_height", "receiver_height", "distance", "wavenumber", "reflection_re", "reflection_im"},
		[]limit{limNonNeg, limNonNeg, limPositive, limPositive, limFree, limFree}, values, stdDevs, correlation,
		func() (T, error) {
			return TwoRayExcessAttenuation(values[0], values[1], values[2], values[3], NewComplex(values[4], values[5]))
		},
		fixed(func(v []float64) []float64 {
			g := make([]float64, 6)
			for i := range g {
				g[i] = twoRayDual(v, unit(6, i))
			}
			return g
		}))
}

// TwoRayExcessAttenuationU is TwoRayExcessAttenuation for measured inputs.
func TwoRayExcessAttenuationU[T Float](sourceHeight, receiverHeight, distance, wavenumber Measured[T],
	reflection MeasuredComplex[T],
) (Uncertain[T], error) {
	v, s := measuredSlices(sourceHeight, receiverHeight, distance, wavenumber, reflection.Re, reflection.Im)
	return output(TwoRayExcessAttenuationPropagate(v, s, nil))
}

// DelanyBazleyImpedancePropagate is the Propagate form of DelanyBazleyImpedance; each part has a gradient.
func DelanyBazleyImpedancePropagate[T Float](values, stdDevs []T, correlation [][]T) (PropagatedComplex[T], error) {
	part := func(isIm bool) (Propagated[T], error) {
		return run([]string{"frequency", "flow_resistivity"}, []limit{limPositive, limPositive}, values, stdDevs,
			correlation,
			func() (T, error) {
				z, err := DelanyBazleyImpedance(values[0], values[1])
				if isIm {
					return z.Im, err
				}
				return z.Re, err
			},
			fixed(func(v []float64) []float64 {
				f, sigma := v[0], v[1]
				x := 1000.0 * (f / sigma)
				p, e := 9.08*math.Pow(x, -0.75), 0.75
				if isIm {
					p, e = -11.9*math.Pow(x, -0.73), 0.73
				}
				return []float64{-e * p / f, e * p / sigma}
			}))
	}
	re, err := part(false)
	if err != nil {
		return PropagatedComplex[T]{}, err
	}
	im, err := part(true)
	if err != nil {
		return PropagatedComplex[T]{}, err
	}
	return PropagatedComplex[T]{Re: re, Im: im}, nil
}

// DelanyBazleyImpedanceU is DelanyBazleyImpedance for measured inputs; each part has a standard deviation.
func DelanyBazleyImpedanceU[T Float](frequency, flowResistivity Measured[T]) (UncertainComplex[T], error) {
	v, s := measuredSlices(frequency, flowResistivity)
	return outputComplex(DelanyBazleyImpedancePropagate(v, s, nil))
}

// PlaneWaveReflectionCoefficientPropagate is the Propagate form of PlaneWaveReflectionCoefficient. The
// inputs are impedance_re, impedance_im and cos_angle.
func PlaneWaveReflectionCoefficientPropagate[T Float](values, stdDevs []T, correlation [][]T) (PropagatedComplex[T], error) {
	part := func(isIm bool) (Propagated[T], error) {
		return run([]string{"impedance_re", "impedance_im", "cos_angle"},
			[]limit{limNonNeg, limFree, limClosedUnit}, values, stdDevs, correlation,
			func() (T, error) {
				r, err := PlaneWaveReflectionCoefficient(NewComplex(values[0], values[1]), values[2])
				if isIm {
					return r.Im, err
				}
				return r.Re, err
			},
			fixed(func(v []float64) []float64 {
				zr, zi, a := v[0], v[1], v[2]
				// R = N / D with N = Z a - 1, D = Z a + 1; dN = dD, so dR = 2 dN / D^2.
				dr, di := zr*a+1.0, zi*a
				d2r, d2i := dr*dr-di*di, 2.0*dr*di
				n2 := d2r*d2r + d2i*d2i
				invR, invI := 2.0*d2r/n2, -2.0*d2i/n2
				g := make([]float64, 3)
				tangents := [3][2]float64{{a, 0.0}, {0.0, a}, {zr, zi}}
				for i, t := range tangents {
					re := t[0]*invR - t[1]*invI
					im := t[0]*invI + t[1]*invR
					if isIm {
						g[i] = im
					} else {
						g[i] = re
					}
				}
				return g
			}))
	}
	re, err := part(false)
	if err != nil {
		return PropagatedComplex[T]{}, err
	}
	im, err := part(true)
	if err != nil {
		return PropagatedComplex[T]{}, err
	}
	return PropagatedComplex[T]{Re: re, Im: im}, nil
}

// PlaneWaveReflectionCoefficientU is PlaneWaveReflectionCoefficient for measured inputs.
func PlaneWaveReflectionCoefficientU[T Float](impedance MeasuredComplex[T], cosAngle Measured[T]) (UncertainComplex[T], error) {
	v, s := measuredSlices(impedance.Re, impedance.Im, cosAngle)
	return outputComplex(PlaneWaveReflectionCoefficientPropagate(v, s, nil))
}
