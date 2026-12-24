/* .Call entry of the R package: one function calls any function of the C library. */
#include <R.h>
#include <Rinternals.h>
#include <R_ext/Rdynload.h>
#include <string.h>
#include "ricemath_outdoorsound.h"
#include "ricemath_outdoor_sound_uncertain.h"

#define NFUNC 25

/* Count of numbers each function takes. -1: as in the fixture file (count, bands, corrections).
 * -2: at least two numbers; the rest is a list. */
static const int ARGC[NFUNC] = {1, 3, 2, 3, 4, 6, 2, 5, 1, -2, 4, -1, 2, 3, 3, 6, 2, 3, 3, 4, 4, 3, 2, 2, 4};

#define DEFINE_RUN(NAME, T, S, CT) \
  static int32_t NAME(int fn, const T *a, size_t n, size_t m, T *o, rm_outdoorsound_error_detail *d) { \
    (void)n; (void)m; \
    switch (fn) { \
    case 0: return rm_outdoorsound_saturation_pressure_ratio##S(a[0], o, d); \
    case 1: return rm_outdoorsound_molar_concentration_water_vapour##S(a[0], a[1], a[2], o, d); \
    case 2: return rm_outdoorsound_relaxation_frequency_oxygen##S(a[0], a[1], o, d); \
    case 3: return rm_outdoorsound_relaxation_frequency_nitrogen##S(a[0], a[1], a[2], o, d); \
    case 4: return rm_outdoorsound_attenuation_coefficient##S(a[0], a[1], a[2], a[3], o, d); \
    case 5: return rm_outdoorsound_barrier_path_difference##S(a, a + 2, a + 4, o, d); \
    case 6: return rm_outdoorsound_fresnel_number##S(a[0], a[1], o, d); \
    case 7: return rm_outdoorsound_barrier_attenuation##S(a[0], a[1], a[2], a[3], a[4], o, d); \
    case 8: return rm_outdoorsound_kurze_anderson_attenuation##S(a[0], o, d); \
    case 9: return rm_outdoorsound_receiver_level##S(a[0], a[1], a + 2, n - 2, o, d); \
    case 10: return rm_outdoorsound_meteorological_correction##S(a[0], a[1], a[2], a[3], o, d); \
    case 11: return rm_outdoorsound_a_weighted_level##S(a + 1, m, a + 1 + m, m, o, d); \
    case 12: return rm_outdoorsound_ground_attenuation_alternative##S(a[0], a[1], o, d); \
    case 13: return rm_outdoorsound_path_length_difference##S(a[0], a[1], a[2], o, d); \
    case 14: return rm_outdoorsound_specular_cos_angle##S(a[0], a[1], a[2], o, d); \
    case 15: return rm_outdoorsound_two_ray_excess_attenuation##S(a[0], a[1], a[2], a[3], a + 4, o, d); \
    case 16: return rm_outdoorsound_delany_bazley_impedance##S(a[0], a[1], (CT *)(void *)o, d); \
    case 17: return rm_outdoorsound_plane_wave_reflection_coefficient##S(a, a[2], (CT *)(void *)o, d); \
    case 18: return rm_outdoorsound_ray_radius_of_curvature##S(a[0], a[1], a[2], o, d); \
    case 19: return rm_outdoorsound_ray_height##S(a[0], a[1], a[2], a[3], o, d); \
    case 20: return rm_outdoorsound_shadow_zone_distance##S(a[0], a[1], a[2], a[3], o, d); \
    case 21: return rm_outdoorsound_point_source_level##S(a[0], a[1], a[2], o, d); \
    case 22: return rm_outdoorsound_divergence_between##S(a[0], a[1], o, d); \
    case 23: return rm_outdoorsound_line_source_level##S(a[0], a[1], o, d); \
    case 24: return rm_outdoorsound_finite_line_source_level##S(a[0], a[1], a[2], a[3], o, d); \
    default: return RM_OUTDOORSOUND_UNKNOWN_ERROR; \
    } \
  }

DEFINE_RUN(run64, double, , rm_outdoorsound_complex)
DEFINE_RUN(run32, float, _f32, rm_outdoorsound_complex_f32)

/* fn: function number; args: numbers; single: TRUE for the float variant.
 * Returns list(status, values, field). status is the full code of the library. */
