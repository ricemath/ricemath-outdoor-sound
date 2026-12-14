//! Batch functions equal the scalar functions bit for bit, and wrong lengths write nothing.
#[cfg(test)]
mod common;

use core::cell::RefCell;

use ricemath_outdoor_sound::barrier::fresnel_number;
use ricemath_outdoor_sound::batch::{
    BatchError, batch_kernel, fresnel_number_batch, path_length_difference_batch,
    specular_cos_angle_batch,
};
use ricemath_outdoor_sound::ground::{path_length_difference, specular_cos_angle};
use ricemath_outdoor_sound::{Error, Float};

fn same<T: Float>(a: Result<T, Error>, b: Result<T, Error>) -> bool {
    match (a, b) {
        (Ok(x), Ok(y)) => x.to_f64().to_bits() == y.to_f64().to_bits(),
        (Err(x), Err(y)) => x == y,
        _ => false,
    }
}

fn scalar3<T: Float>(name: &str, a: T, b: T, c: T) -> Result<T, Error> {
    if name == "specular_cos_angle" {
        specular_cos_angle(a, b, c)
    } else {
        path_length_difference(a, b, c)
    }
}

/// The argument rows of a fixture function, read through the replay helper.
fn rows<T: Float>(name: &str) -> Vec<Vec<T>> {
    let seen = RefCell::new(Vec::new());
    common::replay::<T, _>(name, |_, a| {
        seen.borrow_mut().push(a.to_vec());
        if name == "fresnel_number" {
            fresnel_number(a[0], a[1])
        } else {
            scalar3(name, a[0], a[1], a[2])
        }
    });
    seen.into_inner()
}

fn column<T: Float>(r: &[Vec<T>], i: usize, len: usize) -> Vec<T> {
    (0..len).map(|k| r[k % r.len()][i]).collect()
}

fn check3<T: Float>(name: &str, len: usize) {
    let r = rows::<T>(name);
    let (a, b, c) = (column(&r, 0, len), column(&r, 1, len), column(&r, 2, len));
    let mut out = vec![Ok(T::from_f64(0.0)); len];
    if name == "specular_cos_angle" {
        specular_cos_angle_batch(&a, &b, &c, &mut out).unwrap();
    } else {
        path_length_difference_batch(&a, &b, &c, &mut out).unwrap();
    }
    for k in 0..len {
        assert!(
            same(out[k], scalar3(name, a[k], b[k], c[k])),
            "{name} lane {k}"
        );
    }
}

fn check2<T: Float>(len: usize) {
    let r = rows::<T>("fresnel_number");
    let (a, b) = (column(&r, 0, len), column(&r, 1, len));
    let mut out = vec![Ok(T::from_f64(0.0)); len];
    fresnel_number_batch(&a, &b, &mut out).unwrap();
    for k in 0..len {
        assert!(same(out[k], fresnel_number(a[k], b[k])), "lane {k}");
    }
}

fn all<T: Float>() {
    for len in [0, 1, 63, 64, 65, 200] {
        check3::<T>("path_length_difference", len);
        check3::<T>("specular_cos_angle", len);
        check2::<T>(len);
    }
}

#[test]
fn lanes_equal_scalar_f64() {
    all::<f64>();
}

#[test]
fn lanes_equal_scalar_f32() {
    all::<f32>();
}

#[test]
fn bad_lanes_stay_in_their_lane() {
    let a = [f64::NAN, 1.0, f64::INFINITY, -1.0, 2.0];
    let b = [1.0; 5];
    let c = [10.0; 5];
    let mut out = [Ok(0.0); 5];
    path_length_difference_batch(&a, &b, &c, &mut out).unwrap();
    for k in 0..5 {
        assert!(same(out[k], path_length_difference(a[k], b[k], c[k])));
    }
    assert!(out[0].is_err() && out[1].is_ok() && out[2].is_err() && out[3].is_err());
}

#[test]
fn wrong_length_writes_nothing() {
    let one = [1.0_f64; 3];
    let two = [1.0_f64; 2];
    let mark = Ok(7.0_f64);
    let want = Err(BatchError::LengthMismatch {
        expected: 3,
        found: 2,
    });
    let mut out = [mark; 3];
    assert_eq!(
        path_length_difference_batch(&one, &two, &one, &mut out),
        want
    );
    assert_eq!(specular_cos_angle_batch(&one, &one, &two, &mut out), want);
    assert_eq!(fresnel_number_batch(&two, &one, &mut out), want);
    let short = fresnel_number_batch(&one, &one, &mut out[..2]);
    assert_eq!(
        short,
        Err(BatchError::LengthMismatch {
            expected: 2,
            found: 3
        })
    );
    assert!(out.iter().all(|o| *o == mark));
}

#[test]
fn kernel_is_scalar() {
    assert_eq!(batch_kernel(), "scalar");
}
