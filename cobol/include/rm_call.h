/* Prototypes for CALL of ricemath_outdoorsound.h.
   Pointers are void so the COBOL compiler's byte pointers type-check.
   Float stays float and double stays double, which the empty COBOL
   prototypes do not say. Widths match the C header.
   Each name is also a macro of itself: the COBOL compiler then skips its own empty prototype,
   which a C compiler of version 14 or later rejects next to a float prototype. */
#ifndef RM_CALL_H
#define RM_CALL_H
int rm_outdoorsound_saturation_pressure_ratio(double, void *, void *);
#define rm_outdoorsound_saturation_pressure_ratio rm_outdoorsound_saturation_pressure_ratio
int rm_outdoorsound_saturation_pressure_ratio_f32(float, void *, void *);
#define rm_outdoorsound_saturation_pressure_ratio_f32 rm_outdoorsound_saturation_pressure_ratio_f32
int rm_outdoorsound_molar_concentration_water_vapour(double, double, double, void *, void *);
#define rm_outdoorsound_molar_concentration_water_vapour rm_outdoorsound_molar_concentration_water_vapour
int rm_outdoorsound_molar_concentration_water_vapour_f32(float, float, float, void *, void *);
#define rm_outdoorsound_molar_concentration_water_vapour_f32 rm_outdoorsound_molar_concentration_water_vapour_f32
int rm_outdoorsound_relaxation_frequency_oxygen(double, double, void *, void *);
#define rm_outdoorsound_relaxation_frequency_oxygen rm_outdoorsound_relaxation_frequency_oxygen
int rm_outdoorsound_relaxation_frequency_oxygen_f32(float, float, void *, void *);
#define rm_outdoorsound_relaxation_frequency_oxygen_f32 rm_outdoorsound_relaxation_frequency_oxygen_f32
int rm_outdoorsound_relaxation_frequency_nitrogen(double, double, double, void *, void *);
#define rm_outdoorsound_relaxation_frequency_nitrogen rm_outdoorsound_relaxation_frequency_nitrogen
int rm_outdoorsound_relaxation_frequency_nitrogen_f32(float, float, float, void *, void *);
#define rm_outdoorsound_relaxation_frequency_nitrogen_f32 rm_outdoorsound_relaxation_frequency_nitrogen_f32
int rm_outdoorsound_attenuation_coefficient(double, double, double, double, void *, void *);
#define rm_outdoorsound_attenuation_coefficient rm_outdoorsound_attenuation_coefficient
int rm_outdoorsound_attenuation_coefficient_f32(float, float, float, float, void *, void *);
#define rm_outdoorsound_attenuation_coefficient_f32 rm_outdoorsound_attenuation_coefficient_f32
int rm_outdoorsound_barrier_path_difference(void *, void *, void *, void *, void *);
#define rm_outdoorsound_barrier_path_difference rm_outdoorsound_barrier_path_difference
int rm_outdoorsound_barrier_path_difference_f32(void *, void *, void *, void *, void *);
#define rm_outdoorsound_barrier_path_difference_f32 rm_outdoorsound_barrier_path_difference_f32
int rm_outdoorsound_fresnel_number(double, double, void *, void *);
#define rm_outdoorsound_fresnel_number rm_outdoorsound_fresnel_number
int rm_outdoorsound_fresnel_number_f32(float, float, void *, void *);
#define rm_outdoorsound_fresnel_number_f32 rm_outdoorsound_fresnel_number_f32
int rm_outdoorsound_barrier_attenuation(double, double, double, double, double, void *, void *);
#define rm_outdoorsound_barrier_attenuation rm_outdoorsound_barrier_attenuation
int rm_outdoorsound_barrier_attenuation_f32(float, float, float, float, float, void *, void *);
#define rm_outdoorsound_barrier_attenuation_f32 rm_outdoorsound_barrier_attenuation_f32
int rm_outdoorsound_kurze_anderson_attenuation(double, void *, void *);
#define rm_outdoorsound_kurze_anderson_attenuation rm_outdoorsound_kurze_anderson_attenuation
int rm_outdoorsound_kurze_anderson_attenuation_f32(float, void *, void *);
#define rm_outdoorsound_kurze_anderson_attenuation_f32 rm_outdoorsound_kurze_anderson_attenuation_f32
int rm_outdoorsound_receiver_level(double, double, void *, unsigned long long, void *, void *);
#define rm_outdoorsound_receiver_level rm_outdoorsound_receiver_level
int rm_outdoorsound_receiver_level_f32(float, float, void *, unsigned long long, void *, void *);
#define rm_outdoorsound_receiver_level_f32 rm_outdoorsound_receiver_level_f32
int rm_outdoorsound_meteorological_correction(double, double, double, double, void *, void *);
#define rm_outdoorsound_meteorological_correction rm_outdoorsound_meteorological_correction
int rm_outdoorsound_meteorological_correction_f32(float, float, float, float, void *, void *);
#define rm_outdoorsound_meteorological_correction_f32 rm_outdoorsound_meteorological_correction_f32
int rm_outdoorsound_a_weighted_level(void *, unsigned long long, void *, unsigned long long, void *, void *);
#define rm_outdoorsound_a_weighted_level rm_outdoorsound_a_weighted_level
int rm_outdoorsound_a_weighted_level_f32(void *, unsigned long long, void *, unsigned long long, void *, void *);
#define rm_outdoorsound_a_weighted_level_f32 rm_outdoorsound_a_weighted_level_f32
int rm_outdoorsound_ground_attenuation_alternative(double, double, void *, void *);
#define rm_outdoorsound_ground_attenuation_alternative rm_outdoorsound_ground_attenuation_alternative
int rm_outdoorsound_ground_attenuation_alternative_f32(float, float, void *, void *);
#define rm_outdoorsound_ground_attenuation_alternative_f32 rm_outdoorsound_ground_attenuation_alternative_f32
int rm_outdoorsound_path_length_difference(double, double, double, void *, void *);
#define rm_outdoorsound_path_length_difference rm_outdoorsound_path_length_difference
int rm_outdoorsound_path_length_difference_f32(float, float, float, void *, void *);
#define rm_outdoorsound_path_length_difference_f32 rm_outdoorsound_path_length_difference_f32
int rm_outdoorsound_specular_cos_angle(double, double, double, void *, void *);
#define rm_outdoorsound_specular_cos_angle rm_outdoorsound_specular_cos_angle
int rm_outdoorsound_specular_cos_angle_f32(float, float, float, void *, void *);
#define rm_outdoorsound_specular_cos_angle_f32 rm_outdoorsound_specular_cos_angle_f32
int rm_outdoorsound_two_ray_excess_attenuation(double, double, double, double, void *, void *, void *);
#define rm_outdoorsound_two_ray_excess_attenuation rm_outdoorsound_two_ray_excess_attenuation
int rm_outdoorsound_two_ray_excess_attenuation_f32(float, float, float, float, void *, void *, void *);
#define rm_outdoorsound_two_ray_excess_attenuation_f32 rm_outdoorsound_two_ray_excess_attenuation_f32
int rm_outdoorsound_delany_bazley_impedance(double, double, void *, void *);
#define rm_outdoorsound_delany_bazley_impedance rm_outdoorsound_delany_bazley_impedance
int rm_outdoorsound_delany_bazley_impedance_f32(float, float, void *, void *);
#define rm_outdoorsound_delany_bazley_impedance_f32 rm_outdoorsound_delany_bazley_impedance_f32
int rm_outdoorsound_plane_wave_reflection_coefficient(void *, double, void *, void *);
#define rm_outdoorsound_plane_wave_reflection_coefficient rm_outdoorsound_plane_wave_reflection_coefficient
int rm_outdoorsound_plane_wave_reflection_coefficient_f32(void *, float, void *, void *);
#define rm_outdoorsound_plane_wave_reflection_coefficient_f32 rm_outdoorsound_plane_wave_reflection_coefficient_f32
int rm_outdoorsound_ray_radius_of_curvature(double, double, double, void *, void *);
#define rm_outdoorsound_ray_radius_of_curvature rm_outdoorsound_ray_radius_of_curvature
int rm_outdoorsound_ray_radius_of_curvature_f32(float, float, float, void *, void *);
#define rm_outdoorsound_ray_radius_of_curvature_f32 rm_outdoorsound_ray_radius_of_curvature_f32
int rm_outdoorsound_ray_height(double, double, double, double, void *, void *);
#define rm_outdoorsound_ray_height rm_outdoorsound_ray_height
int rm_outdoorsound_ray_height_f32(float, float, float, float, void *, void *);
#define rm_outdoorsound_ray_height_f32 rm_outdoorsound_ray_height_f32
int rm_outdoorsound_shadow_zone_distance(double, double, double, double, void *, void *);
#define rm_outdoorsound_shadow_zone_distance rm_outdoorsound_shadow_zone_distance
int rm_outdoorsound_shadow_zone_distance_f32(float, float, float, float, void *, void *);
#define rm_outdoorsound_shadow_zone_distance_f32 rm_outdoorsound_shadow_zone_distance_f32
int rm_outdoorsound_point_source_level(double, double, double, void *, void *);
#define rm_outdoorsound_point_source_level rm_outdoorsound_point_source_level
int rm_outdoorsound_point_source_level_f32(float, float, float, void *, void *);
#define rm_outdoorsound_point_source_level_f32 rm_outdoorsound_point_source_level_f32
int rm_outdoorsound_divergence_between(double, double, void *, void *);
#define rm_outdoorsound_divergence_between rm_outdoorsound_divergence_between
int rm_outdoorsound_divergence_between_f32(float, float, void *, void *);
#define rm_outdoorsound_divergence_between_f32 rm_outdoorsound_divergence_between_f32
int rm_outdoorsound_line_source_level(double, double, void *, void *);
#define rm_outdoorsound_line_source_level rm_outdoorsound_line_source_level
int rm_outdoorsound_line_source_level_f32(float, float, void *, void *);
#define rm_outdoorsound_line_source_level_f32 rm_outdoorsound_line_source_level_f32
int rm_outdoorsound_finite_line_source_level(double, double, double, double, void *, void *);
#define rm_outdoorsound_finite_line_source_level rm_outdoorsound_finite_line_source_level
int rm_outdoorsound_finite_line_source_level_f32(float, float, float, float, void *, void *);
#define rm_outdoorsound_finite_line_source_level_f32 rm_outdoorsound_finite_line_source_level_f32
int rm_outdoorsound_error_kind(unsigned long long);
#define rm_outdoorsound_error_kind rm_outdoorsound_error_kind
void *rm_outdoorsound_error_kind_name(unsigned long long);
void *rm_outdoorsound_version(void);
void *getenv(void *);
#endif
