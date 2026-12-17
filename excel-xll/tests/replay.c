/* Replay of the fixture results through the UDFs. Included by harness.c, so it is one unit with it.
 * A row of ROWS has the same position as the function number of the results file. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>

#include "ricemath_outdoorsound.h"
#include "xll_abi.h"

#define CELL_CAP 64u
#define LINE_CAP 4096u
#define REPLAY_SHOW 10u
#define STATUS_KIND_MASK 255
#define A_WEIGHTED_NUMBER 11u

typedef int32_t (*cc_t)(const double *, size_t, double *, rm_outdoorsound_error_detail *);
typedef XLOPER12 *(*uc_t)(FARPROC, const double *, size_t);

typedef struct {
    const char *name;
    const char *proc;
    const char *type;
    const char *excel;
    cc_t cc;
    uc_t uc;
    size_t need;
    int variable;
    int parts;
} row_t;

typedef struct {
    unsigned long skipped_empty;
    unsigned long replayed;
    unsigned long skipped_f32;
    unsigned long unregistered;
    unsigned long differences;
    unsigned long records;
} counts_t;

static XLOPER12 g_ops[3];
static XLOPER12 g_cells[3][CELL_CAP];

/* A one-row xltypeMulti of the numbers v[0..len), as Excel passes a slice after xlCoerce. */
static XLOPER12 *mk(size_t slot, const double *v, size_t len)
{
    size_t i;
    size_t count = len < CELL_CAP ? len : CELL_CAP;
    memset(g_cells[slot], 0, sizeof g_cells[slot]);
    for (i = 0; i < count; i++) {
        g_cells[slot][i].val.num = v[i];
        g_cells[slot][i].xltype = xltypeNum;
    }
    memset(&g_ops[slot], 0, sizeof g_ops[slot]);
    g_ops[slot].val.array.values = g_cells[slot];
    g_ops[slot].val.array.rows = 1;
    g_ops[slot].val.array.columns = (int)count;
    g_ops[slot].xltype = xltypeMulti;
    return &g_ops[slot];
}

#define RD_NUM(fn, sig, cargs, ...) \
    static int32_t cc_##fn(const double *a, size_t n, double *o, rm_outdoorsound_error_detail *d) \
    { \
        (void)a; \
        (void)n; \
        return rm_outdoorsound_##fn(cargs); \
    } \
    static XLOPER12 *uc_##fn(FARPROC p, const double *a, size_t n) \
    { \
        sig f = NULL; \
        (void)a; \
        (void)n; \
        memcpy((void *)&f, (const void *)&p, sizeof f); \
        return f(__VA_ARGS__); \
    }
/* A complex result: cc returns re and im in o[0] and o[1]. */
#define RD_CPLX(fn, sig, cargs, ...) \
    static int32_t cc_##fn(const double *a, size_t n, double *o, rm_outdoorsound_error_detail *d) \
    { \
        rm_outdoorsound_complex c = {0.0, 0.0}; \
        int32_t status; \
        (void)n; \
        status = rm_outdoorsound_##fn(cargs); \
        o[0] = c.re; \
        o[1] = c.im; \
        return status; \
    } \
    static XLOPER12 *uc_##fn(FARPROC p, const double *a, size_t n) \
    { \
        sig f = NULL; \
        (void)n; \
        memcpy((void *)&f, (const void *)&p, sizeof f); \
        return f(__VA_ARGS__); \
    }

typedef XLOPER12 *(*sig_B1)(double);
typedef XLOPER12 *(*sig_B2)(double, double);
typedef XLOPER12 *(*sig_B3)(double, double, double);
typedef XLOPER12 *(*sig_B4)(double, double, double, double);
typedef XLOPER12 *(*sig_B5)(double, double, double, double, double);
typedef XLOPER12 *(*sig_P3)(XLOPER12 *, XLOPER12 *, XLOPER12 *);
typedef XLOPER12 *(*sig_BBS)(double, double, XLOPER12 *);
typedef XLOPER12 *(*sig_W2)(XLOPER12 *, XLOPER12 *);
typedef XLOPER12 *(*sig_B4P)(double, double, double, double, XLOPER12 *);
typedef XLOPER12 *(*sig_C2)(double, double);
typedef XLOPER12 *(*sig_QB)(XLOPER12 *, double);

#define CA_B1 a[0], o, d
#define CA_B2 a[0], a[1], o, d
#define CA_B3 a[0], a[1], a[2], o, d
#define CA_B4 a[0], a[1], a[2], a[3], o, d
#define CA_B5 a[0], a[1], a[2], a[3], a[4], o, d
#define CA_P3 &a[0], &a[2], &a[4], o, d
#define CA_BBS a[0], a[1], &a[2], n - 2u, o, d
#define CA_W2 a, n / 2u, &a[n / 2u], n / 2u, o, d
#define CA_B4P a[0], a[1], a[2], a[3], &a[4], o, d
#define CA_C2 a[0], a[1], &c, d
#define CA_QB &a[0], a[2], &c, d

