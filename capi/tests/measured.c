/* C99 test of the measured exports (rm_outdoor_sound_<name>_u and _f32_u) against the _propagate
 * exports, the plain calls and tests/data/uncertain_reference.tsv. No reference value is typed
 * here; only the small warning and error probes are. Run from the repository root. */
#include <math.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "ricemath_outdoor_sound_uncertain.h"

static int failures = 0;
#define EXPECT(c, ...) do { if (!(c)) { failures++; printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)

typedef struct { double v[8], s[8]; } in_t;
typedef int32_t (*u_fn)(const in_t *, rm_outdoorsound_uncertain *, rm_outdoorsound_error_detail *);
typedef int32_t (*uf_fn)(const in_t *, rm_outdoorsound_uncertain_f32 *, rm_outdoorsound_error_detail *);
typedef int32_t (*pd_fn)(const in_t *, double *);
typedef int32_t (*pf_fn)(const in_t *, float *);
typedef int32_t (*pr_fn)(const double *, const double *, const double *, rm_outdoorsound_uncertain *, double *, rm_outdoorsound_error_detail *);

static rm_outdoorsound_measured mk(const in_t *x, int i) { rm_outdoorsound_measured m; m.value = x->v[i]; m.std_dev = x->s[i]; return m; }
static rm_outdoorsound_measured_f32 mkf(const in_t *x, int i) { rm_outdoorsound_measured_f32 m; m.value = (float)x->v[i]; m.std_dev = (float)x->s[i]; return m; }
static rm_outdoorsound_measured_complex mkc(const in_t *x, int i) { rm_outdoorsound_measured_complex m; m.re = mk(x, i); m.im = mk(x, i + 1); return m; }
static rm_outdoorsound_measured_complex_f32 mkcf(const in_t *x, int i) { rm_outdoorsound_measured_complex_f32 m; m.re = mkf(x, i); m.im = mkf(x, i + 1); return m; }
#define MV(i) mk(x, i)
#define MF(i) mkf(x, i)
#define PV(i) x->v[i]
#define PF(i) ((float)x->v[i])
#define A1(m) m(0)
#define A2(m) m(0), m(1)
#define A3(m) m(0), m(1), m(2)
#define A4(m) m(0), m(1), m(2), m(3)
#define A5(m) m(0), m(1), m(2), m(3), m(4)
#define D(n, A) \
  static int32_t u_##n(const in_t *x, rm_outdoorsound_uncertain *o, rm_outdoorsound_error_detail *d) { return rm_outdoor_sound_##n##_u(A(MV), o, d); } \
  static int32_t uf_##n(const in_t *x, rm_outdoorsound_uncertain_f32 *o, rm_outdoorsound_error_detail *d) { return rm_outdoor_sound_##n##_f32_u(A(MF), o, d); } \
  static int32_t pd_##n(const in_t *x, double *o) { return rm_outdoorsound_##n(A(PV), o, NULL); } \
  static int32_t pf_##n(const in_t *x, float *o) { return rm_outdoorsound_##n##_f32(A(PF), o, NULL); }
D(molar_concentration_water_vapour, A3) 
D(fresnel_number, A2) D(barrier_attenuation, A5)
D(kurze_anderson_attenuation, A1) D(ground_attenuation_alternative, A2)
D(path_length_difference, A3) D(specular_cos_angle, A3) D(ray_radius_of_curvature, A3) D(ray_height, A4)
D(shadow_zone_distance, A4) D(point_source_level, A3) D(divergence_between, A2) D(line_source_level, A2)
D(finite_line_source_level, A4)

