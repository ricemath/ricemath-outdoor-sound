package outdoorsound_test

import (
	"errors"
	"fmt"

	outdoorsound "ricemath.com/outdoor-sound"
)

func ExamplePointSourceLevel() {
	// docs:start
	level, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Receiver level: %.10g dB\n", level)
	// docs:end

	// Output:
	// Receiver level: 55.02850127 dB
}

func ExampleBarrierPathDifference() {
	delta, err := outdoorsound.BarrierPathDifference(
		[2]float64{0, 0}, [2]float64{5, 1}, [2]float64{10, 0})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Barrier path difference: %.10g m\n", delta)
	// Output:
	// Barrier path difference: 0.1980390272 m
}

func ExamplePathLengthDifference() {
	delta, err := outdoorsound.PathLengthDifference(1.5, 1.5, 10)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Ground path difference: %.10g m\n", delta)
	// Output:
	// Ground path difference: 0.4403065089 m
}

func ExampleRayRadiusOfCurvature() {
	radius, err := outdoorsound.RayRadiusOfCurvature(343.0, -0.1, 0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Ray radius: %.10g m\n", radius)
	// Output:
	// Ray radius: 3430 m
}

func Example_errors() {
	// docs:start
	_, err := outdoorsound.PointSourceLevel(100.0, 1.0, 0.0)
	fmt.Printf("Invalid input: %t\n", errors.Is(err, outdoorsound.ErrInvalidInput))
	var input *outdoorsound.InvalidInputError
	if errors.As(err, &input) {
		fmt.Printf("Argument: %s\nReason: %s\n", input.Name, input.Reason)
	}
	fmt.Printf("Error: %v\n", err)
	// docs:end

	// Output:
	// Invalid input: true
	// Argument: distance
	// Reason: must be greater than 0
	// Error: invalid input distance: must be greater than 0
}

func ExamplePointSourceLevelU() {
	// uncertain-docs:start
	plain, err := outdoorsound.PointSourceLevel(100.0, 1.0, 50.0)
	if err != nil {
		panic(err)
	}
	u, err := outdoorsound.PointSourceLevelU(outdoorsound.Measured[float64]{Value: 100.0, StdDev: 0.0}, outdoorsound.Measured[float64]{Value: 1.0, StdDev: 0.0}, outdoorsound.Measured[float64]{Value: 50.0, StdDev: 0.5})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Plain: %.10g\n", plain)
	fmt.Printf("Value: %.10g\n", u.Value)
	fmt.Printf("Standard deviation: %.6g\n", u.StdDev)
	// uncertain-docs:end

	// Output:
	// Plain: 55.02850127
	// Value: 55.02850127
	// Standard deviation: 0.0868589
}
