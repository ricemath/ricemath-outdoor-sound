//! Screening by a thin barrier: the path difference over the top edge, the Fresnel number, the
//! barrier attenuation in the form of the ISO 9613-2 equation with the coefficients as caller
//! inputs, and the approximation of Kurze and Anderson to the curve of Maekawa.
//!
//! Row `BARRIER-PATH-DIFFERENCE-AND-ATTENUATION`. Spec: `spec/barrier.yaml`.
//! Fixture replay and property tests: `tests/barrier.rs`.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn barrier_path_difference<T: Float>(source: [T; 2], edge: [T; 2], receiver: [T; 2]) -> Result<T, Error>
//! pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error>
//! pub fn barrier_attenuation<T: Float>(path_difference: T, wavelength: T, c2: T, c3: T, meteorological_factor: T) -> Result<T, Error>
//! pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error>
//! ```
//!
//! Geometry: a vertical section, points `[x, y]` with `y` up, the source left of the receiver
//! (`receiver[0] > source[0]`). With `a = |SE|`, `b = |ER|`, `d = |SR|` the path difference
//! is `z = a + b - d` when the edge is above the straight line from the source to the
//! receiver (no line of sight), else `z = -(a + b - d)`. The Fresnel number is
//! `N = 2 z / lambda`. The barrier attenuation in decibels is
//! `Dz = 10 log10(3 + (C2 / lambda) C3 z Kmet)`: the coefficients `C2` and `C3`, the
//! meteorological factor `Kmet` and the upper limits of `Dz` are values of the standard that
//! the caller gives and applies (this crate copies no table of a standard). The approximation
//! of Kurze and Anderson for `N >= 0` is `5 + 20 log10(s / tanh s)`, `s = sqrt(2 pi N)`, and
//! 5 dB at `N = 0`; negative `N` is not in 0.1.
//!
//! Inputs, checked first in the order of the arguments: each point with finite coordinates,
//! else `Error::InvalidInput` with the name of the point; `receiver[0] > source[0]`, else
//! `"receiver"`; `path_difference` finite (`crate::error::check_finite`); `wavelength`, `c2`
//! and `c3` finite and greater than 0 (`check_positive`); `meteorological_factor` finite in
//! `(0, 1]`, else `"meteorological_factor"`; `fresnel_number` finite and at least 0
//! (`check_non_negative`). `Error::NoValue`: the argument of the logarithm of `Dz` is not
//! greater than 0, or a result is not finite.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! barrier_path_difference:
//!     ux = ex - sx;  uy = ey - sy;  vx = rx - ex;  vy = ry - ey
//!     a = hypot(ux, uy);  b = hypot(vx, vy);  d = hypot(rx - sx, ry - sy)
//!     cr = ux vy - uy vx;  dt = ux vx + uy vy
//!     if dt > 0:  delta = ((2 cr) (cr / (a b + dt))) / (a + b + d)
//!     else:       delta = 2 (a b - dt) / (a + b + d)
//!     result: delta when cr < 0 (edge above the line), else -delta
//! fresnel_number:              (2 z) / lambda
//! barrier_attenuation:         g = (((c2 / lambda) c3) z) kmet;  10 log10(3 + g)
//! kurze_anderson_attenuation:  N = 0: 5;  else s = sqrt((2 T::PI) N);  5 + 20 log10(s / tanh(s))
//! ```
//!
//! The textbook form `a + b - d` cancels when the edge is near the line of sight or far away:
//! the fixture rows with the edge at `y = 1e-6` and at `x = 1e4` reject it.

use crate::error::{
    Error, check_finite, check_non_negative, check_positive, invalid, no_value, value,
};
use crate::float::Float;

