/* C99 test of the _propagate exports against tests/data/uncertain_reference.tsv (made by
 * tools/oracle/uncertain_reference.py). Run from the repository root. No value is typed here. */
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ricemath_outdoor_sound_uncertain.h"

typedef int32_t (*prop_fn)(const double *, const double *, const double *, rm_outdoorsound_uncertain *, double *, rm_outdoorsound_error_detail *);
typedef int32_t (*plain_fn)(const double *, int, double *);
static int failures = 0;
#define EXPECT(c, ...) do { if (!(c)) { failures++; printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)

/* The plain value of each function: one small wrapper each, status returned. */
#define P1(n) static int32_t plain_##n(const double *v, int im, double *o) { (void)im; return rm_outdoorsound_##n(v[0], o, NULL); }
#define P2(n) static int32_t plain_##n(const double *v, int im, double *o) { (void)im; return rm_outdoorsound_##n(v[0], v[1], o, NULL); }
#define P3(n) static int32_t plain_##n(const double *v, int im, double *o) { (void)im; return rm_outdoorsound_##n(v[0], v[1], v[2], o, NULL); }
#define P4(n) static int32_t plain_##n(const double *v, int im, double *o) { (void)im; return rm_outdoorsound_##n(v[0], v[1], v[2], v[3], o, NULL); }
P3(molar_concentration_water_vapour) 
P2(fresnel_number)
P1(kurze_anderson_attenuation) P2(ground_attenuation_alternative)
P3(path_length_difference) P3(specular_cos_angle)
P3(ray_radius_of_curvature) P4(ray_height) P4(shadow_zone_distance) P3(point_source_level)
P2(divergence_between) P2(line_source_level) P4(finite_line_source_level)

static int32_t plain_barrier_attenuation(const double *v, int im, double *o) {
  (void)im;
  return rm_outdoorsound_barrier_attenuation(v[0], v[1], v[2], v[3], v[4], o, NULL);
}
static int32_t plain_barrier_path_difference(const double *v, int im, double *o) {
  (void)im;
  return rm_outdoorsound_barrier_path_difference(v, v + 2, v + 4, o, NULL);
}
static int32_t plain_two_ray_excess_attenuation(const double *v, int im, double *o) {
  double r[2];
  (void)im;
  r[0] = v[4];
  r[1] = v[5];
  return rm_outdoorsound_two_ray_excess_attenuation(v[0], v[1], v[2], v[3], r, o, NULL);
}
static int32_t plain_delany_bazley_impedance(const double *v, int im, double *o) {
  rm_outdoorsound_complex z = {0.0, 0.0};
  int32_t s = rm_outdoorsound_delany_bazley_impedance(v[0], v[1], &z, NULL);
  *o = im ? z.im : z.re;
  return s;
}
static int32_t plain_plane_wave_reflection_coefficient(const double *v, int im, double *o) {
  double zi[2];
  rm_outdoorsound_complex z = {0.0, 0.0};
  int32_t s;
  zi[0] = v[0];
  zi[1] = v[1];
  s = rm_outdoorsound_plane_wave_reflection_coefficient(zi, v[2], &z, NULL);
  *o = im ? z.im : z.re;
  return s;
}

typedef struct { const char *name; prop_fn prop; plain_fn plain; } entry;
#define E(n) { #n, rm_outdoorsound_##n##_propagate, plain_##n },
static const entry table[] = {
  E(molar_concentration_water_vapour) 
  E(fresnel_number) E(barrier_attenuation) E(barrier_path_difference)
  E(kurze_anderson_attenuation) E(ground_attenuation_alternative)
  E(path_length_difference) E(specular_cos_angle) E(two_ray_excess_attenuation) E(delany_bazley_impedance)
  E(plane_wave_reflection_coefficient) E(ray_radius_of_curvature) E(ray_height) E(shadow_zone_distance)
  E(point_source_level) E(divergence_between) E(line_source_level) E(finite_line_source_level)
};

/* True when docs/withdrawn.txt names the function: its rows are not checked. Run from the repository root. */
static int withdrawn(const char *name) {
  char line[512];
  size_t n = strlen(name);
  int found = 0;
  FILE *fp = fopen("docs/withdrawn.txt", "r");
  if (!fp) {
    return 0;
  }
  while (!found && fgets(line, sizeof line, fp)) {
    found = strncmp(line, name, n) == 0 && line[n] == '\t';
  }
  fclose(fp);
  return found;
}

