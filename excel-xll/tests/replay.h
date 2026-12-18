/* Replay of the fixture results through the UDFs. Included by harness.c, so it is one unit with it.
 * A row of ROWS has the same position as the function number of the results file. */
#include <limits.h>
#include <stdlib.h>
#define CELL_CAP 64u
#define LINE_CAP 4096u
#define REPLAY_SHOW 10u
#define STATUS_KIND_MASK 255
#define A_WEIGHTED_NUMBER 11u
typedef int32_t (*cc_t)(const double *, size_t, double *, rm_outdoorsound_error_detail *);
typedef XLOPER12 *(*uc_t)(FARPROC, const double *, size_t);
typedef struct {
    const char *name, *proc, *excel;
    cc_t cc;
    uc_t uc;
    const char *type;
    size_t need;
    int variable, parts;
} row_t;
typedef struct {
    unsigned long skipped_empty, replayed, skipped_f32, unregistered, differences, records;
} counts_t;
static XLOPER12 g_ops[3];
static XLOPER12 g_cells[3][CELL_CAP];
static XLOPER12 *mk(size_t slot, const double *v, size_t len)
{
    size_t count = len < CELL_CAP ? len : CELL_CAP;
    XLOPER12 *op = &g_ops[slot];
    memset(g_cells[slot], 0, sizeof g_cells[slot]);
    for (size_t i = 0; i < count; i++) {
        g_cells[slot][i].val.num = v[i];
        g_cells[slot][i].xltype = xltypeNum;
    }
    memset(op, 0, sizeof *op);
    op->val.array.values = g_cells[slot];
    op->val.array.rows = 1;
    op->val.array.columns = (int)count;
    op->xltype = xltypeMulti;
    return op;
}
static XLOPER12 *uc_B1(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0]);
}
static XLOPER12 *uc_B2(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1]);
}
static XLOPER12 *uc_B3(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double, double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1], a[2]);
}
static XLOPER12 *uc_B4(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double, double, double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1], a[2], a[3]);
}
static XLOPER12 *uc_B5(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double, double, double, double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1], a[2], a[3], a[4]);
}
static XLOPER12 *uc_P3(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(XLOPER12 *, XLOPER12 *, XLOPER12 *) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(mk(0, &a[0], 2u), mk(1, &a[2], 2u), mk(2, &a[4], 2u));
}
static XLOPER12 *uc_BBS(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double, XLOPER12 *) = NULL;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1], mk(0, &a[2], n - 2u));
}
static XLOPER12 *uc_W2(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(XLOPER12 *, XLOPER12 *) = NULL;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(mk(0, a, n / 2u), mk(1, &a[n / 2u], n / 2u));
}
static XLOPER12 *uc_B4P(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(double, double, double, double, XLOPER12 *) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(a[0], a[1], a[2], a[3], mk(0, &a[4], 2u));
}
static XLOPER12 *uc_C2(FARPROC p, const double *a, size_t n) { return uc_B2(p, a, n); }
static XLOPER12 *uc_QB(FARPROC p, const double *a, size_t n)
{
    XLOPER12 *(*f)(XLOPER12 *, double) = NULL;
    (void)n;
    memcpy((void *)&f, (const void *)&p, sizeof f);
    return f(mk(0, &a[0], 2u), a[2]);
}
#define RD_NUM(fn, cargs) \
    static int32_t cc_##fn(const double *a, size_t n, double *o, rm_outdoorsound_error_detail *d) \
    { \
        (void)a; (void)n; \
        return rm_outdoorsound_##fn cargs; \
    }
#define RD_CPLX(fn, cargs) \
    static int32_t cc_##fn(const double *a, size_t n, double *o, rm_outdoorsound_error_detail *d) \
    { \
        rm_outdoorsound_complex c = {0.0, 0.0}; \
        int32_t status = rm_outdoorsound_##fn cargs; \
        (void)n; \
        o[0] = c.re; \
        o[1] = c.im; \
        return status; \
    }