#define RD_B1(fn) RD_NUM(fn, sig_B1, CA_B1, a[0])
#define RD_B2(fn) RD_NUM(fn, sig_B2, CA_B2, a[0], a[1])
#define RD_B3(fn) RD_NUM(fn, sig_B3, CA_B3, a[0], a[1], a[2])
#define RD_B4(fn) RD_NUM(fn, sig_B4, CA_B4, a[0], a[1], a[2], a[3])
#define RD_B5(fn) RD_NUM(fn, sig_B5, CA_B5, a[0], a[1], a[2], a[3], a[4])
#define RD_P3(fn) RD_NUM(fn, sig_P3, CA_P3, mk(0, &a[0], 2u), mk(1, &a[2], 2u), mk(2, &a[4], 2u))
#define RD_BBS(fn) RD_NUM(fn, sig_BBS, CA_BBS, a[0], a[1], mk(0, &a[2], n - 2u))
#define RD_W2(fn) RD_NUM(fn, sig_W2, CA_W2, mk(0, a, n / 2u), mk(1, &a[n / 2u], n / 2u))
#define RD_B4P(fn) RD_NUM(fn, sig_B4P, CA_B4P, a[0], a[1], a[2], a[3], mk(0, &a[4], 2u))
#define RD_C2(fn) RD_CPLX(fn, sig_C2, CA_C2, a[0], a[1])
#define RD_QB(fn) RD_CPLX(fn, sig_QB, CA_QB, mk(0, &a[0], 2u), a[2])

#define TYPE_B1 "QB$"
#define TYPE_B2 "QBB$"
#define TYPE_B3 "QBBB$"
#define TYPE_B4 "QBBBB$"
#define TYPE_B5 "QBBBBB$"
#define TYPE_P3 "QQQQ$"
#define TYPE_BBS "QBBQ$"
#define TYPE_W2 "QQQ$"
#define TYPE_B4P "QBBBBQ$"
#define TYPE_C2 "QBB$"
#define TYPE_QB "QQB$"

#define NEED_B1 1u
#define NEED_B2 2u
#define NEED_B3 3u
#define NEED_B4 4u
#define NEED_B5 5u
#define NEED_P3 6u
#define NEED_BBS 2u
#define NEED_W2 0u
#define NEED_B4P 6u
#define NEED_C2 2u
#define NEED_QB 3u
#define VAR_B1 0
#define VAR_B2 0
#define VAR_B3 0
#define VAR_B4 0
#define VAR_B5 0
#define VAR_P3 0
#define VAR_BBS 1
#define VAR_W2 1
#define VAR_B4P 0
#define VAR_C2 0
#define VAR_QB 0
#define PARTS_B1 1
#define PARTS_B2 1
#define PARTS_B3 1
#define PARTS_B4 1
#define PARTS_B5 1
#define PARTS_P3 1
#define PARTS_BBS 1
#define PARTS_W2 1
#define PARTS_B4P 1
#define PARTS_C2 2
#define PARTS_QB 2

#define UDF_X(shape, fn, id, args, help) RD_##shape(fn)
#include "udf_list.h"
#undef UDF_X