/* Handles and complex values: the plain call takes pointers to plain numbers. */
static int32_t u_barrier_path_difference(const in_t *x, rm_outdoorsound_uncertain *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex a = mkc(x, 0);
  rm_outdoorsound_measured_complex b = mkc(x, 2);
  rm_outdoorsound_measured_complex c = mkc(x, 4);
  return rm_outdoor_sound_barrier_path_difference_u(&a, &b, &c, o, d);
}
static int32_t uf_barrier_path_difference(const in_t *x, rm_outdoorsound_uncertain_f32 *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex_f32 a = mkcf(x, 0);
  rm_outdoorsound_measured_complex_f32 b = mkcf(x, 2);
  rm_outdoorsound_measured_complex_f32 c = mkcf(x, 4);
  return rm_outdoor_sound_barrier_path_difference_f32_u(&a, &b, &c, o, d);
}
static int32_t pd_barrier_path_difference(const in_t *x, double *o) { return rm_outdoorsound_barrier_path_difference(x->v, x->v + 2, x->v + 4, o, NULL); }
static int32_t pf_barrier_path_difference(const in_t *x, float *o) {
  float a[6];
  int i;
  for (i = 0; i < 6; i++) {
    a[i] = (float)x->v[i];
  }
  return rm_outdoorsound_barrier_path_difference_f32(a, a + 2, a + 4, o, NULL);
}
static int32_t u_two_ray_excess_attenuation(const in_t *x, rm_outdoorsound_uncertain *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex r = mkc(x, 4);
  return rm_outdoor_sound_two_ray_excess_attenuation_u(MV(0), MV(1), MV(2), MV(3), &r, o, d);
}
static int32_t uf_two_ray_excess_attenuation(const in_t *x, rm_outdoorsound_uncertain_f32 *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex_f32 r = mkcf(x, 4);
  return rm_outdoor_sound_two_ray_excess_attenuation_f32_u(MF(0), MF(1), MF(2), MF(3), &r, o, d);
}
static int32_t pd_two_ray_excess_attenuation(const in_t *x, double *o) { return rm_outdoorsound_two_ray_excess_attenuation(x->v[0], x->v[1], x->v[2], x->v[3], x->v + 4, o, NULL); }
static int32_t pf_two_ray_excess_attenuation(const in_t *x, float *o) {
  float r[2]; r[0] = PF(4); r[1] = PF(5);
  return rm_outdoorsound_two_ray_excess_attenuation_f32(PF(0), PF(1), PF(2), PF(3), r, o, NULL);
}
static int32_t u_delany_bazley_impedance(const in_t *x, rm_outdoorsound_uncertain *o, rm_outdoorsound_error_detail *d) {
  return rm_outdoor_sound_delany_bazley_impedance_u(MV(0), MV(1), (rm_outdoorsound_uncertain_complex *)o, d);
}
static int32_t uf_delany_bazley_impedance(const in_t *x, rm_outdoorsound_uncertain_f32 *o, rm_outdoorsound_error_detail *d) {
  return rm_outdoor_sound_delany_bazley_impedance_f32_u(MF(0), MF(1), (rm_outdoorsound_uncertain_complex_f32 *)o, d);
}
static int32_t pd_delany_bazley_impedance(const in_t *x, double *o) { return rm_outdoorsound_delany_bazley_impedance(PV(0), PV(1), (rm_outdoorsound_complex *)o, NULL); }
static int32_t pf_delany_bazley_impedance(const in_t *x, float *o) { return rm_outdoorsound_delany_bazley_impedance_f32(PF(0), PF(1), (rm_outdoorsound_complex_f32 *)o, NULL); }
static int32_t u_plane_wave_reflection_coefficient(const in_t *x, rm_outdoorsound_uncertain *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex z = mkc(x, 0);
  return rm_outdoor_sound_plane_wave_reflection_coefficient_u(&z, MV(2), (rm_outdoorsound_uncertain_complex *)o, d);
}
static int32_t uf_plane_wave_reflection_coefficient(const in_t *x, rm_outdoorsound_uncertain_f32 *o, rm_outdoorsound_error_detail *d) {
  rm_outdoorsound_measured_complex_f32 z = mkcf(x, 0);
  return rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u(&z, MF(2), (rm_outdoorsound_uncertain_complex_f32 *)o, d);
}
static int32_t pd_plane_wave_reflection_coefficient(const in_t *x, double *o) { return rm_outdoorsound_plane_wave_reflection_coefficient(x->v, PV(2), (rm_outdoorsound_complex *)o, NULL); }
static int32_t pf_plane_wave_reflection_coefficient(const in_t *x, float *o) {
  float z[2]; z[0] = PF(0); z[1] = PF(1);
  return rm_outdoorsound_plane_wave_reflection_coefficient_f32(z, PF(2), (rm_outdoorsound_complex_f32 *)o, NULL);
}