/// Finds the extra distance sound travels over a wall edge. Use it to prepare the geometry of a thin noise barrier.
/// The signed excess path `z = +-(|SE| + |ER| - |SR|)` over a thin barrier edge.
///
/// Points are `[x, y]`, with `y` up, in any one length unit; the result uses that unit.
/// The sign is positive above the source-receiver line and negative below it.
/// All coordinates must be finite and `receiver[0] > source[0]`.
/// The cross-product form in the module doc avoids cancellation near the line.
///
/// # How it fits
/// Pass the result to [`crate::fresnel_number`] or [`crate::barrier_attenuation`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first non-finite point, or `"receiver"` for
/// an invalid horizontal ordering. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_path_difference;
/// let z = barrier_path_difference([0.0_f64, 0.0], [1.0, 0.0], [2.0, 0.0]).unwrap();
/// assert!(z.abs() < f64::EPSILON);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-34, pp. 90-91: formula, read directly.
/// - Method: `docs/methods/barrier.md#barrier_path_difference`.
/// <!-- bibliography:end -->
pub fn barrier_path_difference<T: Float>(
    source: [T; 2],
    edge: [T; 2],
    receiver: [T; 2],
) -> Result<T, Error> {
    for coordinate in source {
        check_finite("source", coordinate)?;
    }
    for coordinate in edge {
        check_finite("edge", coordinate)?;
    }
    for coordinate in receiver {
        check_finite("receiver", coordinate)?;
    }
    let [sx, sy] = source;
    let [ex, ey] = edge;
    let [rx, ry] = receiver;
    if rx <= sx {
        return Err(invalid("receiver", "must be to the right of source"));
    }
    let ux = ex - sx;
    let uy = ey - sy;
    let vx = rx - ex;
    let vy = ry - ey;
    let a = ux.hypot(uy);
    let b = vx.hypot(vy);
    let d = (rx - sx).hypot(ry - sy);
    let cr = ux * vy - uy * vx;
    let dt = ux * vx + uy * vy;
    let delta = if dt > T::ZERO {
        ((T::TWO * cr) * (cr / (a * b + dt))) / (a + b + d)
    } else {
        T::TWO * (a * b - dt) / (a + b + d)
    };
    value(if cr < T::ZERO { delta } else { -delta })
}

/// Compares the extra path around an edge with the sound wavelength. Use it to prepare a barrier diffraction estimate.
/// The dimensionless Fresnel number `N = (2 z) / wavelength`.
///
/// `path_difference` is signed and finite; `wavelength` must be finite and positive.
/// Both lengths use the same unit. Negative Fresnel numbers are returned unchanged.
///
/// # How it fits
/// Converts [`crate::barrier_path_difference`] for use by [`crate::kurze_anderson_attenuation`].
/// Read about [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number).
///
/// # Errors
///
/// [`Error::InvalidInput`] names `"path_difference"` or `"wavelength"` when its
/// input rule fails. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::fresnel_number;
/// assert_eq!(fresnel_number(1.0_f64, 2.0).unwrap().to_bits(), 1.0_f64.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-36, pp. 90-91: formula, read directly.
/// - Method: `docs/methods/barrier.md#fresnel_number`.
/// <!-- bibliography:end -->
pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error> {
    check_finite("path_difference", path_difference)?;
    check_positive("wavelength", wavelength)?;
    value((T::TWO * path_difference) / wavelength)
}

/// Finds the sound loss from a barrier with caller-supplied coefficients. Use it when applying the barrier equation with chosen weather and geometry factors.
/// Barrier attenuation `10 log10(3 + (c2 / wavelength) c3 z Kmet)` in decibels.
///
/// `path_difference` is finite and uses the same length unit as `wavelength`.
/// `wavelength`, `c2` and `c3` must be finite and positive; the dimensionless
/// `meteorological_factor` must be finite in `(0, 1]`. The caller supplies the
/// coefficients and applies any attenuation limit; no upper limit is imposed here.
///
/// # How it fits
/// Uses [`crate::barrier_path_difference`]; include its loss in [`crate::receiver_level`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first argument that fails its input rule.
/// [`Error::NoValue`] means the logarithm argument is not positive or the result
/// is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_attenuation;
/// let dz = barrier_attenuation(0.0_f64, 1.0, 1.0, 1.0, 1.0).unwrap();
/// assert!((dz - 10.0 * 3.0_f64.log10()).abs() < 1e-14);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 21: formula, read directly.
/// - Maekawa, Z. 1968, Noise reduction by screens, missing: see-also, not read.
/// - Method: `docs/methods/barrier.md#barrier_attenuation`.
/// <!-- bibliography:end -->
pub fn barrier_attenuation<T: Float>(
    path_difference: T,
    wavelength: T,
    c2: T,
    c3: T,
    meteorological_factor: T,
) -> Result<T, Error> {
    check_finite("path_difference", path_difference)?;
    check_positive("wavelength", wavelength)?;
    check_positive("c2", c2)?;
    check_positive("c3", c3)?;
    check_positive("meteorological_factor", meteorological_factor)?;
    if meteorological_factor > T::ONE {
        return Err(invalid("meteorological_factor", "must be at most 1"));
    }
    let g = (((c2 / wavelength) * c3) * path_difference) * meteorological_factor;
    let argument = T::from_f64(3.0) + g;
    if argument > T::ZERO {
        value(T::TEN * argument.log10())
    } else {
        Err(no_value("the logarithm argument must be positive"))
    }
}