static const row_t ROWS[] = {
#define UDF_X(shape, fn, id, args, help) \
    {#fn, "xll_" #fn, TYPE_##shape, "OUTDOORSOUND." #id, cc_##fn, uc_##fn, NEED_##shape, VAR_##shape, PARTS_##shape},
#include "udf_list.h"
#undef UDF_X
};
#define ROW_COUNT (sizeof ROWS / sizeof ROWS[0])

static uint64_t replay_bits(double v)
{
    uint64_t b = 0;
    memcpy(&b, &v, sizeof b);
    return b;
}

static double replay_double(uint64_t b)
{
    double v = 0.0;
    memcpy(&v, &b, sizeof v);
    return v;
}

static int bits_match(const XLOPER12 *cell, double expected)
{
    return cell->xltype == xltypeNum && replay_bits(cell->val.num) == replay_bits(expected);
}

/* The status of the C library gives a number or the mapped error; part picks re (0) or im (1). */
static const char *check_result(const XLOPER12 *got, int32_t status, double expected, size_t part)
{
    if (got == NULL) {
        return "no result";
    }
    if (status != 0) {
        int kind = status & STATUS_KIND_MASK;
        int want = (kind == 1 || kind == 2) ? xlerrNum : xlerrValue;
        return (got->xltype == xltypeErr && got->val.err == want) ? NULL : "expected the mapped error";
    }
    if (got->xltype == xltypeNum && part == 0u) {
        return bits_match(got, expected) ? NULL : "bits differ";
    }
    if (got->xltype == xltypeMulti && got->val.array.columns == 2 && got->val.array.rows == 1 &&
        got->val.array.values != NULL && part < 2u) {
        return bits_match(&got->val.array.values[part], expected) ? NULL : "bits differ";
    }
    return "expected a number";
}

/* Split a line at tabs, in place; returns the column count. */
static size_t split_tabs(char *line, char **col, size_t cap)
{
    size_t n = 0;
    char *p = line;
    while (n < cap) {
        col[n++] = p;
        p = strchr(p, '\t');
        if (p == NULL) {
            break;
        }
        *p++ = '\0';
    }
    return n;
}

/* Parse hex bit fields separated by ';'; a '-' field is none. Returns the count, or SIZE_MAX if bad. */
static size_t parse_bits(const char *text, double *out, size_t cap)
{
    size_t n = 0;
    const char *p = text;
    if (strcmp(text, "-") == 0) {
        return 0;
    }
    while (*p != '\0') {
        char *end = NULL;
        unsigned long long v;
        if (n >= cap) {
            return SIZE_MAX;
        }
        v = strtoull(p, &end, 16);
        if (end == p || (end - p) != 16 || (*end != ';' && *end != '\0')) {
            return SIZE_MAX;
        }
        out[n++] = replay_double((uint64_t)v);
        p = (*end == ';') ? end + 1 : end;
    }
    return n;
}

/* Excel cannot pass an empty range, so a row with an empty slice is counted and not replayed. */
static const char EMPTY_SLICE[] = "empty slice";

/* Run one R line of an f64 row: col are the 8 columns. Returns NULL or the reason of a difference. */
static const char *replay_row(HMODULE lib, const row_t *row, size_t index, char **col)
{
    double a[CELL_CAP];
    double r[CELL_CAP];
    size_t n = parse_bits(col[4], a, CELL_CAP);
    size_t m = parse_bits(col[5], r, CELL_CAP);
    size_t part = strstr(col[3], ":im") != NULL ? 1u : 0u;
    int32_t status = (int32_t)strtol(col[6], NULL, 10);
    FARPROC proc = GetProcAddress(lib, row->proc);
    if (n == SIZE_MAX || m == SIZE_MAX) {
        return "unreadable numbers";
    }
    if (index == A_WEIGHTED_NUMBER && n > 0u) {
        /* a_weighted_level: the first number is the band count, the UDF takes the slices only. */
        memmove(a, &a[1], (n - 1u) * sizeof a[0]);
        n--;
    }
    if ((row->variable && n < row->need) || (!row->variable && n != row->need)) {
        return "wrong argument count";
    }
    if (row->variable && n == row->need) {
        return EMPTY_SLICE;
    }
    if (proc == NULL) {
        return "export missing";
    }
    return check_result(row->uc(proc, a, n), status, (status == 0 && m > part) ? r[part] : 0.0, part);
}

static void replay_line(HMODULE lib, char **col, counts_t *counts)
{
    size_t index;
    const char *why;
    counts->records++;
    if (strcmp(col[1], "f64") != 0) {
        counts->skipped_f32++;
        return;
    }
    index = (size_t)strtoul(col[2], NULL, 10);
    if (index >= ROW_COUNT) {
        counts->unregistered++;
        return;
    }
    counts->replayed++;
    why = replay_row(lib, &ROWS[index], index, col);
    if (why == EMPTY_SLICE) {
        counts->replayed--;
        counts->skipped_empty++;
    } else if (why != NULL) {
        counts->differences++;
        if (counts->differences <= REPLAY_SHOW) {
            (void)fprintf(stderr, "DIFF: %s %s: %s\n", ROWS[index].name, col[3], why);
        }
    }
}

/* Replays every R line of f64; returns the number of differences, or -1 when the file cannot be used. */
static int replay_run(HMODULE lib, const char *path)
{
    static char line[LINE_CAP];
    FILE *file = fopen(path, "r");
    counts_t counts = {0, 0, 0, 0, 0, 0};
    unsigned long declared = 0;
    int ended = 0;
    char *col[9];
    if (file == NULL) {
        (void)fprintf(stderr, "FAIL: cannot open the results file: %s\n", path);
        return -1;
    }
    while (fgets(line, (int)sizeof line, file) != NULL) {
        line[strcspn(line, "\r\n") % sizeof line] = '\0';
        if (strncmp(line, "END ", 4) == 0) {
            declared = strtoul(&line[4], NULL, 10);
            ended = 1;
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
    if (!ended || declared != counts.records) {
        (void)fprintf(stderr, "FAIL: the END line is missing or its count differs\n");
        return -1;
    }
    return (int)counts.differences;
}