typedef struct { const char *name; u_fn u; uf_fn uf; pd_fn pd; pf_fn pf; pr_fn pr; } entry;
#define E(n) { #n, u_##n, uf_##n, pd_##n, pf_##n, rm_outdoorsound_##n##_propagate },
static const entry table[] = {
  E(molar_concentration_water_vapour) 
  E(fresnel_number) E(barrier_attenuation) E(barrier_path_difference)
  E(kurze_anderson_attenuation) E(ground_attenuation_alternative)
  E(path_length_difference) E(specular_cos_angle) E(two_ray_excess_attenuation) E(delany_bazley_impedance)
  E(plane_wave_reflection_coefficient) E(ray_radius_of_curvature) E(ray_height) E(shadow_zone_distance)
  E(point_source_level) E(divergence_between) E(line_source_level) E(finite_line_source_level)
};
#define NENTRY (sizeof table / sizeof table[0])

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
  for (i = 0; i < NENTRY; i++) {
    if (strcmp(name, table[i].name) == 0) {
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
static int32_t low(int32_t code) { return code & 255; }

static void check_f32(const entry *e, int imag, const in_t *x) {
  rm_outdoorsound_uncertain_f32 of[2];
  float plainf[2] = {0, 0};
  if (e->uf(x, of, NULL) == 0) {
    EXPECT(e->pf(x, plainf) == 0 && same_bytes(&plainf[imag], &of[imag].value, sizeof(float)), "%s f32 nominal bits", e->name);
    EXPECT(of[imag].std_dev >= 0.0f, "%s f32 std_dev", e->name);
  }
}

static void check_exact(const entry *e, int imag, const in_t *x) {
  rm_outdoorsound_uncertain o[2];
  in_t z = *x;
  int i;
  for (i = 0; i < 8; i++) {
    z.s[i] = 0.0;
  }
  EXPECT(e->u(&z, o, NULL) == 0 && o[imag].std_dev == 0.0, "%s exact inputs", e->name);
}

static void check_errors(const entry *e, const in_t *x) {
  rm_outdoorsound_error_detail d;
  rm_outdoorsound_uncertain sent[2];
  rm_outdoorsound_uncertain keep[2];
  in_t b = *x;
  int32_t c;
  memset(sent, 0x5a, sizeof sent);
  memcpy(keep, sent, sizeof sent);
  b.s[0] = -1.0;
  c = e->u(&b, sent, &d);
  EXPECT(low(c) == RM_OUTDOORSOUND_BAD_STD_DEV && (c >> 8) == 1 && same_bytes(keep, sent, sizeof sent), "%s bad std_dev %d", e->name, (int)c);
  b = *x;
  b.v[0] = NAN;
  EXPECT(e->u(&b, sent, NULL) != 0 && same_bytes(keep, sent, sizeof sent), "%s invalid nominal", e->name);
  EXPECT(low(e->u(x, NULL, &d)) == RM_OUTDOORSOUND_NULL_POINTER, "%s null out", e->name);
}

static void check_row(const entry *e, int imag, const in_t *x, double ref_sd) {
  rm_outdoorsound_uncertain o[2];
  rm_outdoorsound_uncertain p[2];
  rm_outdoorsound_error_detail d;
  double plain[2] = {0, 0};
  double grad[16];
  int32_t st = e->u(x, o, &d);
  EXPECT(st == 0, "%s status %d (%s)", e->name, (int)st, d.reason);
  if (st != 0) {
    return;
  }
  EXPECT(e->pd(x, plain) == 0 && same_bytes(&plain[imag], &o[imag].value, sizeof(double)), "%s nominal bits", e->name);
  EXPECT(close_to(o[imag].std_dev, ref_sd), "%s std_dev %.17g vs %.17g", e->name, o[imag].std_dev, ref_sd);
  EXPECT(e->pr(x->v, x->s, NULL, p, grad, NULL) == 0 && same_bytes(&p[imag].std_dev, &o[imag].std_dev, sizeof(double)) && o[imag].reserved == 0, "%s equals propagate", e->name);
  check_f32(e, imag, x);
  check_exact(e, imag, x);
  check_errors(e, x);
}

static void row(char *line) {
  char *f[5];
  char *p = line;
  char name[96];
  char *dot;
  int k = 0;
  int imag = 0;
  in_t x;
  const entry *e;
  memset(&x, 0, sizeof x);
  while (k < 5) {
    f[k++] = p;
    p = strchr(p, '\t');
    if (p == NULL) {
      break;
    }
    *p++ = 0;
  }
  if (k < 5) {
    return;
  }
  strncpy(name, f[0], sizeof name - 1); name[sizeof name - 1] = 0;
  dot = strchr(name, '.');
  if (dot) { imag = dot[1] == 'i'; *dot = 0; }
  csv(f[1], x.v); csv(f[2], x.s);
  if (withdrawn(name)) {
    return;
  }
  e = find(name);
  EXPECT(e != NULL, "no export for %s", name);
  if (e != NULL) {
    check_row(e, imag, &x, strtod(f[4], NULL));
  }
}

static void check_warning_and_nulls(void) {
  rm_outdoorsound_measured t;
  rm_outdoorsound_uncertain o;
  rm_outdoorsound_uncertain sent;
  rm_outdoorsound_error_detail d;
  rm_outdoorsound_measured_complex_f32 z;
  rm_outdoorsound_measured_f32 zero;
  rm_outdoorsound_uncertain_complex_f32 oc;
  t.value = 1.0; t.std_dev = 0.6;
  memset(&z, 0, sizeof z); memset(&zero, 0, sizeof zero);
  EXPECT(rm_outdoor_sound_kurze_anderson_attenuation_u(t, &o, &d) == 0 && (o.note & 255) == 1 && ((o.note >> 8) & 255) == 1, "near_limit note");
  EXPECT(strstr(rm_outdoor_sound_note_text(o.note), "near_limit") != NULL, "note text");
  memset(&sent, 0x5a, sizeof sent);
  EXPECT(low(rm_outdoor_sound_barrier_path_difference_u(NULL, NULL, NULL, &sent, &d)) == RM_OUTDOORSOUND_NULL_POINTER && (d.code >> 8) == 1, "null source");
  EXPECT(low(rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u(NULL, zero, &oc, &d)) == RM_OUTDOORSOUND_NULL_POINTER, "null impedance");
  EXPECT(low(rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u(&z, zero, NULL, &d)) == RM_OUTDOORSOUND_NULL_POINTER && (d.code >> 8) == 3, "null out");
}

typedef struct { int id, fails; } work_t;
static int worker_iteration(int id) {
  rm_outdoorsound_measured ok;
  rm_outdoorsound_measured warn;
  rm_outdoorsound_measured bad;
  rm_outdoorsound_measured_f32 okf;
  rm_outdoorsound_uncertain o1;
  rm_outdoorsound_uncertain o2;
  rm_outdoorsound_uncertain sent;
  rm_outdoorsound_uncertain_f32 of;
  rm_outdoorsound_error_detail d;
  double plain = 0.0;
  int fails = 0;
  ok.value = 10.0 * (id + 1);
  ok.std_dev = 0.1;
  warn.value = 1.0;
  warn.std_dev = 0.6;
  bad.value = 1.0;
  bad.std_dev = -1.0;
  okf.value = (float)ok.value;
  okf.std_dev = 0.1f;
  memset(&sent, 0x5a, sizeof sent);
  if (rm_outdoor_sound_line_source_level_u(ok, ok, &o1, NULL) != 0 || rm_outdoorsound_line_source_level(ok.value, ok.value, &plain, NULL) != 0 || !same_bytes(&plain, &o1.value, sizeof plain) || o1.note != 0) {
    fails++;
  }
  if (rm_outdoor_sound_line_source_level_f32_u(okf, okf, &of, NULL) != 0 || of.note != 0) {
    fails++;
  }
  if (rm_outdoor_sound_kurze_anderson_attenuation_u(warn, &o2, NULL) != 0 || o2.note != (RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT | (1u << 8)) || strstr(rm_outdoor_sound_note_text(o2.note), "near_limit") == NULL) {
    fails++;
  }
  if (low(rm_outdoor_sound_line_source_level_u(bad, ok, &sent, &d)) != RM_OUTDOORSOUND_BAD_STD_DEV || sent.note != 0x5a5a5a5au) {
    fails++;
  }
  return fails;
}

static void *worker(void *arg) {
  work_t *w = (work_t *)arg;
  int i;
  for (i = 0; i < 2000; i++) {
    w->fails += worker_iteration(w->id);
  }
  return NULL;
}

static int read_rows(FILE *fp) {
  char line[4096];
  int rows = 0;
  while (fgets(line, sizeof line, fp)) {
    size_t len = strlen(line);
    while (len && (line[len - 1] == '\n' || line[len - 1] == '\r')) {
      line[--len] = 0;
    }
    if (line[0] == '#' || len == 0) {
      continue;
    }
    row(line);
    rows++;
  }
  return rows;
}

int main(void) {
  FILE *fp = fopen("tests/data/uncertain_reference.tsv", "r");
  int rows;
  pthread_t th[4];
  work_t w[4];
  int i;
  if (!fp) {
    printf("cannot open the reference file\n");
    return 2;
  }
  rows = read_rows(fp);
  fclose(fp);
  EXPECT(rows >= 60, "rows %d", rows);
  check_warning_and_nulls();
  for (i = 0; i < 4; i++) {
    w[i].id = i;
    w[i].fails = 0;
    pthread_create(&th[i], NULL, worker, &w[i]);
  }
  for (i = 0; i < 4; i++) {
    pthread_join(th[i], NULL);
    EXPECT(w[i].fails == 0, "thread %d", i);
  }
  if (failures) {
    printf("measured: %d failures\n", failures);
  } else {
    printf("measured: ok (%d rows)\n", rows);
  }
  return failures ? 1 : 0;
}
