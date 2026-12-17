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

typedef XLOPER12 *(*udf1_t)(double);
typedef XLOPER12 *(*udf2_t)(double, double);
typedef XLOPER12 *(*udf3_t)(double, double, double);
typedef int32_t (*c1_t)(double, double *, rm_outdoorsound_error_detail *);
typedef int32_t (*c2_t)(double, double, double *, rm_outdoorsound_error_detail *);
typedef int32_t (*c3_t)(double, double, double, double *, rm_outdoorsound_error_detail *);

static const double VALID[3] = {50.0, 293.15, 101325.0};
static const double VALID2[2] = {1.0, 101325.0};
static const double VALID1[1] = {293.15};

static uint64_t bits_of(double v)
{
    uint64_t b = 0;
    memcpy(&b, &v, sizeof b);
    return b;
}

static void check_value(const char *name, const XLOPER12 *got, int32_t status, double expected)
{
    if (status != 0) {
        fail("valid input rejected by the C library", name);
    } else if (got == NULL || got->xltype != xltypeNum || bits_of(got->val.num) != bits_of(expected)) {
        fail("value differs from the C library", name);
    }
}

static void check_error(const char *name, const XLOPER12 *got, int32_t status)
{
    if (status == 0) {
        fail("invalid input accepted by the C library", name);
    } else if (got == NULL || got->xltype != xltypeErr || got->val.err != xlerrNum) {
        fail("expected #NUM!", name);
    }
}

static int check_B1(const char *name, FARPROC proc, c1_t cfn)
{
    udf1_t udf = NULL;
    double out = 0.0;
    rm_outdoorsound_error_detail detail = {0};
    int32_t status = cfn(VALID1[0], &out, &detail);
    memcpy((void *)&udf, (const void *)&proc, sizeof udf);
    check_value(name, udf(VALID1[0]), status, out);
    status = cfn(-1.0, &out, &detail);
    check_error(name, udf(-1.0), status);
    return 1;
}

static int check_B2(const char *name, FARPROC proc, c2_t cfn)
{
    udf2_t udf = NULL;
    double out = 0.0;
    rm_outdoorsound_error_detail detail = {0};
    int32_t status = cfn(VALID2[0], VALID2[1], &out, &detail);
    memcpy((void *)&udf, (const void *)&proc, sizeof udf);
    check_value(name, udf(VALID2[0], VALID2[1]), status, out);
    status = cfn(-1.0, -1.0, &out, &detail);
    check_error(name, udf(-1.0, -1.0), status);
    return 1;
}

static int check_B3(const char *name, FARPROC proc, c3_t cfn)
{
    udf3_t udf = NULL;
    double out = 0.0;
    rm_outdoorsound_error_detail detail = {0};
    int32_t status = cfn(VALID[0], VALID[1], VALID[2], &out, &detail);
    memcpy((void *)&udf, (const void *)&proc, sizeof udf);
    check_value(name, udf(VALID[0], VALID[1], VALID[2]), status, out);
    status = cfn(-1.0, -1.0, -1.0, &out, &detail);
    check_error(name, udf(-1.0, -1.0, -1.0), status);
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
#define UDF_X(shape, fn, id, args, help) \
    check_registered("xll_" #fn, TYPE_##shape, "OUTDOORSOUND." #id); \
    found = GetProcAddress(lib, "xll_" #fn); \
    if (found == NULL) { \
        fail("export missing", "xll_" #fn); \
    } else { \
        checked += (size_t)check_##shape(#fn, found, rm_outdoorsound_##fn); \
    }
#include "udf_list.h"
#undef UDF_X
    (void)printf("harness: %lu rows registered, %lu UDFs checked, %d failures\n", (unsigned long)g_reg_count,
                 (unsigned long)checked, g_failures);
    return g_failures == 0 ? 0 : 1;
}
