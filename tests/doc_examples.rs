//! Runs each example of README.md and compares its output with the block after it.

use ricemath_outdoor_sound::*;

const README: &str = include_str!("../README.md");

/// One README example: its code as printed, and a runnable copy.
struct Example {
    key: &'static str,
    code: &'static str,
    run: fn() -> String,
}

fn run_qs1() -> String {
    format!(
        "{:.5} dB/m",
        attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap_or(f64::NAN)
    )
}

fn run_qs2() -> String {
    match attenuation_coefficient(1000.0_f64, 293.15, 150.0, 101_325.0) {
        Ok(alpha) => format!("{alpha} dB/m"),
        Err(error) => format!("{error:?}"),
    }
}

fn run_saturation_pressure_ratio() -> String {
    format!("{:?}", saturation_pressure_ratio(293.15_f64))
}

fn run_molar_concentration_water_vapour() -> String {
    format!(
        "{:?}",
        molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0)
    )
}

fn run_relaxation_frequency_oxygen() -> String {
    format!("{:?}", relaxation_frequency_oxygen(1.0_f64, 101_325.0))
}

fn run_relaxation_frequency_nitrogen() -> String {
    format!(
        "{:?}",
        relaxation_frequency_nitrogen(1.0_f64, 293.15, 101_325.0)
    )
}

fn run_attenuation_coefficient() -> String {
    format!(
        "{:?}",
        attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0)
    )
}

fn run_point_source_level() -> String {
    format!("{:?}", point_source_level(100.0_f64, 1.0, 50.0))
}

fn run_divergence_between() -> String {
    format!("{:?}", divergence_between(10.0_f64, 100.0))
}

fn run_line_source_level() -> String {
    format!("{:?}", line_source_level(90.0_f64, 25.0))
}

fn run_finite_line_source_level() -> String {
    format!(
        "{:?}",
        finite_line_source_level(90.0_f64, 25.0, -50.0, 50.0)
    )
}

fn run_delany_bazley_impedance() -> String {
    format!("{:?}", delany_bazley_impedance(1000.0_f64, 20_000.0))
}

fn run_plane_wave_reflection_coefficient() -> String {
    format!(
        "{:?}",
        plane_wave_reflection_coefficient(Complex::new(5.0_f64, -4.0), 0.5)
    )
}

fn run_path_length_difference() -> String {
    format!("{:?}", path_length_difference(2.0_f64, 1.5, 100.0))
}

fn run_specular_cos_angle() -> String {
    format!("{:?}", specular_cos_angle(2.0_f64, 1.5, 100.0))
}

fn run_two_ray_excess_attenuation() -> String {
    format!(
        "{:?}",
        two_ray_excess_attenuation(2.0_f64, 1.5, 100.0, 18.4, Complex::new(0.8, -0.1))
    )
}

fn run_barrier_path_difference() -> String {
    format!(
        "{:?}",
        barrier_path_difference([0.0_f64, 1.0], [10.0, 4.0], [30.0, 1.5])
    )
}

fn run_fresnel_number() -> String {
    format!("{:?}", fresnel_number(0.5_f64, 0.34))
}

fn run_barrier_attenuation() -> String {
    format!("{:?}", barrier_attenuation(0.5_f64, 0.34, 20.0, 3.0, 1.0))
}

fn run_kurze_anderson_attenuation() -> String {
    format!("{:?}", kurze_anderson_attenuation(2.0_f64))
}

fn run_ray_radius_of_curvature() -> String {
    format!("{:?}", ray_radius_of_curvature(340.0_f64, -0.1, 0.0))
}

fn run_ray_height() -> String {
    format!("{:?}", ray_height(340.0_f64, -0.1, 0.05, 100.0))
}

fn run_shadow_zone_distance() -> String {
    format!("{:?}", shadow_zone_distance(2.0_f64, 1.5, 340.0, -0.1))
}

fn run_receiver_level() -> String {
    format!("{:?}", receiver_level(100.0_f64, 3.0, &[30.0, 2.0, 4.0]))
}

fn run_meteorological_correction() -> String {
    format!("{:?}", meteorological_correction(2.0_f64, 2.0, 1.5, 200.0))
}

fn run_a_weighted_level() -> String {
    format!("{:?}", a_weighted_level(&[70.0_f64, 65.0], &[-16.1, -8.6]))
}

fn run_ground_attenuation_alternative() -> String {
    format!("{:?}", ground_attenuation_alternative(1.5_f64, 200.0))
}

fn run_new() -> String {
    format!("{:?}", Complex::new(0.5_f64, -0.2))
}