SEXP rm_call(SEXP fnx, SEXP argx, SEXP singlex) {
  int fn, single, nout;
  size_t n, m = 0, i;
  const double *args;
  rm_outdoorsound_error_detail d;
  int32_t code;
  double out64[2] = {0, 0};
  float out32[2] = {0, 0};
  SEXP res, values, field;
  if (TYPEOF(argx) != REALSXP) error("arguments must be a double vector");
  fn = asInteger(fnx);
  single = asLogical(singlex);
  if (fn < 0 || fn >= NFUNC) error("unknown function number");
  n = (size_t)XLENGTH(argx);
  args = REAL(argx);
  if (ARGC[fn] >= 0 && n != (size_t)ARGC[fn]) error("wrong number of arguments");
  if (ARGC[fn] == -2 && n < 2) error("wrong number of arguments");
  if (fn == 11) {
    if (n < 1 || !(args[0] >= 0 && args[0] < 1e9) || args[0] != (double)(size_t)args[0] ||
        n != 1 + 2 * (size_t)args[0])
      error("wrong number of arguments");
    m = (size_t)args[0];
  }
  memset(&d, 0, sizeof d);
  nout = (fn == 16 || fn == 17) ? 2 : 1;
  if (single) {
    float *a = (float *)R_alloc(n + 1, sizeof(float));
    for (i = 0; i < n; i++) a[i] = (float)args[i];
    code = run32(fn, a, n, m, out32, &d);
  } else {
    code = run64(fn, args, n, m, out64, &d);
  }
  d.field[sizeof d.field - 1] = 0;
  PROTECT(res = allocVector(VECSXP, 3));
  SET_VECTOR_ELT(res, 0, ScalarInteger((int)code));
  if ((code & 255) == RM_OUTDOORSOUND_OK) {
    values = allocVector(REALSXP, nout);
    SET_VECTOR_ELT(res, 1, values);
    for (i = 0; i < (size_t)nout; i++) REAL(values)[i] = single ? (double)out32[i] : out64[i];
  } else {
    SET_VECTOR_ELT(res, 1, allocVector(REALSXP, 0));
  }
  PROTECT(field = mkString(d.field));
  SET_VECTOR_ELT(res, 2, field);
  UNPROTECT(2);
  return res;
}

/* Uncertainty: one table row for each function; fn is NULL for the functions with batch arrays. */
typedef int32_t (*propagate_fn)(const double *, const double *, const double *,
                                rm_outdoorsound_uncertain *, double *, rm_outdoorsound_error_detail *);
static const struct { propagate_fn fn; int nin; int nout; const char *names; } PROP[NFUNC] = {
  {rm_outdoorsound_saturation_pressure_ratio_propagate, 1, 1, "temperature"},
  {rm_outdoorsound_molar_concentration_water_vapour_propagate, 3, 1, "relative_humidity,temperature,pressure"},
  {rm_outdoorsound_relaxation_frequency_oxygen_propagate, 2, 1, "molar_concentration,pressure"},
  {rm_outdoorsound_relaxation_frequency_nitrogen_propagate, 3, 1, "molar_concentration,temperature,pressure"},
  {rm_outdoorsound_attenuation_coefficient_propagate, 4, 1, "frequency,temperature,relative_humidity,pressure"},
  {rm_outdoorsound_barrier_path_difference_propagate, 6, 1, "source_x,source_y,edge_x,edge_y,receiver_x,receiver_y"},
  {rm_outdoorsound_fresnel_number_propagate, 2, 1, "path_difference,wavelength"},
  {rm_outdoorsound_barrier_attenuation_propagate, 5, 1, "path_difference,wavelength,c2,c3,meteorological_factor"},
  {rm_outdoorsound_kurze_anderson_attenuation_propagate, 1, 1, "fresnel_number"},
  {NULL, 0, 0, ""},
  {rm_outdoorsound_meteorological_correction_propagate, 4, 1, "c0,source_height,receiver_height,distance"},
  {NULL, 0, 0, ""},
  {rm_outdoorsound_ground_attenuation_alternative_propagate, 2, 1, "mean_height,distance"},
  {rm_outdoorsound_path_length_difference_propagate, 3, 1, "source_height,receiver_height,distance"},
  {rm_outdoorsound_specular_cos_angle_propagate, 3, 1, "source_height,receiver_height,distance"},
  {rm_outdoorsound_two_ray_excess_attenuation_propagate, 6, 1, "source_height,receiver_height,distance,wavenumber,reflection_re,reflection_im"},
  {rm_outdoorsound_delany_bazley_impedance_propagate, 2, 2, "frequency,flow_resistivity"},
  {rm_outdoorsound_plane_wave_reflection_coefficient_propagate, 3, 2, "impedance_re,impedance_im,cos_angle"},
  {rm_outdoorsound_ray_radius_of_curvature_propagate, 3, 1, "sound_speed,gradient,launch_angle"},
  {rm_outdoorsound_ray_height_propagate, 4, 1, "sound_speed,gradient,launch_angle,distance"},
  {rm_outdoorsound_shadow_zone_distance_propagate, 4, 1, "source_height,receiver_height,sound_speed,gradient"},
  {rm_outdoorsound_point_source_level_propagate, 3, 1, "sound_power_level,directivity_factor,distance"},
  {rm_outdoorsound_divergence_between_propagate, 2, 1, "reference_distance,distance"},
  {rm_outdoorsound_line_source_level_propagate, 2, 1, "sound_power_level,distance"},
  {rm_outdoorsound_finite_line_source_level_propagate, 4, 1, "sound_power_level,distance,start,end"}
};

