//! The replay helper accepts the oracle and rejects wrong results: each `should_panic` test
//! gives the helper a broken result and expects the panic with the list of failed rows. The
//! accept tests feed the helper the fixture values themselves (no function of the crate), so
//! they prove that the bounds of the fixtures hold for exact data, for every function of the
//! plan. The textbook tests give the error rows from the fixture and compute the value rows by
//! the textbook form of a planned function: the hard-case rows reject them.

#[cfg(test)]
mod common;

use std::collections::HashMap;

use common::{Table, opt};
use ricemath_outdoor_sound::absorption::{attenuation_coefficient, saturation_pressure_ratio};
use ricemath_outdoor_sound::{Complex, Error, Float};

#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_a_value_off_by_a_small_factor() {
    common::replay::<f64, _>("attenuation_coefficient", |_, a| {
        attenuation_coefficient(a[0], a[1], a[2], a[3]).map(|v| v * (1.0 + 1e-12))
    });
}

#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_an_f32_value_off_by_a_small_factor() {
    common::replay::<f32, _>("saturation_pressure_ratio", |_, a| {
        saturation_pressure_ratio(a[0]).map(|v| v * (1.0 + 1e-5))
    });
}

#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_a_missing_input_check() {
    common::replay::<f64, _>("attenuation_coefficient", |_, a| {
        if a[2] > 100.0 {
            return Ok(1.0);
        }
        attenuation_coefficient(a[0], a[1], a[2], a[3])
    });
}

#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_a_wrong_error_name() {
    common::replay::<f64, _>("attenuation_coefficient", |_, a| {
        attenuation_coefficient(a[0], a[1], a[2], a[3]).map_err(|_| Error::InvalidInput {
            name: "x",
            reason: "test",
        })
    });
}

/// The textbook form `8.686 f^2 [...]` overflows in f32 at the fixture frequency 1e20 Hz.
#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_the_textbook_attenuation_in_f32() {
    common::replay::<f32, _>("attenuation_coefficient", |_, a| {
        attenuation_coefficient(a[0], a[1], a[2], a[3])?;
        let (f, t, rh, p) = (a[0], a[1], a[2], a[3]);
        let pr = 101_325.0_f32;
        let tau = t / 293.15;
        let h = rh * saturation_pressure_ratio(t)? * pr / p;
        let fro = p / pr * (24.0 + 4.04e4 * h * (0.02 + h) / (0.391 + h));
        let e = (-4.17 * (tau.powf(-1.0 / 3.0) - 1.0)).exp();
        let frn = p / pr / tau.sqrt() * (9.0 + 280.0 * h * e);
        let xo = 0.012_75 * (-2239.1 / t).exp() / (fro + f * f / fro);
        let xn = 0.1068 * (-3352.0 / t).exp() / (frn + f * f / frn);
        let classical = 1.84e-11 * (pr / p) * tau.sqrt();
        Ok(8.686 * f * f * (classical + tau.powf(-2.5) * (xo + xn)))
    });
}

type Key = (String, String, Vec<u64>);

/// The fixture result of each row, by (function, variant, bits of the arguments).
struct Oracle {
    map: HashMap<Key, Result<f64, String>>,
}

impl Oracle {
    fn new<T: Float>() -> Self {
        let t = Table::read::<T>();
        let (f, v, a, e, o) = (
            t.col("function"),
            t.col("variant"),
            t.col("args"),
            t.col("error"),
            t.col("o"),
        );
        let mut map = HashMap::new();
        for r in &t.rows {
            let key: Vec<u64> = common::args::<T>(&r[a])
                .iter()
                .map(|x| x.to_f64().to_bits())
                .collect();
            let want = match opt(&r[o]) {
                Some(x) => Ok(x),
                None => Err(r[e].clone()),
            };
            map.insert((r[f].clone(), r[v].clone(), key), want);
        }
        Self { map }
    }

    fn get<T: Float>(&self, function: &str, variant: &str, args: &[T]) -> Result<T, Error> {
        let key = (
            function.to_string(),
            variant.to_string(),
            args.iter().map(|x| x.to_f64().to_bits()).collect(),
        );
        match self.map.get(&key) {
            Some(Ok(x)) => Ok(T::from_f64(*x)),
            Some(Err(e)) => match e.strip_prefix("InvalidInput:") {
                Some(name) => Err(Error::InvalidInput {
                    name: Box::leak(name.to_string().into_boxed_str()),
                    reason: "fixture",
                }),
                None => Err(Error::NoValue { reason: "fixture" }),
            },
            None => panic!("no fixture row {key:?}"),
        }
    }
}

