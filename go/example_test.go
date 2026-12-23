package outdoorsound_test

import (
	"errors"
	"fmt"

	outdoorsound "ricemath.com/outdoor-sound"
)

func ExampleSaturationPressureRatio() {
	// docs:start
	ratio, err := outdoorsound.SaturationPressureRatio(100.0)
	if err != nil {
		panic(err)
	}
	fmt.Printf("Saturation pressure ratio: %.10g\n", ratio)
	// docs:end

	// Output:
	// Saturation pressure ratio: 2.223511691e-20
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
	_, err := outdoorsound.SaturationPressureRatio(0.0)
	fmt.Printf("Invalid input: %t\n", errors.Is(err, outdoorsound.ErrInvalidInput))
	var input *outdoorsound.InvalidInputError
	if errors.As(err, &input) {
		fmt.Printf("Argument: %s\nReason: %s\n", input.Name, input.Reason)
	}
	fmt.Printf("Error: %v\n", err)
	// docs:end

	// Output:
	// Invalid input: true
	// Argument: temperature
	// Reason: must be greater than 0
	// Error: invalid input temperature: must be greater than 0
}

func ExampleSaturationPressureRatioU() {
	// uncertain-docs:start
	plain, err := outdoorsound.SaturationPressureRatio(293.15)
	if err != nil {
		panic(err)
	}
	u, err := outdoorsound.SaturationPressureRatioU(outdoorsound.Measured[float64]{Value: 293.15, StdDev: 0.5})
	if err != nil {
		panic(err)
	}
	fmt.Printf("Plain: %.10g\n", plain)
	fmt.Printf("Value: %.10g\n", u.Value)
	fmt.Printf("Standard deviation: %.6g\n", u.StdDev)
	// uncertain-docs:end

	// Output:
	// Plain: 0.0230607496
	// Value: 0.0230607496
	// Standard deviation: 0.000714034
}
