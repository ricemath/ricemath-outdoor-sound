/* Console harness: stands in for Excel (MdCallBack12), loads the XLL, checks registration and the UDFs. */
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <windows.h>

#include "ricemath_outdoorsound.h"
#include "xll_abi.h"

#define MAX_REG 64u
#define TEXT_CAP 256u

typedef struct {
    char proc[TEXT_CAP];
    char type[TEXT_CAP];
    char name[TEXT_CAP];
    char category[TEXT_CAP];
    int args;
} registration;

static registration g_reg[MAX_REG];
static size_t g_reg_count;
static int g_failures;

static void fail(const char *what, const char *name)
{
    (void)fprintf(stderr, "FAIL: %s: %s\n", what, name);
    g_failures++;
}

static void to_text(const XLOPER12 *op, char *out)
{
    size_t length = 0;
    out[0] = '\0';
    if ((op->xltype & 0x0fffu) != xltypeStr || op->val.str == NULL) {
        return;
    }
    while (length < (size_t)op->val.str[0] && length + 1u < TEXT_CAP) {
        out[length] = (char)op->val.str[length + 1u];
        length++;
    }
    out[length] = '\0';
}

static XCHAR g_module_name[16] = {11, 'h', 'a', 'r', 'n', 'e', 's', 's', '.', 'x', 'l', 'l'};

__declspec(dllexport) int __stdcall MdCallBack12(int xlfn, int count, XLOPER12 **args, XLOPER12 *result);
__declspec(dllexport) int __stdcall MdCallBack12(int xlfn, int count, XLOPER12 **args, XLOPER12 *result)
{
    if (xlfn == xlfRegister) {
        if (count < 10 || g_reg_count >= MAX_REG) {
            return xlretInvCount;
        }
        to_text(args[1], g_reg[g_reg_count].proc);
        to_text(args[2], g_reg[g_reg_count].type);
        to_text(args[3], g_reg[g_reg_count].name);
        to_text(args[6], g_reg[g_reg_count].category);
        g_reg[g_reg_count].args = count;
        g_reg_count++;
        if (result != NULL) {
            memset(result, 0, sizeof *result);
            result->val.num = 1.0;
            result->xltype = xltypeNum;
        }
        return xlretSuccess;
    }
    if (xlfn == xlGetName) {
        memset(result, 0, sizeof *result);
        result->val.str = g_module_name;
        result->xltype = xltypeStr;
        return xlretSuccess;
    }
    if (xlfn == xlCoerce) {
        if (count < 1 || result == NULL) {
            return xlretInvCount;
        }
        *result = *args[0];
        return xlretSuccess;
    }
    if (xlfn == xlFree) {
        return xlretSuccess;
    }
    return xlretInvXlfn;
}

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

#include "replay.c"

/* One valid input for each row, in the order of udf_list.h; the invalid input is the same count of -1. */
typedef struct {
    size_t count;
    double v[8];
} sample_t;

static const sample_t VALID[] = {
    {1, {293.15}},
    {3, {50.0, 293.15, 101325.0}},
    {2, {1.0, 101325.0}},
    {3, {50.0, 293.15, 101325.0}},
    {4, {1000.0, 293.15, 50.0, 101325.0}},
    {6, {0.0, 1.0, 5.0, 3.0, 10.0, 1.0}},
    {2, {0.5, 0.1}},
    {5, {0.5, 0.1, 20.0, 3.0, 1.0}},
    {1, {1.0}},
    {5, {90.0, -3.0, 10.0, 2.0, 1.0}},
    {4, {2.0, 2.0, 2.0, 100.0}},
    {4, {60.0, 70.0, -3.0, 1.0}},
    {2, {1.5, 100.0}},
    {3, {2.0, 1.5, 100.0}},
    {3, {2.0, 1.5, 100.0}},
    {6, {2.0, 1.5, 100.0, 18.4, 0.5, 0.1}},
    {2, {1000.0, 20000.0}},
    {3, {10.0, -12.0, 0.5}},
    {3, {340.0, 0.1, 0.1}},
    {4, {340.0, 0.1, 0.1, 100.0}},
    {4, {2.0, 1.5, 340.0, -0.1}},
    {3, {90.0, 2.0, 10.0}},
    {2, {1.0, 10.0}},
    {2, {90.0, 10.0}},
    {4, {90.0, 10.0, -5.0, 5.0}},
};