static const entry *find(const char *name) {
  size_t i;
  for (i = 0; i < sizeof table / sizeof table[0]; i++) {
    if (!strcmp(name, table[i].name)) {
      return &table[i];
    }
  }
  return NULL;
}
static int csv(const char *s, double *out) {
  int n = 0;
  char *end;
  while (*s) {
    out[n++] = strtod(s, &end);
    s = end;
    if (*s == ',') {
      s++;
    }
  }
  return n;
}
static int close_to(double a, double b) { return fabs(a - b) <= 1e-9 * fabs(b) + 1e-300; }
static int same_bytes(const void *a, const void *b, size_t n) { return memcmp(a, b, n) == 0; }

typedef struct {
  const entry *e;
  int imag, n;
  double v[8], s[8], g[8], ref_sd;
} refrow;

/* Split one tab-separated line into a refrow; returns 0 when the line is unusable. */
static int parse_row(char *line, refrow *r) {
  char *f[5];
  char *p = line;
  char name[96];
  char *dot;
  int k = 0;
  int ng;
  while (k < 5) {
    f[k++] = p;
    p = strchr(p, '\t');
    if (!p) {
      break;
    }
    *p++ = 0;
  }
  if (k < 5) {
    return 0;
  }
  strncpy(name, f[0], sizeof name - 1);
  name[sizeof name - 1] = 0;
  r->imag = 0;
  dot = strchr(name, '.');
  if (dot) {
    r->imag = dot[1] == 'i';
    *dot = 0;
  }
  r->ref_sd = strtod(f[4], NULL);
  r->n = csv(f[1], r->v);
  csv(f[2], r->s);
  ng = csv(f[3], r->g);
  if (withdrawn(name)) {
    return 0;
  }
  r->e = find(name);
  EXPECT(r->e != NULL, "no export for %s", name);
  EXPECT(ng == r->n, "gradient length %s", name);
  return r->e != NULL && ng == r->n;
}

/* Nominal bits, standard deviation and gradient against the plain call and the reference. */
static void check_values(const refrow *r, const rm_outdoorsound_uncertain *o, const double *grad) {
  const char *name = r->e->name;
  double plain = 0.0;
  int32_t st = r->e->plain(r->v, r->imag, &plain);
  int i;
  EXPECT(st == 0 && same_bytes(&plain, &o->value, sizeof plain), "%s nominal bits", name);
  EXPECT(close_to(o->std_dev, r->ref_sd), "%s std_dev %.17g vs %.17g", name, o->std_dev, r->ref_sd);
  for (i = 0; i < r->n; i++) {
    EXPECT(close_to(grad[(r->imag ? r->n : 0) + i], r->g[i]) || fabs(r->g[i]) < 1e-300, "%s gradient %d", name, i);
  }
}

/* Identity correlation equals NULL correlation; NULL gradient; all-exact inputs. */
static void check_correlation(const refrow *r, const rm_outdoorsound_uncertain *o) {
  const char *name = r->e->name;
  prop_fn fn = r->e->prop;
  double c[64];
  double zero[8] = {0};
  rm_outdoorsound_uncertain out2[2];
  double grad2[16];
  int i;
  memset(c, 0, sizeof c);
  for (i = 0; i < r->n; i++) {
    c[i * r->n + i] = 1.0;
  }
  EXPECT(fn(r->v, r->s, c, out2, grad2, NULL) == 0, "%s identity", name);
  EXPECT(same_bytes(&out2[r->imag].std_dev, &o->std_dev, sizeof o->std_dev), "%s identity bits", name);
  EXPECT(fn(r->v, r->s, NULL, out2, NULL, NULL) == 0, "%s null grad", name);
  EXPECT(fn(r->v, zero, NULL, out2, NULL, NULL) == 0 && out2[r->imag].std_dev == 0.0, "%s exact", name);
}

static int32_t low(int32_t code) { return code & 255; }

static void check_nulls(const refrow *r, rm_outdoorsound_uncertain *sent, double *gs, const rm_outdoorsound_uncertain *keep);