fn run_from_f64() -> String {
    format!("{:?}", <f32 as Float>::from_f64(0.1))
}

fn run_to_f64() -> String {
    format!("{:?}", Float::to_f64(0.1_f32))
}

fn run_abs() -> String {
    format!("{:?}", Float::abs(-2.5_f64))
}

fn run_min() -> String {
    format!("{:?}", Float::min(2.0_f64, 3.0))
}

fn run_max() -> String {
    format!("{:?}", Float::max(2.0_f64, 3.0))
}

fn run_sqrt() -> String {
    format!("{:?}", Float::sqrt(2.0_f64))
}

fn run_exp() -> String {
    format!("{:?}", Float::exp(1.0_f64))
}

fn run_exp_m1() -> String {
    format!("{:?}", Float::exp_m1(1.0e-10_f64))
}

fn run_ln() -> String {
    format!("{:?}", Float::ln(10.0_f64))
}

fn run_ln_1p() -> String {
    format!("{:?}", Float::ln_1p(1.0e-10_f64))
}

fn run_log10() -> String {
    format!("{:?}", Float::log10(1000.0_f64))
}

fn run_exp10() -> String {
    format!("{:?}", Float::exp10(2.0_f64))
}

fn run_powf() -> String {
    format!("{:?}", Float::powf(2.0_f64, 0.5))
}

fn run_sin() -> String {
    format!("{:?}", Float::sin(0.5_f64))
}

fn run_cos() -> String {
    format!("{:?}", Float::cos(0.5_f64))
}

fn run_tanh() -> String {
    format!("{:?}", Float::tanh(0.5_f64))
}

fn run_atan2() -> String {
    format!("{:?}", Float::atan2(1.0_f64, 1.0))
}

fn run_hypot() -> String {
    format!("{:?}", Float::hypot(3.0_f64, 4.0))
}

fn run_is_nan() -> String {
    format!("{:?}", Float::is_nan(f64::NAN))
}

fn run_is_finite() -> String {
    format!("{:?}", Float::is_finite(1.0_f64))
}