/* The C exports in scope of the header (no callback): each needs a row. */
static const char *const EXPORTS[] = {
    "saturation_pressure_ratio", "molar_concentration_water_vapour", "relaxation_frequency_oxygen",
    "relaxation_frequency_nitrogen", "attenuation_coefficient", "barrier_path_difference", "fresnel_number",
    "barrier_attenuation", "kurze_anderson_attenuation", "receiver_level", "meteorological_correction",
    "a_weighted_level", "ground_attenuation_alternative", "path_length_difference", "specular_cos_angle",
    "two_ray_excess_attenuation", "delany_bazley_impedance", "plane_wave_reflection_coefficient",
    "ray_radius_of_curvature", "ray_height", "shadow_zone_distance", "point_source_level", "divergence_between",
    "line_source_level", "finite_line_source_level",
};

static void check_exports(void)
{
    size_t i;
    size_t j;
    for (i = 0; i < sizeof EXPORTS / sizeof EXPORTS[0]; i++) {
        int found = 0;
        for (j = 0; j < ROW_COUNT; j++) {
            found |= strcmp(ROWS[j].name, EXPORTS[i]) == 0;
        }
        if (!found) {
            fail("C export without a UDF row", EXPORTS[i]);
        }
    }
}

/* Each UDF gives the C result for one valid input and the same status mapping for an invalid one. */
static size_t check_row(size_t index, FARPROC proc)
{
    const row_t *row = &ROWS[index];
    const sample_t *sample = &VALID[index];
    double out[2] = {0.0, 0.0};
    double bad[8];
    size_t i;
    size_t part;
    rm_outdoorsound_error_detail detail = {0};
    int32_t status = row->cc(sample->v, sample->count, out, &detail);
    if (status != 0) {
        fail("valid input rejected by the C library", row->name);
        return 0;
    }
    for (part = 0; part < (size_t)row->parts; part++) {
        if (check_result(row->uc(proc, sample->v, sample->count), 0, out[part], part) != NULL) {
            fail("value differs from the C library", row->name);
        }
    }
    for (i = 0; i < 8u; i++) {
        bad[i] = -1.0;
    }
    status = row->cc(bad, sample->count, out, &detail);
    if (check_result(row->uc(proc, bad, sample->count), status, out[0], 0u) != NULL) {
        fail("invalid input is not mapped", row->name);
    }
    return 1;
}

static size_t expected_rows(void)
{
    size_t n = 0;
#define UDF_X(shape, fn, id, args, help) n++;
#include "udf_list.h"
#undef UDF_X
    return n;
}

static void check_registered(const char *proc, const char *type, const char *name)
{
    size_t found = 0;
    size_t i;
    for (i = 0; i < g_reg_count; i++) {
        if (strcmp(g_reg[i].name, name) == 0) {
            found++;
            if (strcmp(g_reg[i].proc, proc) != 0 || strcmp(g_reg[i].type, type) != 0 ||
                strcmp(g_reg[i].category, "ricemath outdoorsound") != 0) {
                fail("registration text differs", name);
            }
        }
    }
    if (found != 1u) {
        fail("not registered exactly once", name);
    }
}

int main(int argc, char **argv)
{
    wchar_t path[MAX_PATH];
    HMODULE lib;
    int (*auto_open)(void) = NULL;
    FARPROC found;
    size_t checked = 0;
    size_t row_no = 0;

    if (argc < 2) {
        (void)fprintf(stderr, "usage: harness xll [results.tsv fixtures-dir]\n");
        return 2;
    }
    if (MultiByteToWideChar(CP_ACP, 0, argv[1], -1, path, MAX_PATH) == 0) {
        (void)fprintf(stderr, "bad path\n");
        return 2;
    }
    lib = LoadLibraryW(path);
    if (lib == NULL) {
        (void)fprintf(stderr, "cannot load the XLL, error %lu\n", GetLastError());
        return 1;
    }
    found = GetProcAddress(lib, "xlAutoOpen");
    if (found == NULL) {
        fail("export missing", "xlAutoOpen");
        return 1;
    }
    memcpy((void *)&auto_open, (const void *)&found, sizeof auto_open);
    if (auto_open() != 1) {
        fail("xlAutoOpen did not return 1", "xlAutoOpen");
    }
    if (g_reg_count != expected_rows()) {
        fail("registration count differs", "xlAutoOpen");
    }
    check_exports();
#define UDF_X(shape, fn, id, args, help) \
    check_registered("xll_" #fn, TYPE_##shape, "OUTDOORSOUND." #id); \
    found = GetProcAddress(lib, "xll_" #fn); \
    if (found == NULL) { \
        fail("export missing", "xll_" #fn); \
    } else { \
        checked += check_row(row_no, found); \
    } \
    row_no++;
#include "udf_list.h"
#undef UDF_X
    (void)printf("harness: %lu rows registered, %lu UDFs checked, %d failures\n", (unsigned long)g_reg_count,
                 (unsigned long)checked, g_failures);
    if (argc >= 3) {
        int diffs = replay_run(lib, argv[2]);
        if (diffs != 0) {
            g_failures++;
        }
    }
    return g_failures == 0 ? 0 : 1;
}
