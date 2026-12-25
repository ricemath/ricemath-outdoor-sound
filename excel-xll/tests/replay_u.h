/* Replay of tests/data/uncertain_reference.tsv through the _U UDFs, and checks of the registration, the
 * empty standard deviation, the note and the errors. Included by harness.c after replay.h (it uses ROWS). */
#define U_REF_CAP 16u
#define U_LINE_CAP 2048u
#define U_SLOTS 6u

typedef XLOPER12 *(*uu_t)(FARPROC, const double *, const double *);
typedef struct {
    const char *name, *proc, *excel;
    uu_t call;
    const char *type;
    size_t count;
} urow_t;

static XLOPER12 g_u_ops[U_SLOTS];
static XLOPER12 g_u_cells[U_SLOTS][2];

/* A range of two numbers in slot `slot`. */
static XLOPER12 *mk2(size_t slot, double first, double second)
{
    XLOPER12 *op = &g_u_ops[slot];
    memset(g_u_cells[slot], 0, sizeof g_u_cells[slot]);
    g_u_cells[slot][0].val.num = first;
    g_u_cells[slot][0].xltype = xltypeNum;
    g_u_cells[slot][1].val.num = second;
    g_u_cells[slot][1].xltype = xltypeNum;
    memset(op, 0, sizeof *op);
    op->val.array.values = g_u_cells[slot];
    op->val.array.rows = 1;
    op->val.array.columns = 2;
    op->xltype = xltypeMulti;
    return op;
}

#define D1 double
#define D2 double, double
#define D3 double, double, double
#define D4 double, double, double, double
#define D5 double, double, double, double, double
typedef XLOPER12 *(*uf_B1U)(D2);
typedef XLOPER12 *(*uf_B2U)(D4);
typedef XLOPER12 *(*uf_B3U)(D3, D3);
typedef XLOPER12 *(*uf_B4U)(D4, D4);
typedef XLOPER12 *(*uf_B5U)(D5, D5);
typedef XLOPER12 *(*uf_P3U)(XLOPER12 *, XLOPER12 *, XLOPER12 *, XLOPER12 *, XLOPER12 *, XLOPER12 *);
typedef XLOPER12 *(*uf_B4PU)(D4, XLOPER12 *, D4, XLOPER12 *);
typedef XLOPER12 *(*uf_C2U)(D4);
typedef XLOPER12 *(*uf_QBU)(XLOPER12 *, double, XLOPER12 *, double);
#define UU_FN(shape, ...) \
    static XLOPER12 *uu_##shape(FARPROC p, const double *v, const double *s) \
    { \
        uf_##shape f = NULL; \
        memcpy((void *)&f, (const void *)&p, sizeof f); \
        return f(__VA_ARGS__); \
    }
UU_FN(B1U, v[0], s[0])
UU_FN(B2U, v[0], v[1], s[0], s[1])
UU_FN(B3U, v[0], v[1], v[2], s[0], s[1], s[2])
UU_FN(B4U, v[0], v[1], v[2], v[3], s[0], s[1], s[2], s[3])
UU_FN(B5U, v[0], v[1], v[2], v[3], v[4], s[0], s[1], s[2], s[3], s[4])
UU_FN(P3U, mk2(0, v[0], v[1]), mk2(1, v[2], v[3]), mk2(2, v[4], v[5]), mk2(3, s[0], s[1]), mk2(4, s[2], s[3]),
       mk2(5, s[4], s[5]))
UU_FN(B4PU, v[0], v[1], v[2], v[3], mk2(0, v[4], v[5]), s[0], s[1], s[2], s[3], mk2(1, s[4], s[5]))
UU_FN(C2U, v[0], v[1], s[0], s[1])
UU_FN(QBU, mk2(0, v[0], v[1]), v[2], mk2(1, s[0], s[1]), s[2])

