package outdoorsound

import "math"

// BarrierPathDifferencePropagate is the Propagate form of BarrierPathDifference, with the six coordinates in
// the order source x and y, edge x and y, receiver x and y. The derivatives are exact. At the seam cr = 0 the
// rule of the other corner functions is used; where two of the three points are the same there is no single
// slope and the output is unavailable (*UnavailableError). Port of path_difference_model in src/barrier.rs.
func BarrierPathDifferencePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	names := []string{"source_x", "source_y", "edge_x", "edge_y", "receiver_x", "receiver_y"}
	limits := []limit{limFree, limFree, limFree, limFree, limFree, limFree}
	return run(names, limits, values, stdDevs, correlation,
		func() (T, error) {
			return BarrierPathDifference([2]T{values[0], values[1]}, [2]T{values[2], values[3]},
				[2]T{values[4], values[5]})
		},
		barrierPathDifferenceModel)
}

// BarrierPathDifferenceU is BarrierPathDifference for measured inputs.
func BarrierPathDifferenceU[T Float](sourceX, sourceY, edgeX, edgeY, receiverX, receiverY Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(sourceX, sourceY, edgeX, edgeY, receiverX, receiverY)
	return output(BarrierPathDifferencePropagate(v, s, nil))
}

// barrierCombo adds c * g over the six-coordinate gradients d.
func barrierCombo(terms ...barrierTerm) []float64 {
	g := make([]float64, 6)
	for _, t := range terms {
		for i, x := range t.d {
			g[i] += t.c * x
		}
	}
	return g
}

type barrierTerm struct {
	c float64
	d []float64
}

func barrierPathDifferenceModel(v []float64, c *ctx) (grad []float64, side int, err error) {
	sx, sy, ex, ey, rx, ry := v[0], v[1], v[2], v[3], v[4], v[5]
	ux, uy := ex-sx, ey-sy
	vx, vy := rx-ex, ry-ey
	wx, wy := rx-sx, ry-sy
	a := math.Hypot(ux, uy)
	b := math.Hypot(vx, vy)
	d := math.Hypot(wx, wy)
	if !(a > 0 && b > 0 && d > 0) {
		return nil, -1, &UnavailableError{Reason: "two of the three points are the same, so there is no single slope"}
	}
	dux := []float64{-1, 0, 1, 0, 0, 0}
	duy := []float64{0, -1, 0, 1, 0, 0}
	dvx := []float64{0, 0, -1, 0, 1, 0}
	dvy := []float64{0, 0, 0, -1, 0, 1}
	dwx := []float64{-1, 0, 0, 0, 1, 0}
	dwy := []float64{0, -1, 0, 0, 0, 1}
	ga := barrierCombo(barrierTerm{ux / a, dux}, barrierTerm{uy / a, duy})
	gb := barrierCombo(barrierTerm{vx / b, dvx}, barrierTerm{vy / b, dvy})
	gd := barrierCombo(barrierTerm{wx / d, dwx}, barrierTerm{wy / d, dwy})
	gdelta := barrierCombo(barrierTerm{1, ga}, barrierTerm{1, gb}, barrierTerm{-1, gd})
	gcr := barrierCombo(barrierTerm{vy, dux}, barrierTerm{ux, dvy}, barrierTerm{-vx, duy}, barrierTerm{-uy, dvx})
	cr := ux*vy - uy*vx
	delta := a + b - d
	negative := barrierCombo(barrierTerm{-1, gdelta})
	// The value jumps at the seam only when the edge lies outside the points (dt <= 0), by twice the excess path.
	dt := ux*vx + uy*vy
	step := 0.0
	if !(dt > 0) {
		step = 2 * math.Abs(delta)
	}
	active := 0
	if cr < 0 {
		active = 1
	}
	g, seam, err := c.corner([2][]float64{negative, gdelta}, active, cr, gcr, step)
	if err != nil {
		return nil, -1, err
	}
	if seam < 0 {
		seam = c.nearEdge(wx, dwx)
	}
	return g, seam, nil
}