fn examples() -> Vec<Example> {
    vec![
        Example {
            key: "qs1",
            code: r####"use ricemath_outdoor_sound::attenuation_coefficient;

fn main() {
    // 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
    let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();
    println!("{alpha:.5} dB/m");
}"####,
            run: run_qs1,
        },
        Example {
            key: "qs2",
            code: r####"use ricemath_outdoor_sound::attenuation_coefficient;

fn main() {
    // A relative humidity of 150 percent is not valid.
    match attenuation_coefficient(1000.0_f64, 293.15, 150.0, 101_325.0) {
        Ok(alpha) => println!("{alpha} dB/m"),
        Err(error) => println!("{error:?}"),
    }
}"####,
            run: run_qs2,
        },
        Example {
            key: "saturation_pressure_ratio",
            code: r####"use ricemath_outdoor_sound::saturation_pressure_ratio;

println!("{:?}", saturation_pressure_ratio(293.15_f64));"####,
            run: run_saturation_pressure_ratio,
        },
        Example {
            key: "molar_concentration_water_vapour",
            code: r####"use ricemath_outdoor_sound::molar_concentration_water_vapour;

println!("{:?}", molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0));"####,
            run: run_molar_concentration_water_vapour,
        },
        Example {
            key: "relaxation_frequency_oxygen",
            code: r####"use ricemath_outdoor_sound::relaxation_frequency_oxygen;

println!("{:?}", relaxation_frequency_oxygen(1.0_f64, 101_325.0));"####,
            run: run_relaxation_frequency_oxygen,
        },
        Example {
            key: "relaxation_frequency_nitrogen",
            code: r####"use ricemath_outdoor_sound::relaxation_frequency_nitrogen;

println!("{:?}", relaxation_frequency_nitrogen(1.0_f64, 293.15, 101_325.0));"####,
            run: run_relaxation_frequency_nitrogen,
        },
        Example {
            key: "attenuation_coefficient",
            code: r####"use ricemath_outdoor_sound::attenuation_coefficient;

println!("{:?}", attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0));"####,
            run: run_attenuation_coefficient,
        },
        Example {
            key: "point_source_level",
            code: r####"use ricemath_outdoor_sound::point_source_level;

println!("{:?}", point_source_level(100.0_f64, 1.0, 50.0));"####,
            run: run_point_source_level,
        },
        Example {
            key: "divergence_between",
            code: r####"use ricemath_outdoor_sound::divergence_between;

println!("{:?}", divergence_between(10.0_f64, 100.0));"####,
            run: run_divergence_between,
        },
        Example {
            key: "line_source_level",
            code: r####"use ricemath_outdoor_sound::line_source_level;

println!("{:?}", line_source_level(90.0_f64, 25.0));"####,
            run: run_line_source_level,
        },
        Example {
            key: "finite_line_source_level",
            code: r####"use ricemath_outdoor_sound::finite_line_source_level;

println!("{:?}", finite_line_source_level(90.0_f64, 25.0, -50.0, 50.0));"####,
            run: run_finite_line_source_level,
        },
        Example {
            key: "delany_bazley_impedance",
            code: r####"use ricemath_outdoor_sound::delany_bazley_impedance;

println!("{:?}", delany_bazley_impedance(1000.0_f64, 20_000.0));"####,
            run: run_delany_bazley_impedance,
        },
        Example {
            key: "plane_wave_reflection_coefficient",
            code: r####"use ricemath_outdoor_sound::{Complex, plane_wave_reflection_coefficient};

println!("{:?}", plane_wave_reflection_coefficient(Complex::new(5.0_f64, -4.0), 0.5));"####,
            run: run_plane_wave_reflection_coefficient,
        },
        Example {
            key: "path_length_difference",
            code: r####"use ricemath_outdoor_sound::path_length_difference;

println!("{:?}", path_length_difference(2.0_f64, 1.5, 100.0));"####,
            run: run_path_length_difference,
        },
        Example {
            key: "specular_cos_angle",
            code: r####"use ricemath_outdoor_sound::specular_cos_angle;

println!("{:?}", specular_cos_angle(2.0_f64, 1.5, 100.0));"####,
            run: run_specular_cos_angle,
        },
        Example {
            key: "two_ray_excess_attenuation",
            code: r####"use ricemath_outdoor_sound::{Complex, two_ray_excess_attenuation};

println!("{:?}", two_ray_excess_attenuation(2.0_f64, 1.5, 100.0, 18.4, Complex::new(0.8, -0.1)));"####,
            run: run_two_ray_excess_attenuation,
        },
        Example {
            key: "barrier_path_difference",
            code: r####"use ricemath_outdoor_sound::barrier_path_difference;

println!("{:?}", barrier_path_difference([0.0_f64, 1.0], [10.0, 4.0], [30.0, 1.5]));"####,
            run: run_barrier_path_difference,
        },
        Example {
            key: "fresnel_number",
            code: r####"use ricemath_outdoor_sound::fresnel_number;

println!("{:?}", fresnel_number(0.5_f64, 0.34));"####,
            run: run_fresnel_number,
        },
        Example {
            key: "barrier_attenuation",
            code: r####"use ricemath_outdoor_sound::barrier_attenuation;

println!("{:?}", barrier_attenuation(0.5_f64, 0.34, 20.0, 3.0, 1.0));"####,
            run: run_barrier_attenuation,
        },
        Example {
            key: "kurze_anderson_attenuation",
            code: r####"use ricemath_outdoor_sound::kurze_anderson_attenuation;

println!("{:?}", kurze_anderson_attenuation(2.0_f64));"####,
            run: run_kurze_anderson_attenuation,
        },
        Example {
            key: "ray_radius_of_curvature",
            code: r####"use ricemath_outdoor_sound::ray_radius_of_curvature;

println!("{:?}", ray_radius_of_curvature(340.0_f64, -0.1, 0.0));"####,
            run: run_ray_radius_of_curvature,
        },
        Example {
            key: "ray_height",
            code: r####"use ricemath_outdoor_sound::ray_height;

println!("{:?}", ray_height(340.0_f64, -0.1, 0.05, 100.0));"####,
            run: run_ray_height,
        },
        Example {
            key: "shadow_zone_distance",
            code: r####"use ricemath_outdoor_sound::shadow_zone_distance;

println!("{:?}", shadow_zone_distance(2.0_f64, 1.5, 340.0, -0.1));"####,
            run: run_shadow_zone_distance,
        },
        Example {
            key: "receiver_level",
            code: r####"use ricemath_outdoor_sound::receiver_level;

println!("{:?}", receiver_level(100.0_f64, 3.0, &[30.0, 2.0, 4.0]));"####,
            run: run_receiver_level,
        },
        Example {
            key: "meteorological_correction",
            code: r####"use ricemath_outdoor_sound::meteorological_correction;

println!("{:?}", meteorological_correction(2.0_f64, 2.0, 1.5, 200.0));"####,
            run: run_meteorological_correction,
        },
        Example {
            key: "a_weighted_level",
            code: r####"use ricemath_outdoor_sound::a_weighted_level;

println!("{:?}", a_weighted_level(&[70.0_f64, 65.0], &[-16.1, -8.6]));"####,
            run: run_a_weighted_level,
        },
        Example {
            key: "ground_attenuation_alternative",
            code: r####"use ricemath_outdoor_sound::ground_attenuation_alternative;

println!("{:?}", ground_attenuation_alternative(1.5_f64, 200.0));"####,
            run: run_ground_attenuation_alternative,
        },
        Example {
            key: "new",
            code: r####"use ricemath_outdoor_sound::Complex;

println!("{:?}", Complex::new(0.5_f64, -0.2));"####,
            run: run_new,
        },
        Example {
            key: "from_f64",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", <f32 as Float>::from_f64(0.1));"####,
            run: run_from_f64,
        },
        Example {
            key: "to_f64",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::to_f64(0.1_f32));"####,
            run: run_to_f64,
        },
        Example {
            key: "abs",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::abs(-2.5_f64));"####,
            run: run_abs,
        },
        Example {
            key: "min",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::min(2.0_f64, 3.0));"####,
            run: run_min,
        },
        Example {
            key: "max",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::max(2.0_f64, 3.0));"####,
            run: run_max,
        },
        Example {
            key: "sqrt",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::sqrt(2.0_f64));"####,
            run: run_sqrt,
        },
        Example {
            key: "exp",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp(1.0_f64));"####,
            run: run_exp,
        },
        Example {
            key: "exp_m1",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp_m1(1.0e-10_f64));"####,
            run: run_exp_m1,
        },
        Example {
            key: "ln",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::ln(10.0_f64));"####,
            run: run_ln,
        },
        Example {
            key: "ln_1p",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::ln_1p(1.0e-10_f64));"####,
            run: run_ln_1p,
        },
        Example {
            key: "log10",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::log10(1000.0_f64));"####,
            run: run_log10,
        },
        Example {
            key: "exp10",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp10(2.0_f64));"####,
            run: run_exp10,
        },
        Example {
            key: "powf",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::powf(2.0_f64, 0.5));"####,
            run: run_powf,
        },
        Example {
            key: "sin",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::sin(0.5_f64));"####,
            run: run_sin,
        },
        Example {
            key: "cos",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::cos(0.5_f64));"####,
            run: run_cos,
        },
        Example {
            key: "tanh",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::tanh(0.5_f64));"####,
            run: run_tanh,
        },
        Example {
            key: "atan2",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::atan2(1.0_f64, 1.0));"####,
            run: run_atan2,
        },
        Example {
            key: "hypot",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::hypot(3.0_f64, 4.0));"####,
            run: run_hypot,
        },
        Example {
            key: "is_nan",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::is_nan(f64::NAN));"####,
            run: run_is_nan,
        },
        Example {
            key: "is_finite",
            code: r####"use ricemath_outdoor_sound::Float;

println!("{:?}", Float::is_finite(1.0_f64));"####,
            run: run_is_finite,
        },
    ]
}

