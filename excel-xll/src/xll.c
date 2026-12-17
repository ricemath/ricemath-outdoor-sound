/* Excel add-in (XLL) over the static library of capi/. 64-bit Windows only. */
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <windows.h>

#include "ricemath_outdoorsound.h"
#include "xll_abi.h"

#define XLL_EXPORT __declspec(dllexport)
#define XLL_CATEGORY "ricemath outdoorsound"
#define STR_CAP 256u
#define REG_ARGS 10u
#define STATUS_INVALID_INPUT 1
#define STATUS_NO_VALUE 2

typedef int(__stdcall *callback12_t)(int, int, XLOPER12 **, XLOPER12 *);

static _Thread_local XLOPER12 g_result;

static int excel12v(int xlfn, XLOPER12 *result, int count, XLOPER12 **args)
{
    static callback12_t callback;
    if (callback == NULL) {
        FARPROC found = GetProcAddress(GetModuleHandleW(NULL), "MdCallBack12");
        if (found == NULL) {
            return xlretFailed;
        }
        memcpy((void *)&callback, (const void *)&found, sizeof callback);
    }
    return callback(xlfn, count, args, result);
}

int Excel12v(int xlfn, XLOPER12 *result, int count, XLOPER12 **args)
{
    return excel12v(xlfn, result, count, args);
}

/* Fill a length-prefixed wide string; the text is cut at the buffer size. */
static void set_text(XLOPER12 *op, XCHAR *buf, const char *text)
{
    size_t length = 0;
    while (length + 1u < STR_CAP) {
        /* cppcheck-suppress arrayIndexOutOfBoundsCond ; text is a NUL terminated literal, the loop stops at its end */
        char c = text[length];
        if (c == '\0') {
            break;
        }
        buf[length + 1u] = (XCHAR)(unsigned char)c;
        length++;
    }
    buf[0] = (XCHAR)length;
    memset(op, 0, sizeof *op);
    op->val.str = buf;
    op->xltype = xltypeStr;
}

static void set_kind(XLOPER12 *op, uint32_t kind)
{
    memset(op, 0, sizeof *op);
    op->xltype = kind;
}

static void release(XLOPER12 *op)
{
    XLOPER12 *list[1];
    list[0] = op;
    (void)excel12v(xlFree, NULL, 1, list);
}

static XLOPER12 *finish(int32_t status, double value)
{
    memset(&g_result, 0, sizeof g_result);
    if (status == 0) {
        g_result.val.num = value;
        g_result.xltype = xltypeNum;
    } else {
        int code = status & 255;
        g_result.val.err = (code == STATUS_INVALID_INPUT || code == STATUS_NO_VALUE) ? xlerrNum : xlerrValue;
        g_result.xltype = xltypeErr;
    }
    return &g_result;
}

#define SLICE_CAP 64u

static XLOPER12 *fail_value(void)
{
    memset(&g_result, 0, sizeof g_result);
    g_result.val.err = xlerrValue;
    g_result.xltype = xltypeErr;
    return &g_result;
}

/* Read a slice (after xlCoerce an xltypeMulti, row by row) into numbers. exact 0 accepts any length up to cap. */
static int read_slice(XLOPER12 *in, double *buf, size_t exact, size_t *len)
{
    XLOPER12 coerced;
    XLOPER12 target;
    XLOPER12 *list[2];
    const XLOPER12 *multi = in;
    int owned = 0;
    int ok = 0;
    size_t count = 0;
    size_t i;
    if (in == NULL) {
        return 0;
    }
    if ((in->xltype & 0x0fffu) != xltypeMulti) {
        set_kind(&coerced, xltypeNil);
        set_kind(&target, xltypeInt);
        target.val.w = (int)xltypeMulti;
        list[0] = in;
        list[1] = &target;
        if (excel12v(xlCoerce, &coerced, 2, list) != xlretSuccess) {
            return 0;
        }
        owned = 1;
        multi = &coerced;
    }
    if ((multi->xltype & 0x0fffu) == xltypeMulti && multi->val.array.values != NULL && multi->val.array.rows > 0 &&
        multi->val.array.columns > 0) {
        count = (size_t)multi->val.array.rows * (size_t)multi->val.array.columns;
        ok = count <= SLICE_CAP && (exact == 0u || count == exact);
        for (i = 0; ok && i < count; i++) {
            const XLOPER12 *cell = &multi->val.array.values[i];
            if ((cell->xltype & 0x0fffu) == xltypeNum) {
                buf[i] = cell->val.num;
            } else {
                ok = 0;
            }
        }
    }
    if (owned) {
        release(&coerced);
    }
    *len = count;
    return ok;
}

