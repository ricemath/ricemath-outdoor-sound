/* C99 smoke test of the static library: layouts, values, codes and details. */
#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#include "ricemath_outdoorsound.h"

typedef rm_outdoorsound_error_detail detail_t;

static int checks_run = 0;
static int checks_failed = 0;

static void record(int ok, const char *text, int line)
{
    checks_run++;
    if (!ok) {
        checks_failed++;
        (void)printf("FAIL line %d: %s\n", line, text);
    }
}

#define CHECK(cond) record((cond) ? 1 : 0, #cond, __LINE__)
#define F(name, suf) FX(name, suf)
#define FX(name, suf) rm_outdoorsound_##name##suf

static void layouts(void)
{
    CHECK(sizeof(detail_t) == 208U);
    CHECK(offsetof(detail_t, code) == 0U);
    CHECK(offsetof(detail_t, set) == 4U);
    CHECK(offsetof(detail_t, expected) == 8U);
    CHECK(offsetof(detail_t, found) == 16U);
    CHECK(offsetof(detail_t, index) == 24U);
    CHECK(offsetof(detail_t, expected_value) == 32U);
    CHECK(offsetof(detail_t, found_value) == 40U);
    CHECK(offsetof(detail_t, field) == 48U);
    CHECK(offsetof(detail_t, reason) == 80U);
    CHECK(sizeof(rm_outdoorsound_complex) == 16U);
    CHECK(offsetof(rm_outdoorsound_complex, re) == 0U);
    CHECK(offsetof(rm_outdoorsound_complex, im) == 8U);
    CHECK(sizeof(rm_outdoorsound_complex_f32) == 8U);
    CHECK(offsetof(rm_outdoorsound_complex_f32, re) == 0U);
    CHECK(offsetof(rm_outdoorsound_complex_f32, im) == 4U);
}

static void codes(void)
{
    CHECK(RM_OUTDOORSOUND_OK == 0);
    CHECK(RM_OUTDOORSOUND_INVALID_INPUT == 1);
    CHECK(RM_OUTDOORSOUND_NO_VALUE == 2);
    CHECK(RM_OUTDOORSOUND_NULL_POINTER == 3);
    CHECK(RM_OUTDOORSOUND_PANIC == 4);
    CHECK(RM_OUTDOORSOUND_UNKNOWN_ERROR == 5);
    CHECK(rm_outdoorsound_error_kind(0) == 0);
    CHECK(rm_outdoorsound_error_kind(257) == 1);
    CHECK(rm_outdoorsound_error_kind(515) == 3);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(0), "ok") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(257), "invalid_input") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(2), "no_value") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(515), "null_pointer") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(4), "panic") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(5), "unknown_error") == 0);
    CHECK(strcmp(rm_outdoorsound_error_kind_name(255), "unknown") == 0);
    CHECK(strlen(rm_outdoorsound_version()) > 0U);
}