#define UMETA_B1U 1u
#define UMETA_B2U 2u
#define UMETA_B3U 3u
#define UMETA_B4U 4u
#define UMETA_B5U 5u
#define UMETA_P3U 6u
#define UMETA_B4PU 6u
#define UMETA_C2U 2u
#define UMETA_QBU 3u
static const urow_t UROWS[] = {
#define UDF_U(shape, fn, id, args, help) \
    {#fn, "xll_" #fn "_u", "OUTDOORSOUND." #id "_U", uu_##shape, TYPE_##shape, UMETA_##shape},
#include "udf_u_list.h"
#undef UDF_U
};
#define UROW_COUNT (sizeof UROWS / sizeof UROWS[0])

static size_t u_numbers(const char *text, double *out, size_t cap)
{
    size_t n = 0;
    const char *p = text;
    while (n < cap && *p != '\0') {
        char *end = NULL;
        out[n++] = strtod(p, &end);
        if (end == p) { return SIZE_MAX; }
        p = (*end == ',') ? end + 1 : end;
    }
    return n;
}

static const urow_t *u_find(const char *name, size_t length)
{
    size_t i;
    for (i = 0; i < UROW_COUNT; i++) {
        if (strlen(UROWS[i].name) == length && strncmp(UROWS[i].name, name, length) == 0) { return &UROWS[i]; }
    }
    return NULL;
}

/* Cell `column` of row `part` of a result; NULL when the result is not a matrix of 3 columns. */
static const XLOPER12 *u_cell(const XLOPER12 *res, size_t part, size_t column)
{
    if (res == NULL || res->xltype != xltypeMulti || res->val.array.columns != 3 || res->val.array.values == NULL ||
        (size_t)res->val.array.rows <= part) {
        return NULL;
    }
    return &res->val.array.values[part * 3u + column];
}

/* The value of the plain function: the number, or the part of a row. */
static int u_plain(HMODULE lib, const urow_t *row, const double *v, size_t part, double *out)
{
    const row_t *plain = docs_find(row->name);
    FARPROC proc = plain == NULL ? NULL : GetProcAddress(lib, plain->proc);
    const XLOPER12 *res = proc == NULL ? NULL : plain->uc(proc, v, row->count);
    if (res == NULL) { return 0; }
    if (res->xltype == xltypeNum) { *out = res->val.num; return part == 0u; }
    if (res->xltype == xltypeMulti && res->val.array.columns == 2 && part < 2u) {
        *out = res->val.array.values[part].val.num;
        return 1;
    }
    return 0;
}

static int u_reference_line(HMODULE lib, char *line, unsigned long *checked)
{
    char *col[6] = {NULL};
    double v[U_REF_CAP];
    double s[U_REF_CAP];
    double want;
    double plain = 0.0;
    size_t n = 0;
    size_t m;
    size_t i = 0;
    size_t length;
    size_t part;
    const urow_t *row;
    const XLOPER12 *value;
    const XLOPER12 *spread;
    char *p = line;
    while (i < 5u && p != NULL) {
        col[i++] = p;
        p = strchr(p, '\t');
        if (p != NULL) { *p++ = '\0'; }
    }
    if (i != 5u) { return 1; }
    length = strcspn(col[0], ".");
    part = strcmp(col[0] + length, ".im") == 0 ? 1u : 0u;
    row = u_find(col[0], length);
    n = u_numbers(col[1], v, U_REF_CAP);
    m = u_numbers(col[2], s, U_REF_CAP);
    want = strtod(col[4], NULL);
    if (row == NULL || n != row->count || m != n) { return 1; }
    {
        FARPROC proc = GetProcAddress(lib, row->proc);
        const XLOPER12 *res;
        if (proc == NULL) { return 1; }
        if (!u_plain(lib, row, v, part, &plain)) { return 1; }
        res = row->call(proc, v, s);
        value = u_cell(res, part, 0u);
        spread = u_cell(res, part, 1u);
    }
    if (value == NULL || spread == NULL || value->xltype != xltypeNum || spread->xltype != xltypeNum) { return 1; }
    if (replay_bits(value->val.num) != replay_bits(plain)) { return 1; }
    {
        double diff = spread->val.num - want;
        double bound = 1e-9 * (want < 0.0 ? -want : want) + 1e-15;
        if ((diff < 0.0 ? -diff : diff) > bound) { return 1; }
    }
    (*checked)++;
    return 0;
}

static int u_reference_run(HMODULE lib, const char *path)
{
    static char line[U_LINE_CAP];
    FILE *file = fopen(path, "r");
    unsigned long checked = 0;
    int failures = 0;
    if (file == NULL) {
        (void)fprintf(stderr, "FAIL: cannot open %s\n", path);
        return 1;
    }
    while (fgets(line, (int)sizeof line, file) != NULL) {
        line[strcspn(line, "\r\n") % sizeof line] = '\0';
        if (line[0] == '#' || line[0] == '\0') { continue; }
        if (u_reference_line(lib, line, &checked) != 0) {
            (void)fprintf(stderr, "FAIL: reference row differs: %.60s\n", line);
            failures++;
        }
    }
    (void)fclose(file);
    (void)printf("uncertain reference: %lu rows agree with the table, %d failures\n", checked, failures);
    return failures + (checked == 74ul ? 0 : 1);
}

static int u_is_num(const XLOPER12 *cell) { return cell != NULL && cell->xltype == xltypeNum; }

static int u_is_str(const XLOPER12 *cell, int want_empty)
{
    if (cell == NULL || cell->xltype != xltypeStr) { return 0; }
    return (cell->val.str[0] == 0) == (want_empty != 0);
}

static int u_is_num_error(const XLOPER12 *res)
{
    return res != NULL && res->xltype == xltypeErr && res->val.err == xlerrNum;
}

static int u_is_complex_shape(const XLOPER12 *res)
{
    return res != NULL && res->xltype == xltypeMulti && res->val.array.rows == 2 && res->val.array.columns == 3;
}

/* Counts one failed check. */
static int u_expect(int ok, const char *what, const char *name)
{
    if (ok) { return 0; }
    fail(what, name);
    return 1;
}

/* A standard deviation of 0 is an exact input: std_dev 0 and an empty note. */
static int u_exact_check(HMODULE lib, const urow_t *row)
{
    double v[2] = {0.5, 0.25};
    double none[2] = {0.0, 0.0};
    FARPROC proc = GetProcAddress(lib, row->proc);
    const XLOPER12 *res = proc == NULL ? NULL : row->call(proc, v, none);
    const XLOPER12 *sd = u_cell(res, 0u, 1u);
    int failures = u_expect(u_is_num(sd) && replay_bits(sd->val.num) == replay_bits(0.0),
                            "exact input does not give std_dev 0", row->excel);
    failures += u_expect(u_is_str(u_cell(res, 0u, 2u), 1), "note of an exact input is not empty", row->excel);
    return failures;
}

/* near_limit: 1 K with 0.6 K leaves the range; bad std_dev and bad value are #NUM!. */
static int u_limit_check(HMODULE lib, const urow_t *row)
{
    double v1[1] = {1.0};
    double s1[1] = {0.6};
    FARPROC proc = GetProcAddress(lib, row->proc);
    const XLOPER12 *res = proc == NULL ? NULL : row->call(proc, v1, s1);
    int failures = u_expect(u_is_num(u_cell(res, 0u, 0u)), "near_limit call gave no value", row->excel);
    failures += u_expect(u_is_str(u_cell(res, 0u, 2u), 0), "near_limit call gave no note", row->excel);
    s1[0] = -1.0;
    v1[0] = 293.15;
    res = proc == NULL ? NULL : row->call(proc, v1, s1);
    failures += u_expect(u_is_num_error(res), "negative std_dev is not #NUM!", row->excel);
    s1[0] = 0.0;
    v1[0] = -5.0;
    res = proc == NULL ? NULL : row->call(proc, v1, s1);
    failures += u_expect(u_is_num_error(res), "value out of range is not #NUM!", row->excel);
    return failures;
}

/* Seam case: kurze_anderson_attenuation at the corner N = 0 (docs/uncertainty-scope.md, not a jump). The value has
 * the bits of the plain call and the std_dev is a finite number that is not negative. */
static int u_seam_check(HMODULE lib, const urow_t *row)
{
    double v[1] = {0.0};
    double s[1] = {0.1};
    double plain = 0.0;
    FARPROC proc = GetProcAddress(lib, row->proc);
    const XLOPER12 *res = proc == NULL ? NULL : row->call(proc, v, s);
    const XLOPER12 *value = u_cell(res, 0u, 0u);
    const XLOPER12 *spread = u_cell(res, 0u, 1u);
    int failures = u_expect(u_plain(lib, row, v, 0u, &plain), "seam: plain call failed", row->excel);
    failures += u_expect(u_is_num(value) && replay_bits(value->val.num) == replay_bits(plain),
                         "seam: value differs from the plain bits", row->excel);
    failures += u_expect(u_is_num(spread) && spread->val.num >= 0.0 && spread->val.num < 1e300,
                         "seam: std_dev is not a finite number >= 0", row->excel);
    return failures;
}

/* Registration, the empty standard deviation, notes and errors of single calls. */
static int u_call_checks(HMODULE lib)
{
    const urow_t *fresnel = u_find("fresnel_number", strlen("fresnel_number"));
    const urow_t *sat = u_find("saturation_pressure_ratio", strlen("saturation_pressure_ratio"));
    const urow_t *delany = u_find("delany_bazley_impedance", strlen("delany_bazley_impedance"));
    double dv[2] = {1000.0, 1000000.0};
    double ds[2] = {10.0, 10000.0};
    FARPROC proc;
    int failures;
    if (fresnel == NULL || sat == NULL || delany == NULL) { return 1; }
    failures = u_exact_check(lib, fresnel) + u_limit_check(lib, sat);
    {
        const urow_t *kurze = u_find("kurze_anderson_attenuation", strlen("kurze_anderson_attenuation"));
        failures += kurze == NULL ? 1 : u_seam_check(lib, kurze);
    }
    /* A complex result has two rows. */
    proc = GetProcAddress(lib, delany->proc);
    failures += u_expect(proc != NULL && u_is_complex_shape(delany->call(proc, dv, ds)),
                         "complex result is not two rows of three cells", delany->excel);
    return failures;
}

static int u_registration_run(HMODULE lib, const char *docs_path)
{
    static char text[DOC_CAP];
    FILE *file = fopen(docs_path, "rb");
    size_t size = 0;
    size_t i;
    int failures = 0;
    for (i = 0; i < UROW_COUNT; i++) {
        check_registered(UROWS[i].proc, UROWS[i].type, UROWS[i].excel);
        if (GetProcAddress(lib, UROWS[i].proc) == NULL) { fail("export missing", UROWS[i].proc); }
    }
    if (file == NULL) {
        (void)fprintf(stderr, "DOC: cannot open %s\n", docs_path);
        return failures + 1;
    }
    size = fread(text, 1u, DOC_CAP - 1u, file);
    (void)fclose(file);
    text[size] = '\0';
    for (i = 0; i < UROW_COUNT; i++) {
        if (strstr(text, UROWS[i].excel) == NULL) {
            (void)fprintf(stderr, "DOC: %s does not name %s\n", docs_path, UROWS[i].excel);
            failures++;
        }
    }
    (void)printf("uncertain: %lu UDFs registered and named in the document, %d failures\n", (unsigned long)UROW_COUNT, failures);
    return failures;
}