/// Every rust block of the README with the text block that directly follows it.
fn readme_blocks() -> Vec<(String, String)> {
    let mut fences: Vec<(String, String)> = Vec::new();
    let mut lines = README.lines();
    while let Some(line) = lines.next() {
        if let Some(lang) = line.trim_end().strip_prefix("```") {
            let body: Vec<&str> = lines
                .by_ref()
                .take_while(|l| l.trim_end() != "```")
                .collect();
            fences.push((lang.to_string(), body.join("\n")));
        }
    }
    let mut found = Vec::new();
    for pair in fences.windows(2) {
        if pair[0].0 == "rust" && pair[1].0 == "text" {
            found.push((pair[0].1.clone(), pair[1].1.clone()));
        }
    }
    found
}

#[test]
fn each_readme_example_gives_the_printed_result() {
    let blocks = readme_blocks();
    for example in examples() {
        let hit = blocks.iter().find(|(code, _)| code == example.code);
        let (_, printed) =
            hit.unwrap_or_else(|| panic!("README lacks the example {}", example.key));
        assert_eq!(
            &(example.run)(),
            printed,
            "wrong printed result for {}",
            example.key
        );
    }
}

#[test]
fn every_readme_example_with_output_has_a_tested_copy() {
    let known = examples();
    let blocks = readme_blocks();
    assert_eq!(
        blocks.len(),
        known.len(),
        "README examples and tested copies differ"
    );
    for (code, _) in &blocks {
        assert!(
            known.iter().any(|e| e.code == code),
            "untested README example:\n{code}"
        );
    }
}

#[test]
#[ignore = "prints the output of each example"]
fn print_examples() {
    for example in examples() {
        println!("@@{}\t{}", example.key, (example.run)());
    }
}