/* values, std_devs: doubles; corr: NULL or n*n doubles (row-major).
 * Returns list(status, outputs (nout x 3: value, std_dev, note), gradient (nout x nin), field, reason). */
SEXP rm_propagate(SEXP fnx, SEXP valx, SEXP sdx, SEXP corx) {
  int fn = asInteger(fnx), i, j;
  rm_outdoorsound_error_detail d;
  rm_outdoorsound_uncertain out[2];
  double grad[12];
  int32_t code;
  SEXP res, o, g;
  if (fn < 0 || fn >= NFUNC || PROP[fn].fn == NULL) error("function has no uncertainty entry");
  if (TYPEOF(valx) != REALSXP || TYPEOF(sdx) != REALSXP || XLENGTH(valx) != PROP[fn].nin ||
      XLENGTH(sdx) != PROP[fn].nin)
    error("wrong number of values");
  if (corx != R_NilValue && (TYPEOF(corx) != REALSXP || XLENGTH(corx) != (R_xlen_t)PROP[fn].nin * PROP[fn].nin))
    error("wrong size of the correlation matrix");
  memset(&d, 0, sizeof d);
  memset(out, 0, sizeof out);
  memset(grad, 0, sizeof grad);
  code = PROP[fn].fn(REAL(valx), REAL(sdx), corx == R_NilValue ? NULL : REAL(corx), out, grad, &d);
  d.field[sizeof d.field - 1] = 0;
  d.reason[sizeof d.reason - 1] = 0;
  PROTECT(res = allocVector(VECSXP, 5));
  SET_VECTOR_ELT(res, 0, ScalarInteger((int)code));
  o = allocMatrix(REALSXP, PROP[fn].nout, 3);
  SET_VECTOR_ELT(res, 1, o);
  g = allocMatrix(REALSXP, PROP[fn].nout, PROP[fn].nin);
  SET_VECTOR_ELT(res, 2, g);
  for (i = 0; i < PROP[fn].nout; i++) {
    REAL(o)[i] = out[i].value;
    REAL(o)[i + PROP[fn].nout] = out[i].std_dev;
    REAL(o)[i + 2 * PROP[fn].nout] = (double)out[i].note;
    for (j = 0; j < PROP[fn].nin; j++) REAL(g)[i + j * PROP[fn].nout] = grad[i * PROP[fn].nin + j];
  }
  SET_VECTOR_ELT(res, 3, mkString(d.field));
  SET_VECTOR_ELT(res, 4, mkString(d.reason));
  UNPROTECT(1);
  return res;
}

SEXP rm_note_text(SEXP notex) {
  return mkString(rm_outdoor_sound_note_text((uint32_t)asInteger(notex)));
}

SEXP rm_text(SEXP codex) {
  return mkString(rm_outdoorsound_error_kind_name(asInteger(codex)));
}

SEXP rm_version(void) {
  return mkString(rm_outdoorsound_version());
}

static const R_CallMethodDef CALLS[] = {
  {"rm_call", (DL_FUNC)&rm_call, 3},
  {"rm_propagate", (DL_FUNC)&rm_propagate, 4},
  {"rm_note_text", (DL_FUNC)&rm_note_text, 1},
  {"rm_text", (DL_FUNC)&rm_text, 1},
  {"rm_version", (DL_FUNC)&rm_version, 0},
  {NULL, NULL, 0}
};

void R_init_ricemathoutdoorsound(DllInfo *info) {
  R_registerRoutines(info, NULL, CALLS, NULL, NULL);
  R_useDynamicSymbols(info, FALSE);
}
