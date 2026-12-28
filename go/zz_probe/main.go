package main

import (
	"errors"
	"fmt"

	outdoorsound "ricemath.com/outdoor-sound"
)

func main() {
	l, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
	fmt.Printf("%.10g %v\n", l, err)
	_, err = outdoorsound.PointSourceLevel(100.0, 1.0, 0.0)
	fmt.Printf("%t %v\n", errors.Is(err, outdoorsound.ErrInvalidInput), err)
	var in *outdoorsound.InvalidInputError
	if errors.As(err, &in) {
		fmt.Printf("%s|%s\n", in.Name, in.Reason)
	}
	u, err := outdoorsound.PointSourceLevelU(outdoorsound.Measured[float64]{Value: 100, StdDev: 0}, outdoorsound.Measured[float64]{Value: 1, StdDev: 0}, outdoorsound.Measured[float64]{Value: 50, StdDev: 0.5})
	fmt.Printf("%.10g %.6g %v\n", u.Value, u.StdDev, err)
}