/* One macro writes the checks of both float types. */
#define TYPE_CHECKS(name, T, CT, SUF)                                                              \
    static void name(void)                                                                         \
    {                                                                                              \
        T out = (T)-9;                                                                             \
        T sentinel = (T)-9;                                                                        \
        detail_t d;                                                                                \
        const T p3[3] = {(T)0, (T)0, (T)20};                                                       \
        const T p3b[3] = {(T)0, (T)5, (T)0};                                                       \
        const T p3c[3] = {(T)10, (T)0, (T)0};                                                      \
        const T pt[2] = {(T)1, (T)0};                                                              \
        const T pr[2] = {(T)-1, (T)0};                                                             \
        const T att[2] = {(T)3, (T)40};                                                            \
        const T bands[2] = {(T)80, (T)0};                                                          \
        const T corr[2] = {(T)0, (T)0};                                                            \
        CT z;                                                                                      \
        (void)memset(&d, 0x55, sizeof d);                                                          \
        /* absorption */                                                                           \
        CHECK(F(saturation_pressure_ratio, SUF)((T)100, &out, &d) == 0);                           \
        CHECK(out > (T)0 && d.code == 0 && d.set == 0U && d.field[0] == 0 && d.reason[0] == 0);    \
        out = sentinel;                                                                            \
        CHECK(F(saturation_pressure_ratio, SUF)((T)0, &out, &d) == 257);                           \
        CHECK(d.code == 257 && strcmp(d.field, "temperature") == 0 && d.set == 0U);               \
        CHECK(strcmp(d.reason, "must be greater than 0") == 0 && out == sentinel);                 \
        CHECK(F(saturation_pressure_ratio, SUF)((T)0, &out, NULL) == 257);                         \
        CHECK(F(saturation_pressure_ratio, SUF)((T)100, NULL, &d) == 515);                         \
        CHECK(d.code == 515 && strcmp(d.field, "out") == 0);                                       \
        CHECK(strcmp(d.reason, "the pointer is null") == 0);                                       \
        CHECK(F(saturation_pressure_ratio, SUF)((T)100, NULL, NULL) == 515);                       \
        CHECK(F(molar_concentration_water_vapour, SUF)((T)0, (T)253.15, (T)50000, &out, &d) == 0); \
        CHECK(out == (T)0);                                                                        \
        CHECK(F(molar_concentration_water_vapour, SUF)((T)0, (T)253.15, (T)50000, NULL, &d) ==     \
              1027);                                                                               \
        CHECK(F(relaxation_frequency_oxygen, SUF)((T)0, (T)50000, &out, &d) == 0);                 \
        CHECK(F(relaxation_frequency_nitrogen, SUF)((T)0, (T)233.15, (T)101325, &out, &d) == 0);   \
        CHECK(F(attenuation_coefficient, SUF)((T)0.001, (T)293.15, (T)50, (T)101325, &out, &d) ==  \
              0);                                                                                  \
        /* barrier */                                                                              \
        CHECK(F(barrier_path_difference, SUF)(p3, p3b, p3c, &out, &d) == 0);                       \
        CHECK(F(barrier_path_difference, SUF)(p3, p3b, p3c, NULL, &d) == 1283);                    \
        CHECK(F(fresnel_number, SUF)((T)0, (T)1, &out, &d) == 0 && out == (T)0);                   \
        CHECK(F(fresnel_number, SUF)((T)0.5, (T)0, &out, &d) == 513);                              \
        CHECK(strcmp(d.field, "wavelength") == 0 && d.set == 0U);                                  \
        CHECK(F(barrier_attenuation, SUF)((T)0.01, (T)0.343, (T)20, (T)1, (T)1, &out, &d) == 0);   \
        CHECK(F(kurze_anderson_attenuation, SUF)((T)0, &out, &d) == 0 && out == (T)5);             \
        CHECK(F(kurze_anderson_attenuation, SUF)((T)-0.1, &out, &d) == 257);                       \
        CHECK(strcmp(d.field, "fresnel_number") == 0);                                             \
        /* budget */                                                                               \
        CHECK(F(receiver_level, SUF)((T)94.5, (T)3, att + 1, 1U, &out, &d) == 0);                  \
        CHECK(out == (T)57.5);                                                                     \
        CHECK(F(receiver_level, SUF)((T)94.5, (T)3, att + 1, 1U, NULL, &d) == 1539);               \
        CHECK(F(receiver_level, SUF)((T)94.5, (T)3, NULL, 0U, &out, &d) == 771);                   \
        CHECK(strcmp(d.field, "attenuations") == 0);                                               \
        CHECK(F(meteorological_correction, SUF)((T)0, (T)1, (T)4, (T)10, &out, &d) == 0);         \
        CHECK(out == (T)0);                                                                        \
        CHECK(F(meteorological_correction, SUF)((T)2, (T)1, (T)4, (T)0, &out, &d) == 1025);        \
        CHECK(F(a_weighted_level, SUF)(bands, 1U, corr, 1U, &out, &d) == 0 && out == (T)80);       \
        /* ground */                                                                               \
        CHECK(F(ground_attenuation_alternative, SUF)((T)0, (T)10, &out, &d) == 0);                 \
        CHECK(F(ground_attenuation_alternative, SUF)((T)1.5, (T)0, &out, &d) == 513);              \
        CHECK(strcmp(d.field, "distance") == 0);                                                   \
        CHECK(F(path_length_difference, SUF)((T)0, (T)4, (T)100, &out, &d) == 0 && out == (T)0);   \
        CHECK(F(specular_cos_angle, SUF)((T)1.5, (T)1.5, (T)10, &out, &d) == 0);                   \
        CHECK(F(two_ray_excess_attenuation, SUF)((T)1.5, (T)1.5, (T)10, (T)0.18, pr, &out, &d) ==  \
              0);                                                                                  \
        /* reflection */                                                                           \
        CHECK(F(delany_bazley_impedance, SUF)((T)10, (T)10000, &z, &d) == 0);                      \
        CHECK(z.re > (T)10 && z.re < (T)11 && z.im < (T)-11 && z.im > (T)-12);                     \
        CHECK(F(delany_bazley_impedance, SUF)((T)0, (T)200000, &z, &d) == 257);                    \
        CHECK(strcmp(d.field, "frequency") == 0 && d.code == 257);                                 \
        CHECK(F(delany_bazley_impedance, SUF)((T)10, (T)10000, NULL, &d) == 771);                  \
        CHECK(F(plane_wave_reflection_coefficient, SUF)(pt, (T)0, &z, &d) == 0);                   \
        CHECK(z.re == (T)-1 && z.im == (T)0);                                                      \
        /* refraction */                                                                           \
        CHECK(F(ray_radius_of_curvature, SUF)((T)343, (T)-2, (T)0, &out, &d) == 0);                \
        CHECK(out == (T)171.5);                                                                    \
        CHECK(F(ray_radius_of_curvature, SUF)((T)0, (T)-0.1, (T)0.1, &out, &d) == 257);            \
        CHECK(strcmp(d.field, "sound_speed") == 0);                                                \
        CHECK(F(ray_height, SUF)((T)343, (T)0, (T)0, (T)10, &out, &d) == 0 && out == (T)0);        \
        CHECK(F(shadow_zone_distance, SUF)((T)1.5, (T)1.5, (T)343, (T)-0.1, &out, &d) == 0);       \
        /* spreading */                                                                            \
        CHECK(F(point_source_level, SUF)((T)94, (T)1, (T)10, &out, &d) == 0);                      \
        CHECK(F(point_source_level, SUF)((T)94, (T)0, (T)10, &out, &d) == 513);                    \
        CHECK(F(divergence_between, SUF)((T)1, (T)10, &out, &d) == 0 && out == (T)20);             \
        CHECK(F(divergence_between, SUF)((T)1, (T)0, &out, &d) == 513);                            \
        CHECK(strcmp(d.field, "distance") == 0);                                                   \
        CHECK(F(line_source_level, SUF)((T)80, (T)10, &out, &d) == 0);                             \
        CHECK(F(finite_line_source_level, SUF)((T)0, (T)10, (T)-100, (T)100, &out, &d) == 0);      \
        CHECK(F(finite_line_source_level, SUF)((T)80, (T)0, (T)-5, (T)5, &out, &d) == 513);        \
    }

TYPE_CHECKS(checks_f64, double, rm_outdoorsound_complex, )
TYPE_CHECKS(checks_f32, float, rm_outdoorsound_complex_f32, _f32)

int main(void)
{
    layouts();
    codes();
    checks_f64();
    checks_f32();
    (void)printf("checks: %d, failed: %d\n", checks_run, checks_failed);
    return checks_failed == 0 ? 0 : 1;
}