/// Estimates the sound loss over a barrier from its Fresnel number. Use it for the nonnegative branch of the Kurze-Anderson approximation.
/// The Kurze-Anderson approximation `5 + 20 log10(s / tanh(s))` in decibels,
/// where `s = sqrt(2 pi N)` and `N` is the dimensionless `fresnel_number`.
///
/// `fresnel_number` must be finite and non-negative. At zero the result is exactly
/// 5 dB. The negative Fresnel branch is outside this approximation's domain.
///
/// # How it fits
/// Uses [`crate::fresnel_number`] as an alternative estimate to [`crate::barrier_attenuation`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names `"fresnel_number"` when it is not finite and
/// non-negative. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::kurze_anderson_attenuation;
/// assert_eq!(kurze_anderson_attenuation(0.0_f64).unwrap().to_bits(), 5.0_f64.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-35, pp. 90-91: formula, read directly.
/// - Federal Aviation Administration 2022, Aviation Environmental Design Tool (AEDT) Version 3e Technical Manual, eq. 4-41, p. 206: formula, read directly.
/// - Kurze, U. J. and Anderson, G. S. 1971, Sound attenuation by barriers, missing: see-also, not read.
/// - Method: `docs/methods/barrier.md#kurze_anderson_attenuation`.
/// <!-- bibliography:end -->
pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error> {
    check_non_negative("fresnel_number", fresnel_number)?;
    if fresnel_number <= T::ZERO {
        return Ok(T::from_f64(5.0));
    }
    let s = ((T::TWO * T::PI) * fresnel_number).sqrt();
    value(T::from_f64(5.0) + T::from_f64(20.0) * (s / s.tanh()).log10())
}

use crate::uncertain::{
    Ctx, FREE, Measured, NON_NEGATIVE, POSITIVE, Propagated, UNIT_HALF_OPEN, Unavailable,
    Uncertain, UncertainError, corner, near_edge, run,
};

/// Adds `c * g` terms of six-coordinate gradients.
fn combo(terms: &[(f64, [f64; 6])]) -> [f64; 6] {
    let mut g = [0.0; 6];
    for (c, d) in terms {
        for (out, x) in g.iter_mut().zip(d) {
            *out += c * x;
        }
    }
    g
}

