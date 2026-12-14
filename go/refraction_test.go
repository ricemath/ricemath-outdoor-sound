package outdoorsound

import (
	"math"
	"testing"
)

func replayRefraction[T Float](t *testing.T) [3][2]int {
	t.Helper()
	var c [3][2]int
	set := func(i int, r report) { c[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "ray_radius_of_curvature", func(_ string, a []T) (T, error) { return RayRadiusOfCurvature(a[0], a[1], a[2]) }))
	set(1, replay(t, "ray_height", func(_ string, a []T) (T, error) { return RayHeight(a[0], a[1], a[2], a[3]) }))
	set(2, replay(t, "shadow_zone_distance", func(_ string, a []T) (T, error) { return ShadowZoneDistance(a[0], a[1], a[2], a[3]) }))
	return c
}

var wantRefraction = [3][2]int{{36, 11}, {86, 20}, {34, 20}}

func TestRayRadiusOfCurvatureRayHeightShadowZoneDistanceReplayF64(t *testing.T) {
	ensure(t, replayRefraction[float64](t) == wantRefraction, "counts")
}

func TestRayRadiusOfCurvatureRayHeightShadowZoneDistanceReplayF32(t *testing.T) {
	ensure(t, replayRefraction[float32](t) == wantRefraction, "counts")
}

func TestRayHeightStraightRayAndGradientDirection(t *testing.T) {
	for _, angle := range []float64{-0.4, 0, 0.3} {
		for _, d := range []float64{0, 1, 200} {
			straight := d * math.Sin(angle) / math.Cos(angle)
			z := must(RayHeight(340.0, 0, angle, d))
			ensure(t, math.Abs(z-straight) <= 1e-14*math.Abs(straight), "straight %g %g", z, straight)
			if d > 0 {
				ensure(t, must(RayHeight(340.0, 0.1, angle, d)) < z && must(RayHeight(340.0, -0.1, angle, d)) > z, "direction")
			}
		}
	}
}

func TestShadowZoneDistanceHorizontalRayReachesShadowHeight(t *testing.T) {
	for _, h := range []float64{0.1, 2, 100} {
		for _, g := range []float64{-0.1, -0.01, -1e-9} {
			d := must(ShadowZoneDistance(h, 0, 340.0, g))
			ensure(t, math.Abs(must(RayHeight(340.0, g, 0, d))/h-1) <= 1e-10, "h %g g %g", h, g)
		}
	}
}

func TestRayHeightPointsLieOnTheCircle(t *testing.T) {
	for _, g := range []float64{-0.1, 0.1} {
		for _, a := range []float64{-0.2, 0, 0.3} {
			r := must(RayRadiusOfCurvature(340.0, g, a))
			cx, cz := 340*math.Sin(a)/(g*math.Cos(a)), -340/g
			for _, d := range []float64{0, 50, 200} {
				z := must(RayHeight(340.0, g, a, d))
				ensure(t, math.Abs(math.Hypot(d-cx, z-cz)/r-1) <= 1e-10, "g %g a %g d %g", g, a, d)
			}
		}
	}
}

func TestRayRadiusOfCurvatureNoRadiusAndInvalidAngle(t *testing.T) {
	_, err := RayRadiusOfCurvature(340.0, 0, 0)
	ensure(t, errorOK("NoValue", err), "no radius: %v", err)
	_, err = RayHeight(340.0, 0.1, 2, 1)
	namedInvalid(t, err, "launch_angle")
}

func TestRayRadiusOfCurvatureRayHeightShadowZoneDistanceSinglePrecisionAgrees(t *testing.T) {
	for _, g := range []float32{-0.1, 0.1, 1e-9} {
		g64 := float64(g)
		r := float64(must(RayRadiusOfCurvature(float32(340), g, 0.3))) / must(RayRadiusOfCurvature(340.0, g64, 0.3))
		z := float64(must(RayHeight(float32(340), g, 0.3, 100))) / must(RayHeight(340.0, g64, 0.3, 100))
		x := float64(must(ShadowZoneDistance(float32(2), 1, 340, -abs(g)))) / must(ShadowZoneDistance(2.0, 1, 340, -math.Abs(g64)))
		ensure(t, math.Abs(r-1) <= 1e-4 && math.Abs(z-1) <= 1e-4 && math.Abs(x-1) <= 1e-4, "g %g: %g %g %g", g, r, z, x)
	}
}

func checkHorizontalEndpoint[T Float](t *testing.T) {
	t.Helper()
	g := fromF64[T](0.1)
	e := epsilon[T]()
	for _, sign := range []T{-1, 1} {
		_, err := RayHeight(T(1), sign*g, 0, 10)
		ensure(t, errorOK("NoValue", err), "beyond the circle: %v", err)
		ensure(t, must(RayHeight(T(1), sign, 0, 1))+sign == 0, "endpoint")
		_, err = RayHeight(T(1), sign*g, 0, T(10*(1-2*e)))
		ensure(t, err == nil, "inside: %v", err)
		_, err = RayHeight(T(1), sign*g, 0, T(10*(1+2*e)))
		ensure(t, errorOK("NoValue", err), "outside: %v", err)
	}
}

func TestRayHeightHorizontalEndpointRespectsInputPrecision(t *testing.T) {
	checkHorizontalEndpoint[float32](t)
	checkHorizontalEndpoint[float64](t)
}

func TestRayHeightVerticalEndpointAndShadowSymmetry(t *testing.T) {
	ensure(t, math.Abs(must(RayHeight(340.0, -1, 0, 340))-340) <= 1e-9, "endpoint")
	_, err := RayHeight(340.0, -1, 0, 341)
	ensure(t, errorOK("NoValue", err), "beyond: %v", err)
	ensure(t, must(ShadowZoneDistance(1.0, 5, 340, -0.1)) == must(ShadowZoneDistance(5.0, 1, 340, -0.1)), "symmetry")
}

func TestRayRadiusOfCurvatureRayHeightShadowZoneDistanceInputErrorsPrecedeModelErrors(t *testing.T) {
	_, err := RayRadiusOfCurvature(0.0, 0, 2)
	namedInvalid(t, err, "sound_speed")
	_, err = RayHeight(340.0, 1, 2, -1)
	namedInvalid(t, err, "launch_angle")
	_, err = ShadowZoneDistance(-1.0, -1, 0, 0)
	namedInvalid(t, err, "source_height")
	_, err = ShadowZoneDistance(340.0, 0, 340, -1)
	ensure(t, errorOK("NoValue", err), "height at H: %v", err)
}

func TestRayRadiusOfCurvatureErrorsAs(t *testing.T) {
	_, err := RayRadiusOfCurvature(340.0, math.NaN(), 0)
	namedInvalid(t, err, "gradient")
	_, err = RayRadiusOfCurvature(340.0, 0.1, math.Pi/2)
	namedInvalid(t, err, "launch_angle")
}
