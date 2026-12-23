/* C99 test of the _propagate exports against tests/data/uncertain_reference.tsv (made by
 * tools/oracle/uncertain_reference.py). Run from the repository root. No value is typed here. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ricemath_outdoor_sound_uncertain.h"

typedef int32_t (*prop_fn)(const double *, const double *, const double *, rm_outdoorsound_uncertain *, double *, rm_outdoorsound_error_detail *);
static int failures = 0;
#define EXPECT(c, ...) do { if (!(c)) { failures++; printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)

/* The plain value of each function, with its status in st. */
static double plain_value(const char *name, const double *v, int imag, int *st) {
  double o = 0.0; rm_outdoorsound_complex z = {0.0, 0.0}; int32_t s = 0;
#define F1(n) if (!strcmp(name, #n)) { s = rm_outdoorsound_##n(v[0], &o, NULL); }
#define F2(n) if (!strcmp(name, #n)) { s = rm_outdoorsound_##n(v[0], v[1], &o, NULL); }
#define F3(n) if (!strcmp(name, #n)) { s = rm_outdoorsound_##n(v[0], v[1], v[2], &o, NULL); }
#define F4(n) if (!strcmp(name, #n)) { s = rm_outdoorsound_##n(v[0], v[1], v[2], v[3], &o, NULL); }
  F1(saturation_pressure_ratio) F3(molar_concentration_water_vapour) F2(relaxation_frequency_oxygen)
  F3(relaxation_frequency_nitrogen) F4(attenuation_coefficient) F2(fresnel_number)
  if (!strcmp(name, "barrier_attenuation")) s = rm_outdoorsound_barrier_attenuation(v[0], v[1], v[2], v[3], v[4], &o, NULL);
  F1(kurze_anderson_attenuation) F4(meteorological_correction) F2(ground_attenuation_alternative)
  F3(path_length_difference) F3(specular_cos_angle)
  if (!strcmp(name, "two_ray_excess_attenuation")) { double r[2]; r[0] = v[4]; r[1] = v[5]; s = rm_outdoorsound_two_ray_excess_attenuation(v[0], v[1], v[2], v[3], r, &o, NULL); }
  if (!strcmp(name, "delany_bazley_impedance")) { s = rm_outdoorsound_delany_bazley_impedance(v[0], v[1], &z, NULL); o = imag ? z.im : z.re; }
  if (!strcmp(name, "plane_wave_reflection_coefficient")) { double zi[2]; zi[0] = v[0]; zi[1] = v[1]; s = rm_outdoorsound_plane_wave_reflection_coefficient(zi, v[2], &z, NULL); o = imag ? z.im : z.re; }
  F3(ray_radius_of_curvature) F4(ray_height) F4(shadow_zone_distance) F3(point_source_level)
  F2(divergence_between) F2(line_source_level) F4(finite_line_source_level)
  *st = (int)s; return o;
}
static prop_fn find(const char *name) {
#define E(n) if (!strcmp(name, #n)) return rm_outdoorsound_##n##_propagate;
  E(saturation_pressure_ratio) E(molar_concentration_water_vapour) E(relaxation_frequency_oxygen)
  E(relaxation_frequency_nitrogen) E(attenuation_coefficient) E(fresnel_number) E(barrier_attenuation)
  E(kurze_anderson_attenuation) E(meteorological_correction) E(ground_attenuation_alternative)
  E(path_length_difference) E(specular_cos_angle) E(two_ray_excess_attenuation) E(delany_bazley_impedance)
  E(plane_wave_reflection_coefficient) E(ray_radius_of_curvature) E(ray_height) E(shadow_zone_distance)
  E(point_source_level) E(divergence_between) E(line_source_level) E(finite_line_source_level)
  return NULL;
}
static int csv(const char *s, double *out) {
  int n = 0; char *end;
  while (*s) { out[n++] = strtod(s, &end); s = end; if (*s == ',') s++; }
  return n;
}
static int close_to(double a, double b) { return fabs(a - b) <= 1e-9 * fabs(b) + 1e-300; }