/// The output and gradient of `z = +-(|SE| + |ER| - |SR|)` for the six coordinates.
///
/// Each side of the sign of `cr` has the gradient `+-(da + db - dd)`; the seam is `cr = 0`.
/// `|SE| + |ER| - |SR|` equals the closed form of the plain call, so its derivative is exact.
fn path_difference_model(
    v: &[f64; 6],
    ctx: &Ctx<6>,
) -> Result<([f64; 6], Option<usize>), Unavailable> {
    let [sx, sy, ex, ey, rx, ry] = *v;
    let (ux, uy) = (ex - sx, ey - sy);
    let (vx, vy) = (rx - ex, ry - ey);
    let (wx, wy) = (rx - sx, ry - sy);
    let a = libm::hypot(ux, uy);
    let b = libm::hypot(vx, vy);
    let d = libm::hypot(wx, wy);
    if !(a > 0.0 && b > 0.0 && d > 0.0) {
        return Err(Unavailable {
            reason: "two of the three points are the same, so there is no single slope",
        });
    }
    let dux = [-1.0, 0.0, 1.0, 0.0, 0.0, 0.0];
    let duy = [0.0, -1.0, 0.0, 1.0, 0.0, 0.0];
    let dvx = [0.0, 0.0, -1.0, 0.0, 1.0, 0.0];
    let dvy = [0.0, 0.0, 0.0, -1.0, 0.0, 1.0];
    let dwx = [-1.0, 0.0, 0.0, 0.0, 1.0, 0.0];
    let dwy = [0.0, -1.0, 0.0, 0.0, 0.0, 1.0];
    let ga = combo(&[(ux / a, dux), (uy / a, duy)]);
    let gb = combo(&[(vx / b, dvx), (vy / b, dvy)]);
    let gd = combo(&[(wx / d, dwx), (wy / d, dwy)]);
    let gdelta = combo(&[(1.0, ga), (1.0, gb), (-1.0, gd)]);
    let gcr = combo(&[(vy, dux), (ux, dvy), (-vx, duy), (-uy, dvx)]);
    let cr = ux * vy - uy * vx;
    let delta = a + b - d;
    let negative = combo(&[(-1.0, gdelta)]);
    // The value jumps at the seam only when the edge lies outside the points (`dt <= 0`), by
    // twice the excess path there; when the edge lies between them the excess path is 0 on the seam.
    let dt = ux * vx + uy * vy;
    let step = if dt > 0.0 { 0.0 } else { 2.0 * delta.abs() };
    let (g, seam) = corner(
        ctx,
        [negative, gdelta],
        usize::from(cr < 0.0),
        cr,
        &gcr,
        step,
    )?;
    Ok((g, seam.or(near_edge(ctx, wx, &dwx))))
}

/// Finds the signed path difference and its propagated uncertainty. Use it when the six coordinates have standard deviations, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays hold the coordinates in the order of [`barrier_path_difference`]: source x and y, edge x and y, receiver x and y.
/// `correlation` is `None` for independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The derivatives are exact. At the seam `cr = 0` the rule of the other corner functions is used.
///
/// # How it fits
/// [`barrier_path_difference_u`] takes one `Measured` for each coordinate and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable: two of the three points are the same, or the value jumps at the seam.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_path_difference_propagate;
/// let v = [0.0_f64, 0.0, 10.0, 0.45, 30.0, 1.5];
/// let s = [0.0_f64, 0.0, 0.001, 0.001, 0.0, 0.0];
/// let p = barrier_path_difference_propagate(&v, &s, None).unwrap();
/// assert_eq!(p.gradient.len(), 6);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `barrier_path_difference`.
/// <!-- bibliography:end -->
pub fn barrier_path_difference_propagate<T: Float + Copy>(
    values: &[T; 6],
    std_devs: &[T; 6],
    correlation: Option<&[[T; 6]; 6]>,
) -> Result<Propagated<T, 6>, UncertainError> {
    let [sx, sy, ex, ey, rx, ry] = *values;
    run(
        [
            "source_x",
            "source_y",
            "edge_x",
            "edge_y",
            "receiver_x",
            "receiver_y",
        ],
        [FREE; 6],
        values,
        std_devs,
        correlation,
        || barrier_path_difference([sx, sy], [ex, ey], [rx, ry]),
        path_difference_model,
    )
}