fn helpers_accept_the_oracle<T: Float>() -> (usize, usize) {
    let oracle = Oracle::new::<T>();
    let t = Table::read::<T>();
    let fcol = t.col("function");
    let mut names: Vec<String> = t.rows.iter().map(|r| r[fcol].clone()).collect();
    names.sort();
    names.dedup();
    let mut rows = 0;
    for function in &names {
        let r = common::replay::<T, _>(function, |v, a| oracle.get(function, v, a));
        rows += r.rows;
        // The f64 file holds the oracle as f64 values; the rounding to f32 is half a unit.
        assert!(r.worst <= 0.5, "{function}: {}", r.worst);
    }
    (names.len(), rows)
}

#[test]
fn helpers_accept_the_f64_oracle() {
    let (functions, rows) = helpers_accept_the_oracle::<f64>();
    assert_eq!(functions, 25);
    assert_eq!(rows, Table::read::<f64>().rows.len());
}

#[test]
fn helpers_accept_the_f32_oracle() {
    let (functions, rows) = helpers_accept_the_oracle::<f32>();
    assert_eq!(functions, 25);
    assert_eq!(rows, Table::read::<f32>().rows.len());
}

/// Replays `function` with the error rows of the fixture and the value rows of `textbook`.
fn replay_textbook<T: Float>(function: &str, textbook: impl Fn(&[T]) -> T) {
    let oracle = Oracle::new::<T>();
    common::replay::<T, _>(function, |v, a| {
        oracle.get(function, v, a)?;
        Ok(textbook(a))
    });
}

/// The textbook path difference `r2 - r1` cancels at long range.
#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_the_textbook_path_length_difference() {
    replay_textbook::<f64>("path_length_difference", |a| {
        let (hs, hr, d) = (a[0], a[1], a[2]);
        (d * d + (hs + hr) * (hs + hr)).sqrt() - (d * d + (hs - hr) * (hs - hr)).sqrt()
    });
}

/// The textbook angle `atan(end / d) - atan(start / d)` cancels for a far short segment.
#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_the_textbook_finite_line() {
    replay_textbook::<f64>("finite_line_source_level", |a| {
        let (lw, d, s, e) = (a[0], a[1], a[2], a[3]);
        let dth = (e / d).atan() - (s / d).atan();
        lw + 10.0 * (dth / (4.0 * core::f64::consts::PI * d)).log10()
    });
}

/// The textbook barrier path difference `a + b - d` cancels near the line of sight.
#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_the_textbook_barrier_path() {
    replay_textbook::<f64>("barrier_path_difference", |a| {
        let (sx, sy, ex, ey, rx, ry) = (a[0], a[1], a[2], a[3], a[4], a[5]);
        let delta = (ex - sx).hypot(ey - sy) + (rx - ex).hypot(ry - ey) - (rx - sx).hypot(ry - sy);
        let cr = (ex - sx) * (ry - ey) - (ey - sy) * (rx - ex);
        if cr < 0.0 { delta } else { -delta }
    });
}

/// The textbook circle `zc + sqrt(R^2 - (x - xc)^2)` cancels for a small gradient.
#[test]
#[should_panic(expected = "failed rows")]
fn replay_rejects_the_textbook_ray_height() {
    replay_textbook::<f64>("ray_height", |a| {
        let (c0, g, th, x) = (a[0], a[1], a[2], a[3]);
        if g.abs() < f64::MIN_POSITIVE {
            return x * th.tan();
        }
        let r = c0 / (g.abs() * th.cos());
        let s = g.signum();
        -c0 / g + s * (r * r - (x - s * r * th.sin()).powi(2)).sqrt()
    });
}

/// The variant texts of the fixture name a part (`re`, `im`) for the complex results, and
/// `-` elsewhere.
#[test]
fn variants_parse() {
    let t = Table::read::<f64>();
    let (f, v, e) = (t.col("function"), t.col("variant"), t.col("error"));
    let z = Complex::new(1.0_f64, 2.0);
    for r in &t.rows {
        match r[f].as_str() {
            "delany_bazley_impedance" | "plane_wave_reflection_coefficient" if r[e] == "-" => {
                assert!(common::part(&r[v], z) >= 1.0);
            }
            _ => assert_eq!(r[v], "-"),
        }
    }
}