static XLOPER12 *finish_complex(int32_t status, double re, double im)
{
    static _Thread_local XLOPER12 cells[2];
    XLOPER12 *result = finish(status, re);
    if (status == 0) {
        memset(cells, 0, sizeof cells);
        cells[0].val.num = re;
        cells[0].xltype = xltypeNum;
        cells[1].val.num = im;
        cells[1].xltype = xltypeNum;
        result->val.array.values = cells;
        result->val.array.rows = 1;
        result->val.array.columns = 2;
        result->xltype = xltypeMulti;
    }
    return result;
}

#define DEF_NUM(fn, proto, cargs, ...) \
    XLL_EXPORT XLOPER12 *xll_##fn proto; \
    XLL_EXPORT XLOPER12 *xll_##fn proto \
    { \
        double out = 0.0; \
        rm_outdoorsound_error_detail detail = {0}; \
        size_t l0 = 0; \
        size_t l1 = 0; \
        __VA_ARGS__ \
        int32_t status = rm_outdoorsound_##fn cargs; \
        return finish(status, out); \
    }
#define DEF_CPLX(fn, proto, cargs, ...) \
    XLL_EXPORT XLOPER12 *xll_##fn proto; \
    XLL_EXPORT XLOPER12 *xll_##fn proto \
    { \
        rm_outdoorsound_complex out = {0.0, 0.0}; \
        rm_outdoorsound_error_detail detail = {0}; \
        size_t l0 = 0; \
        __VA_ARGS__ \
        int32_t status = rm_outdoorsound_##fn cargs; \
        return finish_complex(status, out.re, out.im); \
    }
#define DEF_B1(fn) DEF_NUM(fn, (double a), (a, &out, &detail), (void)l0; (void)l1;)
#define DEF_B2(fn) DEF_NUM(fn, (double a, double b), (a, b, &out, &detail), (void)l0; (void)l1;)
#define DEF_B3(fn) DEF_NUM(fn, (double a, double b, double c), (a, b, c, &out, &detail), (void)l0; (void)l1;)
#define DEF_B4(fn) \
    DEF_NUM(fn, (double a, double b, double c, double d), (a, b, c, d, &out, &detail), (void)l0; (void)l1;)
#define DEF_B5(fn) \
    DEF_NUM(fn, (double a, double b, double c, double d, double e), (a, b, c, d, e, &out, &detail), (void)l0; \
            (void)l1;)
#define DEF_P3(fn) \
    DEF_NUM(fn, (XLOPER12 * a, XLOPER12 * b, XLOPER12 * c), (s0, s1, s2, &out, &detail), double s0[2] = {0.0}; \
            double s1[2] = {0.0}; double s2[2] = {0.0}; size_t l2 = 0; \
            if (!read_slice(a, s0, 2u, &l0) || !read_slice(b, s1, 2u, &l1) || !read_slice(c, s2, 2u, &l2)) { \
                return fail_value(); \
            })
#define DEF_BBS(fn) \
    DEF_NUM(fn, (double a, double b, XLOPER12 * c), (a, b, s0, l0, &out, &detail), double s0[SLICE_CAP] = {0.0}; \
            (void)l1; if (!read_slice(c, s0, 0u, &l0)) { return fail_value(); })