/// Finds the signed path difference for measured coordinates. Use it when each coordinate has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each coordinate, in the order of [`barrier_path_difference`].
///
/// # How it fits
/// [`barrier_path_difference`] is the plain call. [`barrier_path_difference_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`barrier_path_difference_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{barrier::{barrier_path_difference, barrier_path_difference_u}, uncertain::Measured};
/// let m = |v: f64| Measured::exact(v);
/// let r = barrier_path_difference_u(m(0.0), m(0.0), m(10.0), m(0.45), m(30.0), m(1.5)).unwrap();
/// let plain = barrier_path_difference([0.0_f64, 0.0], [10.0, 0.45], [30.0, 1.5]).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `barrier_path_difference`.
/// <!-- bibliography:end -->
pub fn barrier_path_difference_u<T: Float + Copy>(
    source_x: Measured<T>,
    source_y: Measured<T>,
    edge_x: Measured<T>,
    edge_y: Measured<T>,
    receiver_x: Measured<T>,
    receiver_y: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    let all = [source_x, source_y, edge_x, edge_y, receiver_x, receiver_y];
    barrier_path_difference_propagate(&all.map(|m| m.value()), &all.map(|m| m.std_dev()), None)
        .map(|p| p.output)
}

/// The slope of the Kurze-Anderson attenuation for the Fresnel number `n >= 0` (the limit at 0).
fn kurze_slope(n: f64) -> f64 {
    use core::f64::consts::{LN_10, PI};
    let w = 2.0 * PI * n;
    let k = 20.0 / LN_10;
    if w < 0.01 {
        let g = 1.0 + w / 3.0 - w * w / 45.0 + 2.0 * w * w * w / 945.0 - w * w * w * w / 4725.0;
        let dg = 1.0 / 3.0 - 2.0 * w / 45.0 + 6.0 * w * w / 945.0 - 4.0 * w * w * w / 4725.0;
        k * dg / g * 2.0 * PI
    } else {
        let x = libm::sqrt(w);
        let c = 1.0 / libm::tanh(x);
        let sh = libm::sinh(x);
        k * (c - x / (sh * sh)) / (x * c) * PI / x
    }
}

/// Finds the Fresnel number and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`fresnel_number`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`fresnel_number_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::barrier::fresnel_number_propagate;
/// let p = fresnel_number_propagate(&[1.0, 0.5], &[0.05, 0.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 2);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `fresnel_number`.
/// <!-- bibliography:end -->
pub fn fresnel_number_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    run(
        ["path_difference", "wavelength"],
        [FREE, POSITIVE],
        values,
        std_devs,
        correlation,
        || fresnel_number(values[0], values[1]),
        |v, _| {
            let [pd, wl] = *v;
            Ok(([2.0 / wl, -2.0 * pd / (wl * wl)], None))
        },
    )
}

/// Finds the Fresnel number for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`fresnel_number`].
///
/// # How it fits
/// [`fresnel_number`] is the plain call. [`fresnel_number_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`fresnel_number_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{barrier::{fresnel_number, fresnel_number_u}, uncertain::Measured};
/// let r = fresnel_number_u(Measured::new(1.0_f64, 0.05).unwrap(), Measured::new(0.5, 0.0).unwrap()).unwrap();
/// let plain = fresnel_number(1.0_f64, 0.5).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `fresnel_number`.
/// <!-- bibliography:end -->
pub fn fresnel_number_u<T: Float + Copy>(
    path_difference: Measured<T>,
    wavelength: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    fresnel_number_propagate(
        &[path_difference.value(), wavelength.value()],
        &[path_difference.std_dev(), wavelength.std_dev()],
        None,
    )
    .map(|p| p.output)
}

/// Finds the barrier attenuation and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`barrier_attenuation`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`barrier_attenuation_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_attenuation_propagate;
/// let p = barrier_attenuation_propagate(&[1.0, 0.5, 20.0, 1.0, 0.9], &[0.05, 0.0, 0.0, 0.0, 0.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 5);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `barrier_attenuation`.
/// <!-- bibliography:end -->
pub fn barrier_attenuation_propagate<T: Float + Copy>(
    values: &[T; 5],
    std_devs: &[T; 5],
    correlation: Option<&[[T; 5]; 5]>,
) -> Result<Propagated<T, 5>, UncertainError> {
    run(
        [
            "path_difference",
            "wavelength",
            "c2",
            "c3",
            "meteorological_factor",
        ],
        [FREE, POSITIVE, POSITIVE, POSITIVE, UNIT_HALF_OPEN],
        values,
        std_devs,
        correlation,
        || barrier_attenuation(values[0], values[1], values[2], values[3], values[4]),
        |v, _| {
            let [pd, wl, c2, c3, mf] = *v;
            let g = (((c2 / wl) * c3) * pd) * mf;
            let k = 10.0 / (core::f64::consts::LN_10 * (3.0 + g));
            Ok((
                [
                    k * c2 * c3 * mf / wl,
                    -k * g / wl,
                    k * c3 * pd * mf / wl,
                    k * c2 * pd * mf / wl,
                    k * c2 * c3 * pd / wl,
                ],
                None,
            ))
        },
    )
}