/* Bad inputs report an error and leave the sentinel outputs alone. */
static void check_errors(const refrow *r) {
  const char *name = r->e->name;
  prop_fn fn = r->e->prop;
  double bad[8];
  double gs[16];
  rm_outdoorsound_uncertain sent[2];
  rm_outdoorsound_uncertain keep[2];
  rm_outdoorsound_error_detail d;
  int32_t code;
  memcpy(bad, r->s, sizeof bad);
  bad[0] = -1.0;
  memset(sent, 0x5a, sizeof sent);
  memset(gs, 0x5a, sizeof gs);
  memcpy(keep, sent, sizeof sent);
  code = fn(r->v, bad, NULL, sent, gs, &d);
  EXPECT(low(code) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s bad std_dev code %d", name, (int)code);
  EXPECT(same_bytes(keep, sent, sizeof sent) && ((const unsigned char *)gs)[0] == 0x5a, "%s output untouched", name);
  bad[0] = NAN;
  EXPECT(low(fn(r->v, bad, NULL, sent, gs, NULL)) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s NaN std_dev", name);
  bad[0] = INFINITY;
  EXPECT(low(fn(r->v, bad, NULL, sent, gs, NULL)) == RM_OUTDOORSOUND_BAD_STD_DEV, "%s inf std_dev", name);
  check_nulls(r, sent, gs, keep);
}

/* Required NULL pointers and an invalid nominal input leave the outputs alone. */
static void check_nulls(const refrow *r, rm_outdoorsound_uncertain *sent, double *gs, const rm_outdoorsound_uncertain *keep) {
  const char *name = r->e->name;
  prop_fn fn = r->e->prop;
  double inv[8];
  EXPECT(low(fn(NULL, r->s, NULL, sent, gs, NULL)) == RM_OUTDOORSOUND_NULL_POINTER, "%s null values", name);
  EXPECT(low(fn(r->v, NULL, NULL, sent, gs, NULL)) == RM_OUTDOORSOUND_NULL_POINTER, "%s null std", name);
  EXPECT(low(fn(r->v, r->s, NULL, NULL, gs, NULL)) == RM_OUTDOORSOUND_NULL_POINTER, "%s null out", name);
  memcpy(inv, r->v, sizeof inv);
  inv[0] = NAN;
  EXPECT(fn(inv, r->s, NULL, sent, gs, NULL) != 0 && same_bytes(keep, sent, 2 * sizeof(rm_outdoorsound_uncertain)), "%s invalid nominal", name);
}

static void row(char *line) {
  refrow r;
  rm_outdoorsound_uncertain out[2];
  double grad[16];
  rm_outdoorsound_error_detail d;
  int32_t code;
  if (!parse_row(line, &r)) {
    return;
  }
  code = r.e->prop(r.v, r.s, NULL, out, grad, &d);
  EXPECT(code == 0, "%s status %d (%s)", r.e->name, (int)code, d.reason);
  if (code) {
    return;
  }
  check_values(&r, &out[r.imag], grad);
  check_correlation(&r, &out[r.imag]);
  check_errors(&r);
}

static void check_notes(void) {
  double v = 1.0;
  double s = 0.6;
  float vf = 293.15f;
  float sf = 0.5f;
  rm_outdoorsound_uncertain o;
  rm_outdoorsound_uncertain_f32 of;
  EXPECT(strstr(rm_outdoor_sound_note_text(RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT | (2u << 8)), "near_limit") != NULL, "note text");
  EXPECT(strstr(rm_outdoor_sound_note_text(RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE), "unavailable") != NULL, "unavailable text");
  EXPECT(rm_outdoorsound_kurze_anderson_attenuation_propagate(&v, &s, NULL, &o, NULL, NULL) == 0 && (o.note & 255) == RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT && ((o.note >> 8) & 255) == 1, "near_limit note");
  EXPECT(rm_outdoorsound_kurze_anderson_attenuation_propagate_f32(&vf, &sf, NULL, &of, NULL, NULL) == 0 && of.note == 0 && of.std_dev > 0.0f, "f32 call");
}

int main(void) {
  FILE *fp = fopen("tests/data/uncertain_reference.tsv", "r");
  char line[4096];
  int rows = 0;
  if (!fp) {
    printf("cannot open the reference file\n");
    return 2;
  }
  while (fgets(line, sizeof line, fp)) {
    size_t len = strlen(line);
    while (len && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
      line[--len] = 0;
    }
    if (line[0] == '#' || !len) {
      continue;
    }
    row(line);
    rows++;
  }
  fclose(fp);
  EXPECT(rows >= 60, "rows %d", rows);
  check_notes();
  if (failures) {
    printf("uncertain_propagate: %d failures\n", failures);
  } else {
    printf("uncertain_propagate: ok (%d rows)\n", rows);
  }
  return failures ? 1 : 0;
}