#define DEF_W2(fn) \
    DEF_NUM(fn, (XLOPER12 * a, XLOPER12 * b), (s0, l0, s1, l1, &out, &detail), double s0[SLICE_CAP] = {0.0}; \
            double s1[SLICE_CAP] = {0.0}; if (!read_slice(a, s0, 0u, &l0) || !read_slice(b, s1, 0u, &l1)) { \
                return fail_value(); \
            })
#define DEF_B4P(fn) \
    DEF_NUM(fn, (double a, double b, double c, double d, XLOPER12 * e), (a, b, c, d, s0, &out, &detail), \
            double s0[2] = {0.0}; (void)l1; if (!read_slice(e, s0, 2u, &l0)) { return fail_value(); })
#define DEF_C2(fn) DEF_CPLX(fn, (double a, double b), (a, b, &out, &detail), (void)l0;)
#define DEF_QB(fn) \
    DEF_CPLX(fn, (XLOPER12 * a, double b), (s0, b, &out, &detail), double s0[2] = {0.0}; \
             if (!read_slice(a, s0, 2u, &l0)) { return fail_value(); })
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

#define UDF_X(shape, fn, id, args, help) DEF_##shape(fn)
#include "udf_list.h"
#undef UDF_X

static int register_one(const XLOPER12 *module, const char *proc, const char *type, const char *name, const char *args,
                        const char *help)
{
    XLOPER12 op[REG_ARGS];
    XLOPER12 *list[REG_ARGS];
    XLOPER12 reply;
    XCHAR buf[6][STR_CAP];
    int rc;
    size_t i;

    op[0] = *module;
    set_text(&op[1], buf[0], proc);
    set_text(&op[2], buf[1], type);
    set_text(&op[3], buf[2], name);
    set_text(&op[4], buf[3], args);
    set_kind(&op[5], xltypeNum);
    op[5].val.num = 1.0;
    set_text(&op[6], buf[4], XLL_CATEGORY);
    set_kind(&op[7], xltypeMissing);
    set_kind(&op[8], xltypeMissing);
    set_text(&op[9], buf[5], help);
    for (i = 0; i < REG_ARGS; i++) {
        list[i] = &op[i];
    }
    set_kind(&reply, xltypeNil);
    rc = excel12v(xlfRegister, &reply, (int)REG_ARGS, list);
    release(&reply);
    return rc == xlretSuccess;
}

XLL_EXPORT int __stdcall xlAutoOpen(void)
{
    XLOPER12 module;
    int ok = 1;
    set_kind(&module, xltypeNil);
    if (excel12v(xlGetName, &module, 0, NULL) != xlretSuccess) {
        return 0;
    }
#define UDF_X(shape, fn, id, args, help) \
    ok &= register_one(&module, "xll_" #fn, TYPE_##shape, "OUTDOORSOUND." #id, args, help);
#include "udf_list.h"
#undef UDF_X
    release(&module);
    return ok;
}

XLL_EXPORT int __stdcall xlAutoClose(void)
{
    return 1;
}

XLL_EXPORT void __stdcall xlAutoFree12(XLOPER12 *px)
{
    /* No result of this add-in sets xlbitDLLFree, so nothing is owned here. */
    (void)px;
}

XLL_EXPORT XLOPER12 *__stdcall xlAddInManagerInfo12(XLOPER12 *action)
{
    static XLOPER12 reply;
    int wanted = 0;
    if (action != NULL && (action->xltype & 0x0fffu) == xltypeNum) {
        wanted = action->val.num == 1.0;
    } else if (action != NULL && (action->xltype & 0x0fffu) == xltypeInt) {
        wanted = action->val.w == 1;
    }
    if (wanted) {
        static XCHAR title[STR_CAP];
        set_text(&reply, title, "ricemath outdoorsound");
    } else {
        set_kind(&reply, xltypeErr);
        reply.val.err = xlerrValue;
    }
    return &reply;
}