static void row(char *line) {
  char *f[5]; int k = 0; char *p = line;
  while (k < 5) { f[k++] = p; p = strchr(p, '\t'); if (!p) break; *p++ = 0; }
  if (k < 5) return;
  char name[96]; strncpy(name, f[0], sizeof name - 1); name[sizeof name - 1] = 0;
  int imag = 0; char *dot = strchr(name, '.');
  if (dot) { imag = dot[1] == 'i'; *dot = 0; }
  double v[8], s[8], g[8], ref_sd = strtod(f[4], NULL);
  int n = csv(f[1], v); csv(f[2], s); int ng = csv(f[3], g);
  prop_fn fn = find(name);
  EXPECT(fn != NULL, "no export for %s", name);
  EXPECT(ng == n, "gradient length %s", name);
  if (!fn || ng != n) return;
  rm_outdoorsound_uncertain out[2]; double grad[16]; rm_outdoorsound_error_detail d;
  int32_t code = fn(v, s, NULL, out, grad, &d);
  EXPECT(code == 0, "%s status %d (%s)", name, (int)code, d.reason);
  if (code) return;
  int st = 0; double plain = plain_value(name, v, imag, &st);
  rm_outdoorsound_uncertain *o = &out[imag];
  EXPECT(st == 0 && memcmp(&plain, &o->value, sizeof plain) == 0, "%s nominal bits", name);
  EXPECT(close_to(o->std_dev, ref_sd), "%s std_dev %.17g vs %.17g", name, o->std_dev, ref_sd);
  for (int i = 0; i < n; i++) EXPECT(close_to(grad[(imag ? n : 0) + i], g[i]) || fabs(g[i]) < 1e-300, "%s gradient %d", name, i);
  /* identity correlation equals NULL correlation */
  double r[64]; memset(r, 0, sizeof r);
  for (int i = 0; i < n; i++) r[i * n + i] = 1.0;
  rm_outdoorsound_uncertain out2[2]; double grad2[16];
  EXPECT(fn(v, s, r, out2, grad2, NULL) == 0, "%s identity", name);
  EXPECT(memcmp(&out2[imag].std_dev, &o->std_dev, sizeof(double)) == 0, "%s identity bits", name);
  EXPECT(fn(v, s, NULL, out2, NULL, NULL) == 0, "%s null grad", name);
  double zero[8] = {0};
  EXPECT(fn(v, zero, NULL, out2, NULL, NULL) == 0 && out2[imag].std_dev == 0.0, "%s exact", name);
  /* a bad std_dev reports an error and leaves the sentinels alone */
  double bad[8]; memcpy(bad, s, sizeof bad); bad[0] = -1.0;
  rm_outdoorsound_uncertain sent[2]; memset(sent, 0x5a, sizeof sent);
  double gs[16]; memset(gs, 0x5a, sizeof gs);
  rm_outdoorsound_uncertain keep[2]; memcpy(keep, sent, sizeof sent);
  code = fn(v, bad, NULL, sent, gs, &d);
  EXPECT((code & 255) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s bad std_dev code %d", name, (int)code);
  EXPECT(memcmp(keep, sent, sizeof sent) == 0 && ((unsigned char *)gs)[0] == 0x5a, "%s output untouched", name);
  bad[0] = NAN; EXPECT((fn(v, bad, NULL, sent, gs, NULL) & 255) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s NaN std_dev", name);
  bad[0] = INFINITY; EXPECT((fn(v, bad, NULL, sent, gs, NULL) & 255) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s inf std_dev", name);
  EXPECT((fn(NULL, s, NULL, sent, gs, NULL) & 255) == RM_OUTDOORSOUND_NULL_POINTER, "%s null values", name);
  EXPECT((fn(v, NULL, NULL, sent, gs, NULL) & 255) == RM_OUTDOORSOUND_NULL_POINTER, "%s null std", name);
  EXPECT((fn(v, s, NULL, NULL, gs, NULL) & 255) == RM_OUTDOORSOUND_NULL_POINTER, "%s null out", name);
  double inv[8]; memcpy(inv, v, sizeof inv); inv[0] = NAN;
  EXPECT(fn(inv, s, NULL, sent, gs, NULL) != 0 && memcmp(keep, sent, sizeof sent) == 0, "%s invalid nominal", name);
}

int main(void) {
  FILE *fp = fopen("tests/data/uncertain_reference.tsv", "r");
  char line[4096]; int rows = 0;
  if (!fp) { printf("cannot open the reference file\n"); return 2; }
  while (fgets(line, sizeof line, fp)) {
    size_t len = strlen(line);
    while (len && (line[len - 1] == '\n' || line[len - 1] == '\r')) line[--len] = 0;
    if (line[0] == '#' || !len) continue;
    row(line); rows++;
  }
  fclose(fp);
  EXPECT(rows >= 60, "rows %d", rows);
  EXPECT(strstr(rm_outdoor_sound_note_text(RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT | (2u << 8)), "near_limit") != NULL, "note text");
  EXPECT(strstr(rm_outdoor_sound_note_text(RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE), "unavailable") != NULL, "unavailable text");
  { double v = 1.0, s = 0.6; rm_outdoorsound_uncertain o;
    EXPECT(rm_outdoorsound_saturation_pressure_ratio_propagate(&v, &s, NULL, &o, NULL, NULL) == 0 && (o.note & 255) == RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT && ((o.note >> 8) & 255) == 1, "near_limit note"); }
  { float v = 293.15f, s = 0.5f; rm_outdoorsound_uncertain_f32 o;
    EXPECT(rm_outdoorsound_saturation_pressure_ratio_propagate_f32(&v, &s, NULL, &o, NULL, NULL) == 0 && o.note == 0 && o.std_dev > 0.0f, "f32 call"); }
  if (failures) printf("uncertain_propagate: %d failures\n", failures); else printf("uncertain_propagate: ok (%d rows)\n", rows);
  return failures ? 1 : 0;
}
