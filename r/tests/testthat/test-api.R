# Given valid input, when a public function is called, then the result is the C result.
test_that("public functions return numbers and complex numbers", {
  alpha <- attenuation_coefficient(1000, 293.15, 50, 101325)
  expect_true(is.numeric(alpha) && alpha > 0)
  path <- barrier_path_difference(c(0, 1), c(20, 4), c(50, 1.5))
  expect_true(is.finite(fresnel_number(path, 0.343)))
  z <- delany_bazley_impedance(1000, 20000)
  expect_true(is.complex(z))
  r <- plane_wave_reflection_coefficient(c(Re(z), Im(z)), 0.5)
  expect_true(is.complex(r))
  expect_true(is.finite(a_weighted_level(c(60, 70), c(-3, 1))))
  expect_true(is.finite(receiver_level(90, 0, c(3, 4))))
  expect_true(is.finite(point_source_level(100, 1, 50)))
  expect_match(rm_version(), "^[0-9]+[.][0-9]+")
})

# Given input the C library rejects, when a function is called, then R gets an error and goes on.
test_that("rejected input signals a classed error", {
  err <- tryCatch(attenuation_coefficient(-1, 293.15, 50, 101325), error = function(e) e)
  expect_s3_class(err, "ricemath_outdoorsound_error")
  expect_equal(err$kind, "invalid_input")
  expect_equal(err$input, "frequency")
  expect_true(is.finite(point_source_level(100, 1, 50)))
  expect_error(saturation_pressure_ratio(NaN), class = "ricemath_outdoorsound_error")
  expect_error(a_weighted_level(c(1, 2), 1), "same length")
  expect_error(fresnel_number("a", 1), "one number")
  expect_error(barrier_path_difference(1, 2, 3), "2 numbers")
  expect_equal(error_kind_name(0L), "ok")
})