/// Finds the barrier attenuation for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`barrier_attenuation`].
///
/// # How it fits
/// [`barrier_attenuation`] is the plain call. [`barrier_attenuation_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`barrier_attenuation_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{barrier::{barrier_attenuation, barrier_attenuation_u}, uncertain::Measured};
/// let r = barrier_attenuation_u(Measured::new(1.0_f64, 0.05).unwrap(), Measured::new(0.5, 0.0).unwrap(), Measured::new(20.0, 0.0).unwrap(), Measured::new(1.0, 0.0).unwrap(), Measured::new(0.9, 0.0).unwrap()).unwrap();
/// let plain = barrier_attenuation(1.0_f64, 0.5, 20.0, 1.0, 0.9).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `barrier_attenuation`.
/// <!-- bibliography:end -->
pub fn barrier_attenuation_u<T: Float + Copy>(
    path_difference: Measured<T>,
    wavelength: Measured<T>,
    c2: Measured<T>,
    c3: Measured<T>,
    meteorological_factor: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    barrier_attenuation_propagate(
        &[
            path_difference.value(),
            wavelength.value(),
            c2.value(),
            c3.value(),
            meteorological_factor.value(),
        ],
        &[
            path_difference.std_dev(),
            wavelength.std_dev(),
            c2.std_dev(),
            c3.std_dev(),
            meteorological_factor.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

/// Finds the Kurze-Anderson attenuation and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`kurze_anderson_attenuation`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`kurze_anderson_attenuation_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::barrier::kurze_anderson_attenuation_propagate;
/// let p = kurze_anderson_attenuation_propagate(&[2.0], &[0.1], None).unwrap();
/// assert_eq!(p.gradient.len(), 1);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `kurze_anderson_attenuation`.
/// <!-- bibliography:end -->
pub fn kurze_anderson_attenuation_propagate<T: Float + Copy>(
    values: &[T; 1],
    std_devs: &[T; 1],
    correlation: Option<&[[T; 1]; 1]>,
) -> Result<Propagated<T, 1>, UncertainError> {
    run(
        ["fresnel_number"],
        [NON_NEGATIVE],
        values,
        std_devs,
        correlation,
        || kurze_anderson_attenuation(values[0]),
        |v, ctx| {
            let seam = (ctx.u[0] > 0.0 && v[0] <= 2.0 * ctx.u[0]).then_some(0);
            Ok(([kurze_slope(v[0])], seam))
        },
    )
}

/// Finds the Kurze-Anderson attenuation for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`kurze_anderson_attenuation`].
///
/// # How it fits
/// [`kurze_anderson_attenuation`] is the plain call. [`kurze_anderson_attenuation_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`kurze_anderson_attenuation_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{barrier::{kurze_anderson_attenuation, kurze_anderson_attenuation_u}, uncertain::Measured};
/// let r = kurze_anderson_attenuation_u(Measured::new(2.0_f64, 0.1).unwrap()).unwrap();
/// let plain = kurze_anderson_attenuation(2.0_f64).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `kurze_anderson_attenuation`.
/// <!-- bibliography:end -->
pub fn kurze_anderson_attenuation_u<T: Float + Copy>(
    fresnel_number: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    kurze_anderson_attenuation_propagate(
        &[fresnel_number.value()],
        &[fresnel_number.std_dev()],
        None,
    )
    .map(|p| p.output)
}

#[rustfmt::skip]
#[path = "generated/barrier.rs"]
mod forms;
pub use forms::*;