#define A1 a[0]
#define A2 A1, a[1]
#define A3 A2, a[2]
#define A4 A3, a[3]
#define A5 A4, a[4]
#define RD_B1(fn) RD_NUM(fn, (A1, o, d))
#define RD_B2(fn) RD_NUM(fn, (A2, o, d))
#define RD_B3(fn) RD_NUM(fn, (A3, o, d))
#define RD_B4(fn) RD_NUM(fn, (A4, o, d))
#define RD_B5(fn) RD_NUM(fn, (A5, o, d))
#define RD_P3(fn) RD_NUM(fn, (&a[0], &a[2], &a[4], o, d))
#define RD_BBS(fn) RD_NUM(fn, (a[0], a[1], &a[2], n - 2u, o, d))
#define RD_W2(fn) RD_NUM(fn, (a, n / 2u, &a[n / 2u], n / 2u, o, d))
#define RD_B4P(fn) RD_NUM(fn, (a[0], a[1], a[2], a[3], &a[4], o, d))
#define RD_C2(fn) RD_CPLX(fn, (a[0], a[1], &c, d))
#define RD_QB(fn) RD_CPLX(fn, (&a[0], a[2], &c, d))
#define META_B1 "QB$", 1u, 0, 1
#define META_B2 "QBB$", 2u, 0, 1
#define META_B3 "QBBB$", 3u, 0, 1
#define META_B4 "QBBBB$", 4u, 0, 1
#define META_B5 "QBBBBB$", 5u, 0, 1
#define META_P3 "QQQQ$", 6u, 0, 1
#define META_BBS "QBBQ$", 2u, 1, 1
#define META_W2 "QQQ$", 0u, 1, 1
#define META_B4P "QBBBBQ$", 6u, 0, 1
#define META_C2 "QBB$", 2u, 0, 2
#define META_QB "QQB$", 3u, 0, 2
#define UDF_X(shape, fn, id, args, help) RD_##shape(fn)
#include "udf_list.h"
#undef UDF_X
static const row_t ROWS[] = {
#define UDF_X(shape, fn, id, args, help) \
    {#fn, "xll_" #fn, "OUTDOORSOUND." #id, cc_##fn, uc_##shape, META_##shape},
#include "udf_list.h"
#undef UDF_X
};
#define ROW_COUNT (sizeof ROWS / sizeof ROWS[0])
static unsigned long g_hits[ROW_COUNT];
static uint64_t replay_bits(double v) { uint64_t b = 0; memcpy(&b, &v, sizeof b); return b; }
#define bits_match(cell, expected) ((cell)->xltype == xltypeNum && replay_bits((cell)->val.num) == replay_bits(expected))
static const char *check_result(const XLOPER12 *got, int32_t status, double expected, size_t part)
{
    if (got == NULL) { return "no result"; }
    if (status != 0) {
        int kind = status & STATUS_KIND_MASK;
        int want = (kind == 1 || kind == 2) ? xlerrNum : xlerrValue;
        return (got->xltype == xltypeErr && got->val.err == want) ? NULL : "expected the mapped error";
    }
    if (got->xltype == xltypeMulti && got->val.array.columns == 2 && got->val.array.rows == 1 &&
        got->val.array.values != NULL && part < 2u) {
        got = &got->val.array.values[part];
    } else if (part != 0u) { return "expected a number"; }
    return bits_match(got, expected) ? NULL : "bits differ";
}
static size_t split_tabs(char *line, char **col, size_t cap)
{
    size_t n = 0;
    for (char *p = line; n < cap && p != NULL; p = (p != NULL) ? p + 1 : NULL) {
        col[n++] = p;
        p = strchr(p, '\t');
        if (p != NULL) { *p = '\0'; }
    }
    return n;
}
static size_t parse_bits(const char *text, double *out, size_t cap)
{
    size_t n = 0;
    const char *p = text;
    if (strcmp(text, "-") == 0) { return 0; }
    while (*p != '\0') {
        char *end = NULL;
        uint64_t v = strtoull(p, &end, 16);
        if (n >= cap || end == p || (end - p) != 16 || (*end != ';' && *end != '\0')) { return SIZE_MAX; }
        memcpy(&out[n++], &v, sizeof v);
        p = (*end == ';') ? end + 1 : end;
    }
    return n;
}
static const char EMPTY_SLICE[] = "empty slice";
static const char *replay_row(HMODULE lib, const row_t *row, size_t index, char **col)
{
    double a[CELL_CAP];
    double r[CELL_CAP];
    size_t n = parse_bits(col[4], a, CELL_CAP);
    size_t m = parse_bits(col[5], r, CELL_CAP);
    size_t part = strstr(col[3], ":im") != NULL ? 1u : 0u;
    int32_t status = (int32_t)strtol(col[6], NULL, 10);
    FARPROC proc = GetProcAddress(lib, row->proc);
    if (n == SIZE_MAX || m == SIZE_MAX) { return "unreadable numbers"; }
    if (index == A_WEIGHTED_NUMBER && n > 0u) {
        /* a_weighted_level: the first number is the band count, the UDF takes the slices only. */
        memmove(a, &a[1], (n - 1u) * sizeof a[0]);
        n--;
    }
    if ((row->variable && n < row->need) || (!row->variable && n != row->need)) {
        return "wrong argument count";
    }
    if (row->variable && n == row->need) { return EMPTY_SLICE; }
    return proc == NULL ? "export missing" : check_result(row->uc(proc, a, n), status, (status == 0 && m > part) ? r[part] : 0.0, part);
}
static void replay_line(HMODULE lib, char **col, counts_t *counts)
{
    size_t index;
    const char *why;
    counts->records++;
    if (strcmp(col[1], "f64") != 0) { counts->skipped_f32++; return; }
    index = (size_t)strtoul(col[2], NULL, 10);
    if (index >= ROW_COUNT) { counts->unregistered++; return; }
    why = replay_row(lib, &ROWS[index], index, col);
    counts->replayed += (why != EMPTY_SLICE);
    g_hits[index] += (why == NULL && strcmp(col[6], "0") == 0);
    counts->skipped_empty += (why == EMPTY_SLICE);
    if (why != NULL && why != EMPTY_SLICE) {
        counts->differences++;
        if (counts->differences <= REPLAY_SHOW) { (void)fprintf(stderr, "DIFF: %s %s: %s\n", ROWS[index].name, col[3], why); }
    }
}
static int replay_run(HMODULE lib, const char *path)
{
    static char line[LINE_CAP];
    FILE *file = fopen(path, "r");
    counts_t counts = {0, 0, 0, 0, 0, 0};
    unsigned long declared = ULONG_MAX;
    char *col[9];
    if (file == NULL) {
        (void)fprintf(stderr, "FAIL: cannot open the results file: %s\n", path);
        return -1;
    }
    while (fgets(line, (int)sizeof line, file) != NULL) {
        line[strcspn(line, "\r\n") % sizeof line] = '\0';
        if (strncmp(line, "END ", 4) == 0) {
            declared = strtoul(&line[4], NULL, 10);
        } else if (split_tabs(line, col, 9u) == 8u && strcmp(col[0], "R") == 0) {
            replay_line(lib, col, &counts);
        } else {
            (void)fprintf(stderr, "FAIL: bad line in the results file\n");
            counts.differences++;
        }
    }
    (void)fclose(file);
    (void)printf("replay: %lu lines replayed, %lu f32 lines skipped, %lu lines of unregistered functions, %lu empty-slice lines skipped, %lu differences\n",
                 counts.replayed, counts.skipped_f32, counts.unregistered, counts.skipped_empty, counts.differences);
    if (declared != counts.records) {
        (void)fprintf(stderr, "FAIL: the END line is missing or its count differs\n");
        return -1;
    }
    return (int)counts.differences;
}
