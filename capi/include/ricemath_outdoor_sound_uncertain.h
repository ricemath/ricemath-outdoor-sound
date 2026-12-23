/* Optional uncertainty API for ricemath outdoor sound. Written by hand; the plain header is unchanged. */
#ifndef RICEMATH_OUTDOOR_SOUND_UNCERTAIN_H
#define RICEMATH_OUTDOOR_SOUND_UNCERTAIN_H
#include "ricemath_outdoorsound.h"
#ifdef __cplusplus
extern "C" {
#endif
/* New status kinds. Existing numbers 0 to 5 are unchanged. A position (1-based input index)
 * is added as 256 * position for BAD_STD_DEV. */
#define RM_OUTDOORSOUND_BAD_STD_DEV 6
#define RM_OUTDOORSOUND_BAD_CORRELATION 7
#define RM_OUTDOORSOUND_UNAVAILABLE 8
/* Note encoding: low byte is the kind; bits 8 to 15 hold the 1-based input that
 * triggered a near_limit note (0 when no single input). Use rm_outdoor_sound_note_text. */
#define RM_OUTDOOR_SOUND_NOTE_NONE 0
#define RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT 1
#define RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE 2
/* Frozen layouts, guarded so that another header may declare the same types. */
#ifndef RM_OUTDOORSOUND_MEASURED_TYPES
#define RM_OUTDOORSOUND_MEASURED_TYPES
/* Measured input: 16 bytes (f64) or 8 bytes (f32). */
typedef struct { double value; double std_dev; } rm_outdoorsound_measured;
typedef struct { float value; float std_dev; } rm_outdoorsound_measured_f32;
/* Output: 24 bytes (f64) or 16 bytes (f32). value, std_dev, note, reserved (zero). */
typedef struct { double value; double std_dev; uint32_t note; uint32_t reserved; } rm_outdoorsound_uncertain;
typedef struct { float value; float std_dev; uint32_t note; uint32_t reserved; } rm_outdoorsound_uncertain_f32;
#endif
/* Every _propagate call: values and std_devs hold one number per input, in the order of the
 * plain function. correlation is NULL (independent) or an n x n row-major matrix. out holds one
 * output (two for a complex result: real, then imaginary). out_grad may be NULL. Outputs are
 * written only when the return value is 0. */
/* Propagates uncertainty through `saturation_pressure_ratio`: 1 inputs, 1 output. Inputs in order: temperature. Gradient: 1 x 1, row-major (output, input). */
int32_t rm_outdoorsound_saturation_pressure_ratio_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `saturation_pressure_ratio`: 1 inputs, 1 output. Inputs in order: temperature. Gradient: 1 x 1, row-major (output, input). */
int32_t rm_outdoorsound_saturation_pressure_ratio_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `molar_concentration_water_vapour`: 3 inputs, 1 output. Inputs in order: relative_humidity, temperature, pressure. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_molar_concentration_water_vapour_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `molar_concentration_water_vapour`: 3 inputs, 1 output. Inputs in order: relative_humidity, temperature, pressure. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_molar_concentration_water_vapour_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `relaxation_frequency_oxygen`: 2 inputs, 1 output. Inputs in order: molar_concentration, pressure. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_relaxation_frequency_oxygen_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `relaxation_frequency_oxygen`: 2 inputs, 1 output. Inputs in order: molar_concentration, pressure. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `relaxation_frequency_nitrogen`: 3 inputs, 1 output. Inputs in order: molar_concentration, temperature, pressure. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_relaxation_frequency_nitrogen_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `relaxation_frequency_nitrogen`: 3 inputs, 1 output. Inputs in order: molar_concentration, temperature, pressure. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `attenuation_coefficient`: 4 inputs, 1 output. Inputs in order: frequency, temperature, relative_humidity, pressure. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_attenuation_coefficient_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `attenuation_coefficient`: 4 inputs, 1 output. Inputs in order: frequency, temperature, relative_humidity, pressure. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_attenuation_coefficient_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `fresnel_number`: 2 inputs, 1 output. Inputs in order: path_difference, wavelength. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_fresnel_number_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `fresnel_number`: 2 inputs, 1 output. Inputs in order: path_difference, wavelength. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_fresnel_number_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `barrier_attenuation`: 5 inputs, 1 output. Inputs in order: path_difference, wavelength, c2, c3, meteorological_factor. Gradient: 1 x 5, row-major (output, input). */
int32_t rm_outdoorsound_barrier_attenuation_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `barrier_attenuation`: 5 inputs, 1 output. Inputs in order: path_difference, wavelength, c2, c3, meteorological_factor. Gradient: 1 x 5, row-major (output, input). */
int32_t rm_outdoorsound_barrier_attenuation_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `barrier_path_difference`: 6 inputs, 1 output. Inputs in order: source_x, source_y, edge_x, edge_y, receiver_x, receiver_y. Gradient: 1 x 6, row-major (output, input). */
int32_t rm_outdoorsound_barrier_path_difference_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `barrier_path_difference`: 6 inputs, 1 output. Inputs in order: source_x, source_y, edge_x, edge_y, receiver_x, receiver_y. Gradient: 1 x 6, row-major (output, input). */
int32_t rm_outdoorsound_barrier_path_difference_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `kurze_anderson_attenuation`: 1 inputs, 1 output. Inputs in order: fresnel_number. Gradient: 1 x 1, row-major (output, input). */
int32_t rm_outdoorsound_kurze_anderson_attenuation_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `kurze_anderson_attenuation`: 1 inputs, 1 output. Inputs in order: fresnel_number. Gradient: 1 x 1, row-major (output, input). */
int32_t rm_outdoorsound_kurze_anderson_attenuation_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `meteorological_correction`: 4 inputs, 1 output. Inputs in order: c0, source_height, receiver_height, distance. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_meteorological_correction_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `meteorological_correction`: 4 inputs, 1 output. Inputs in order: c0, source_height, receiver_height, distance. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_meteorological_correction_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ground_attenuation_alternative`: 2 inputs, 1 output. Inputs in order: mean_height, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_ground_attenuation_alternative_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ground_attenuation_alternative`: 2 inputs, 1 output. Inputs in order: mean_height, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_ground_attenuation_alternative_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `path_length_difference`: 3 inputs, 1 output. Inputs in order: source_height, receiver_height, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_path_length_difference_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `path_length_difference`: 3 inputs, 1 output. Inputs in order: source_height, receiver_height, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_path_length_difference_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `specular_cos_angle`: 3 inputs, 1 output. Inputs in order: source_height, receiver_height, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_specular_cos_angle_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `specular_cos_angle`: 3 inputs, 1 output. Inputs in order: source_height, receiver_height, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_specular_cos_angle_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `two_ray_excess_attenuation`: 6 inputs, 1 output. Inputs in order: source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im. Gradient: 1 x 6, row-major (output, input). */
int32_t rm_outdoorsound_two_ray_excess_attenuation_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `two_ray_excess_attenuation`: 6 inputs, 1 output. Inputs in order: source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im. Gradient: 1 x 6, row-major (output, input). */
int32_t rm_outdoorsound_two_ray_excess_attenuation_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `delany_bazley_impedance`: 2 inputs, 2 outputs. Inputs in order: frequency, flow_resistivity. Gradient: 2 x 2, row-major (output, input). */
int32_t rm_outdoorsound_delany_bazley_impedance_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `delany_bazley_impedance`: 2 inputs, 2 outputs. Inputs in order: frequency, flow_resistivity. Gradient: 2 x 2, row-major (output, input). */
int32_t rm_outdoorsound_delany_bazley_impedance_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `plane_wave_reflection_coefficient`: 3 inputs, 2 outputs. Inputs in order: impedance_re, impedance_im, cos_angle. Gradient: 2 x 3, row-major (output, input). */
int32_t rm_outdoorsound_plane_wave_reflection_coefficient_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `plane_wave_reflection_coefficient`: 3 inputs, 2 outputs. Inputs in order: impedance_re, impedance_im, cos_angle. Gradient: 2 x 3, row-major (output, input). */
int32_t rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ray_radius_of_curvature`: 3 inputs, 1 output. Inputs in order: sound_speed, gradient, launch_angle. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_ray_radius_of_curvature_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ray_radius_of_curvature`: 3 inputs, 1 output. Inputs in order: sound_speed, gradient, launch_angle. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_ray_radius_of_curvature_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ray_height`: 4 inputs, 1 output. Inputs in order: sound_speed, gradient, launch_angle, distance. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_ray_height_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `ray_height`: 4 inputs, 1 output. Inputs in order: sound_speed, gradient, launch_angle, distance. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_ray_height_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `shadow_zone_distance`: 4 inputs, 1 output. Inputs in order: source_height, receiver_height, sound_speed, gradient. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_shadow_zone_distance_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `shadow_zone_distance`: 4 inputs, 1 output. Inputs in order: source_height, receiver_height, sound_speed, gradient. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_shadow_zone_distance_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `point_source_level`: 3 inputs, 1 output. Inputs in order: sound_power_level, directivity_factor, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_point_source_level_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `point_source_level`: 3 inputs, 1 output. Inputs in order: sound_power_level, directivity_factor, distance. Gradient: 1 x 3, row-major (output, input). */
int32_t rm_outdoorsound_point_source_level_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `divergence_between`: 2 inputs, 1 output. Inputs in order: reference_distance, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_divergence_between_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `divergence_between`: 2 inputs, 1 output. Inputs in order: reference_distance, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_divergence_between_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `line_source_level`: 2 inputs, 1 output. Inputs in order: sound_power_level, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_line_source_level_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `line_source_level`: 2 inputs, 1 output. Inputs in order: sound_power_level, distance. Gradient: 1 x 2, row-major (output, input). */
int32_t rm_outdoorsound_line_source_level_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `finite_line_source_level`: 4 inputs, 1 output. Inputs in order: sound_power_level, distance, start, end. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_finite_line_source_level_propagate(const double * values, const double * std_devs, const double * correlation, rm_outdoorsound_uncertain * out, double * out_grad, rm_outdoorsound_error_detail * detail);
/* Propagates uncertainty through `finite_line_source_level`: 4 inputs, 1 output. Inputs in order: sound_power_level, distance, start, end. Gradient: 1 x 4, row-major (output, input). */
int32_t rm_outdoorsound_finite_line_source_level_propagate_f32(const float * values, const float * std_devs, const float * correlation, rm_outdoorsound_uncertain_f32 * out, float * out_grad, rm_outdoorsound_error_detail * detail);
/* Measured calls: each real input is replaced by a measured pair (value, std_dev), in the plain order;
 * a complex input is a pointer to a measured pair for the real part and one for the imaginary part.
 * Output is one uncertain result (two, real then imaginary, for a complex result). Status and detail
 * are those of the plain call. Outputs are written only when the return value is 0. ALWAYS inspect the
 * note of each result: a note other than zero means near_limit (kind 1, plus 256 times the 1-based input)
 * or unavailable (kind 2); read it with rm_outdoor_sound_note_text. */
#ifndef RM_OUTDOORSOUND_MEASURED_COMPLEX_TYPES
#define RM_OUTDOORSOUND_MEASURED_COMPLEX_TYPES
typedef struct { rm_outdoorsound_measured re; rm_outdoorsound_measured im; } rm_outdoorsound_measured_complex;
typedef struct { rm_outdoorsound_measured_f32 re; rm_outdoorsound_measured_f32 im; } rm_outdoorsound_measured_complex_f32;
typedef struct { rm_outdoorsound_uncertain re; rm_outdoorsound_uncertain im; } rm_outdoorsound_uncertain_complex;
typedef struct { rm_outdoorsound_uncertain_f32 re; rm_outdoorsound_uncertain_f32 im; } rm_outdoorsound_uncertain_complex_f32;
#endif
/* Measured call of `saturation_pressure_ratio`. */
int32_t rm_outdoor_sound_saturation_pressure_ratio_u(rm_outdoorsound_measured temperature, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `saturation_pressure_ratio` (f32). */
int32_t rm_outdoor_sound_saturation_pressure_ratio_f32_u(rm_outdoorsound_measured_f32 temperature, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `molar_concentration_water_vapour`. */
int32_t rm_outdoor_sound_molar_concentration_water_vapour_u(rm_outdoorsound_measured relative_humidity, rm_outdoorsound_measured temperature, rm_outdoorsound_measured pressure, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `molar_concentration_water_vapour` (f32). */
int32_t rm_outdoor_sound_molar_concentration_water_vapour_f32_u(rm_outdoorsound_measured_f32 relative_humidity, rm_outdoorsound_measured_f32 temperature, rm_outdoorsound_measured_f32 pressure, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `relaxation_frequency_oxygen`. */
int32_t rm_outdoor_sound_relaxation_frequency_oxygen_u(rm_outdoorsound_measured molar_concentration, rm_outdoorsound_measured pressure, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `relaxation_frequency_oxygen` (f32). */
int32_t rm_outdoor_sound_relaxation_frequency_oxygen_f32_u(rm_outdoorsound_measured_f32 molar_concentration, rm_outdoorsound_measured_f32 pressure, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `relaxation_frequency_nitrogen`. */
int32_t rm_outdoor_sound_relaxation_frequency_nitrogen_u(rm_outdoorsound_measured molar_concentration, rm_outdoorsound_measured temperature, rm_outdoorsound_measured pressure, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `relaxation_frequency_nitrogen` (f32). */
int32_t rm_outdoor_sound_relaxation_frequency_nitrogen_f32_u(rm_outdoorsound_measured_f32 molar_concentration, rm_outdoorsound_measured_f32 temperature, rm_outdoorsound_measured_f32 pressure, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `attenuation_coefficient`. */
int32_t rm_outdoor_sound_attenuation_coefficient_u(rm_outdoorsound_measured frequency, rm_outdoorsound_measured temperature, rm_outdoorsound_measured relative_humidity, rm_outdoorsound_measured pressure, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `attenuation_coefficient` (f32). */
int32_t rm_outdoor_sound_attenuation_coefficient_f32_u(rm_outdoorsound_measured_f32 frequency, rm_outdoorsound_measured_f32 temperature, rm_outdoorsound_measured_f32 relative_humidity, rm_outdoorsound_measured_f32 pressure, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `fresnel_number`. */
int32_t rm_outdoor_sound_fresnel_number_u(rm_outdoorsound_measured path_difference, rm_outdoorsound_measured wavelength, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `fresnel_number` (f32). */
int32_t rm_outdoor_sound_fresnel_number_f32_u(rm_outdoorsound_measured_f32 path_difference, rm_outdoorsound_measured_f32 wavelength, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `barrier_attenuation`. */
int32_t rm_outdoor_sound_barrier_attenuation_u(rm_outdoorsound_measured path_difference, rm_outdoorsound_measured wavelength, rm_outdoorsound_measured c2, rm_outdoorsound_measured c3, rm_outdoorsound_measured meteorological_factor, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `barrier_attenuation` (f32). */
int32_t rm_outdoor_sound_barrier_attenuation_f32_u(rm_outdoorsound_measured_f32 path_difference, rm_outdoorsound_measured_f32 wavelength, rm_outdoorsound_measured_f32 c2, rm_outdoorsound_measured_f32 c3, rm_outdoorsound_measured_f32 meteorological_factor, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `barrier_path_difference`. */
int32_t rm_outdoor_sound_barrier_path_difference_u(rm_outdoorsound_measured source_x, rm_outdoorsound_measured source_y, rm_outdoorsound_measured edge_x, rm_outdoorsound_measured edge_y, rm_outdoorsound_measured receiver_x, rm_outdoorsound_measured receiver_y, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `barrier_path_difference` (f32). */
int32_t rm_outdoor_sound_barrier_path_difference_f32_u(rm_outdoorsound_measured_f32 source_x, rm_outdoorsound_measured_f32 source_y, rm_outdoorsound_measured_f32 edge_x, rm_outdoorsound_measured_f32 edge_y, rm_outdoorsound_measured_f32 receiver_x, rm_outdoorsound_measured_f32 receiver_y, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `kurze_anderson_attenuation`. */
int32_t rm_outdoor_sound_kurze_anderson_attenuation_u(rm_outdoorsound_measured fresnel_number, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `kurze_anderson_attenuation` (f32). */
int32_t rm_outdoor_sound_kurze_anderson_attenuation_f32_u(rm_outdoorsound_measured_f32 fresnel_number, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `meteorological_correction`. */
int32_t rm_outdoor_sound_meteorological_correction_u(rm_outdoorsound_measured c0, rm_outdoorsound_measured source_height, rm_outdoorsound_measured receiver_height, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `meteorological_correction` (f32). */
int32_t rm_outdoor_sound_meteorological_correction_f32_u(rm_outdoorsound_measured_f32 c0, rm_outdoorsound_measured_f32 source_height, rm_outdoorsound_measured_f32 receiver_height, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ground_attenuation_alternative`. */
int32_t rm_outdoor_sound_ground_attenuation_alternative_u(rm_outdoorsound_measured mean_height, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ground_attenuation_alternative` (f32). */
int32_t rm_outdoor_sound_ground_attenuation_alternative_f32_u(rm_outdoorsound_measured_f32 mean_height, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `path_length_difference`. */
int32_t rm_outdoor_sound_path_length_difference_u(rm_outdoorsound_measured source_height, rm_outdoorsound_measured receiver_height, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `path_length_difference` (f32). */
int32_t rm_outdoor_sound_path_length_difference_f32_u(rm_outdoorsound_measured_f32 source_height, rm_outdoorsound_measured_f32 receiver_height, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `specular_cos_angle`. */
int32_t rm_outdoor_sound_specular_cos_angle_u(rm_outdoorsound_measured source_height, rm_outdoorsound_measured receiver_height, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `specular_cos_angle` (f32). */
int32_t rm_outdoor_sound_specular_cos_angle_f32_u(rm_outdoorsound_measured_f32 source_height, rm_outdoorsound_measured_f32 receiver_height, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `two_ray_excess_attenuation`. */
int32_t rm_outdoor_sound_two_ray_excess_attenuation_u(rm_outdoorsound_measured source_height, rm_outdoorsound_measured receiver_height, rm_outdoorsound_measured distance, rm_outdoorsound_measured wavenumber, const rm_outdoorsound_measured_complex * reflection, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `two_ray_excess_attenuation` (f32). */
int32_t rm_outdoor_sound_two_ray_excess_attenuation_f32_u(rm_outdoorsound_measured_f32 source_height, rm_outdoorsound_measured_f32 receiver_height, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_measured_f32 wavenumber, const rm_outdoorsound_measured_complex_f32 * reflection, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `delany_bazley_impedance`. */
int32_t rm_outdoor_sound_delany_bazley_impedance_u(rm_outdoorsound_measured frequency, rm_outdoorsound_measured flow_resistivity, rm_outdoorsound_uncertain_complex * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `delany_bazley_impedance` (f32). */
int32_t rm_outdoor_sound_delany_bazley_impedance_f32_u(rm_outdoorsound_measured_f32 frequency, rm_outdoorsound_measured_f32 flow_resistivity, rm_outdoorsound_uncertain_complex_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `plane_wave_reflection_coefficient`. */
int32_t rm_outdoor_sound_plane_wave_reflection_coefficient_u(const rm_outdoorsound_measured_complex * impedance, rm_outdoorsound_measured cos_angle, rm_outdoorsound_uncertain_complex * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `plane_wave_reflection_coefficient` (f32). */
int32_t rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u(const rm_outdoorsound_measured_complex_f32 * impedance, rm_outdoorsound_measured_f32 cos_angle, rm_outdoorsound_uncertain_complex_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ray_radius_of_curvature`. */
int32_t rm_outdoor_sound_ray_radius_of_curvature_u(rm_outdoorsound_measured sound_speed, rm_outdoorsound_measured gradient, rm_outdoorsound_measured launch_angle, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ray_radius_of_curvature` (f32). */
int32_t rm_outdoor_sound_ray_radius_of_curvature_f32_u(rm_outdoorsound_measured_f32 sound_speed, rm_outdoorsound_measured_f32 gradient, rm_outdoorsound_measured_f32 launch_angle, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ray_height`. */
int32_t rm_outdoor_sound_ray_height_u(rm_outdoorsound_measured sound_speed, rm_outdoorsound_measured gradient, rm_outdoorsound_measured launch_angle, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `ray_height` (f32). */
int32_t rm_outdoor_sound_ray_height_f32_u(rm_outdoorsound_measured_f32 sound_speed, rm_outdoorsound_measured_f32 gradient, rm_outdoorsound_measured_f32 launch_angle, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `shadow_zone_distance`. */
int32_t rm_outdoor_sound_shadow_zone_distance_u(rm_outdoorsound_measured source_height, rm_outdoorsound_measured receiver_height, rm_outdoorsound_measured sound_speed, rm_outdoorsound_measured gradient, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `shadow_zone_distance` (f32). */
int32_t rm_outdoor_sound_shadow_zone_distance_f32_u(rm_outdoorsound_measured_f32 source_height, rm_outdoorsound_measured_f32 receiver_height, rm_outdoorsound_measured_f32 sound_speed, rm_outdoorsound_measured_f32 gradient, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `point_source_level`. */
int32_t rm_outdoor_sound_point_source_level_u(rm_outdoorsound_measured sound_power_level, rm_outdoorsound_measured directivity_factor, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `point_source_level` (f32). */
int32_t rm_outdoor_sound_point_source_level_f32_u(rm_outdoorsound_measured_f32 sound_power_level, rm_outdoorsound_measured_f32 directivity_factor, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `divergence_between`. */
int32_t rm_outdoor_sound_divergence_between_u(rm_outdoorsound_measured reference_distance, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `divergence_between` (f32). */
int32_t rm_outdoor_sound_divergence_between_f32_u(rm_outdoorsound_measured_f32 reference_distance, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `line_source_level`. */
int32_t rm_outdoor_sound_line_source_level_u(rm_outdoorsound_measured sound_power_level, rm_outdoorsound_measured distance, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `line_source_level` (f32). */
int32_t rm_outdoor_sound_line_source_level_f32_u(rm_outdoorsound_measured_f32 sound_power_level, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `finite_line_source_level`. */
int32_t rm_outdoor_sound_finite_line_source_level_u(rm_outdoorsound_measured sound_power_level, rm_outdoorsound_measured distance, rm_outdoorsound_measured start, rm_outdoorsound_measured end, rm_outdoorsound_uncertain * out, rm_outdoorsound_error_detail * detail);
/* Measured call of `finite_line_source_level` (f32). */
int32_t rm_outdoor_sound_finite_line_source_level_f32_u(rm_outdoorsound_measured_f32 sound_power_level, rm_outdoorsound_measured_f32 distance, rm_outdoorsound_measured_f32 start, rm_outdoorsound_measured_f32 end, rm_outdoorsound_uncertain_f32 * out, rm_outdoorsound_error_detail * detail);
/* Static text of an encoded note. */
const char * rm_outdoor_sound_note_text(uint32_t note);
#ifdef __cplusplus
}
#endif
#endif
