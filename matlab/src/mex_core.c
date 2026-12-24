/* MEX gateway over the C library: one translation unit, dispatch by function name.
 * Copyright (c) 2026 Kevin J. Rice. Licence: MIT. */
#include <stdio.h>
#include <string.h>

#include "mex.h"
#include "ricemath_outdoorsound.h"
#include "ricemath_outdoor_sound_uncertain.h"
#include "ricemath_outdoorsound_mex_table.h"

#define RM_ID_PREFIX "ricemath:outdoorsound:"

/* Raise an error whose identifier ends in the C kind name of the status. */
static void raise_kind(int32_t status, const char *field, const char *reason)
{
    char id[96];
    (void)snprintf(id, sizeof id, RM_ID_PREFIX "%s", rm_outdoorsound_error_kind_name(status));
    if (field[0] != '\0') {
        mexErrMsgIdAndTxt(id, "%s (argument %s)", reason, field);
    }
    mexErrMsgIdAndTxt(id, "%s", reason);
}

static void raise_input(const char *reason)
{
    raise_kind(RM_OUTDOORSOUND_INVALID_INPUT, "", reason);
}

static void raise_detail(int32_t status, const rm_outdoorsound_error_detail *detail)
{
    char field[sizeof detail->field + 1U] = {0};
    char reason[sizeof detail->reason + 1U] = {0};
    (void)memcpy(field, detail->field, sizeof detail->field);
    (void)memcpy(reason, detail->reason, sizeof detail->reason);
    raise_kind(status, field, reason[0] != '\0' ? reason : "the C library rejected the input");
}

/* The error struct of the two-output form; set by call_entry when it does not throw. */
static mxArray *error_out = NULL;

static void add_text(mxArray *s, const char *name, const char *text)
{
    mxAddField(s, name);
    mxSetField(s, 0, name, mxCreateString(text));
}

static void add_number(mxArray *s, const char *name, double v)
{
    mxAddField(s, name);
    mxSetField(s, 0, name, mxCreateDoubleScalar(v));
}

static mxArray *make_error(int32_t status, const rm_outdoorsound_error_detail *detail)
{
    char field[sizeof detail->field + 1U] = {0};
    char reason[sizeof detail->reason + 1U] = {0};
    mxArray *s = mxCreateStructMatrix(1, 1, 0, NULL);
    (void)memcpy(field, detail->field, sizeof detail->field);
    (void)memcpy(reason, detail->reason, sizeof detail->reason);
    add_number(s, "status", (double)status);
    add_text(s, "kind_name", rm_outdoorsound_error_kind_name(status));
    add_text(s, "message", reason[0] != '\0' ? reason : "the C library rejected the input");
    if (field[0] != '\0') {
        add_text(s, "field", field);
    }
    if ((detail->set & RM_OUTDOORSOUND_DETAIL_EXPECTED) != 0U) {
        add_number(s, "expected", (double)detail->expected);
    }
    if ((detail->set & RM_OUTDOORSOUND_DETAIL_FOUND) != 0U) {
        add_number(s, "found", (double)detail->found);
    }
    if ((detail->set & RM_OUTDOORSOUND_DETAIL_INDEX) != 0U) {
        add_number(s, "index", (double)detail->index);
    }
    if ((detail->set & RM_OUTDOORSOUND_DETAIL_EXPECTED_VALUE) != 0U) {
        add_number(s, "expected_value", detail->expected_value);
    }
    if ((detail->set & RM_OUTDOORSOUND_DETAIL_FOUND_VALUE) != 0U) {
        add_number(s, "found_value", detail->found_value);
    }
    return s;
}

static int is_real_array(const mxArray *a)
{
    if (mxIsComplex(a) || mxIsSparse(a)) {
        return 0;
    }
    return mxIsDouble(a) || mxIsSingle(a) || mxIsLogical(a);
}

/* Element k of a real array as double. */
static double value_at(const mxArray *a, mwSize k)
{
    if (mxIsSingle(a)) {
        return (double)((const float *)mxGetData(a))[k];
    }
    if (mxIsLogical(a)) {
        return ((const mxLogical *)mxGetData(a))[k] ? 1.0 : 0.0;
    }
    return ((const double *)mxGetData(a))[k];
}

static void store(mxArray *a, mwSize k, double v)
{
    if (mxIsSingle(a)) {
        ((float *)mxGetData(a))[k] = (float)v;
    } else {
        ((double *)mxGetData(a))[k] = v;
    }
}

static int same_dims(const mxArray *a, const mxArray *b)
{
    mwSize n = mxGetNumberOfDimensions(a);
    if (n != mxGetNumberOfDimensions(b)) {
        return 0;
    }
    return memcmp(mxGetDimensions(a), mxGetDimensions(b), (size_t)n * sizeof(mwSize)) == 0;
}

/* Check the arguments; return the array that gives the result shape, or NULL for a scalar. */
static const mxArray *check_args(const rm_entry *e, const mxArray *const *args, int count)
{
    const mxArray *shape = NULL;
    if (count != (int)strlen(e->kinds)) {
        raise_input("wrong number of input arguments");
    }
    for (int i = 0; i < count; i++) {
        if (!is_real_array(args[i])) {
            raise_input("inputs must be real double, single or logical arrays");
        }
        if (e->kinds[i] == 'v') {
            if (mxGetNumberOfDimensions(args[i]) != 2 ||
                (mxGetM(args[i]) != 1U && mxGetN(args[i]) != 1U && mxGetNumberOfElements(args[i]) != 0U)) {
                raise_input("a slice argument must be a real vector");
            }
        } else if (e->kinds[i] == 'p') {
            if (mxGetNumberOfElements(args[i]) != 2U) {
                raise_input("a point or pair argument needs exactly two elements");
            }
        } else if (mxGetNumberOfElements(args[i]) != 1U) {
            if (shape != NULL && !same_dims(shape, args[i])) {
                raise_input("array inputs must have the same size");
            }
            shape = args[i];
        }
    }
    return shape;
}

static int any_single(const mxArray *const *args, int count)
{
    for (int i = 0; i < count; i++) {
        if (mxIsSingle(args[i])) {
            return 1;
        }
    }
    return 0;
}

static mxArray *make_array(const mxArray *shape, mxClassID cls)
{
    if (shape == NULL) {
        return mxCreateNumericMatrix(1, 1, cls, mxREAL);
    }
    return mxCreateNumericArray(mxGetNumberOfDimensions(shape), mxGetDimensions(shape), cls,
                                mxREAL);
}

/* Fill the shim input slots for element k. */
static void gather(const rm_entry *e, const mxArray *const *args, mwSize k, double *slots)
{
    int slot = 0;
    for (int i = 0; e->kinds[i] != '\0'; i++) {
        if (e->kinds[i] == 'v') {
            continue;
        }
        if (e->kinds[i] == 'p') {
            slots[slot] = value_at(args[i], 0);
            slots[slot + 1] = value_at(args[i], 1);
            slot += 2;
        } else {
            slots[slot] = value_at(args[i], mxGetNumberOfElements(args[i]) == 1U ? 0U : k);
            slot += 1;
        }
    }
}

/* Copy each vector argument into a buffer of the call precision (freed by the host). */
static void load_vectors(const rm_entry *e, const mxArray *const *args, int single,
                         const void **vecs, size_t *lens)
{
    int j = 0;
    for (int i = 0; e->kinds[i] != '\0'; i++) {
        if (e->kinds[i] == 'v') {
            mwSize n = mxGetNumberOfElements(args[i]);
            size_t width = single ? sizeof(float) : sizeof(double);
            void *buf = mxMalloc(((size_t)n + 1U) * width);
            for (mwSize k = 0; k < n; k++) {
                if (single) {
                    ((float *)buf)[k] = (float)value_at(args[i], k);
                } else {
                    ((double *)buf)[k] = value_at(args[i], k);
                }
            }
            vecs[j] = buf;
            lens[j] = (size_t)n;
            j++;
        }
    }
}

static mxArray *finish(const rm_entry *e, mxArray *re, mxArray *im)
{
    const char *fields[] = {"re", "im"};
    mxArray *s;
    if (e->outputs == 1) {
        return re;
    }
    s = mxCreateStructMatrix(1, 1, 2, fields);
    mxSetField(s, 0, "re", re);
    mxSetField(s, 0, "im", im);
    return s;
}

/* The numeric check: true when every argument is a real numeric array. */
static int all_numeric(const mxArray *const *args, int count)
{
    for (int i = 0; i < count; i++) {
        if (!is_real_array(args[i])) {
            return 0;
        }
    }
    return 1;
}

/* Name i (0-based) of a comma list, copied into buf. */
static const char *name_at(const char *list, int index, char *buf, size_t size)
{
    size_t len = 0U;
    for (int k = 0; k < index && *list != '\0'; list++) {
        if (*list == ',') {
            k++;
        }
    }
    while (list[len] != '\0' && list[len] != ',' && len + 1U < size) {
        buf[len] = list[len];
        len++;
    }
    buf[len] = '\0';
    return buf;
}

static int is_real_scalar(const mxArray *a)
{
    return is_real_array(a) && mxGetNumberOfElements(a) == 1U;
}

/* One input of an uncertain call: a real scalar (std_dev 0) or a scalar struct. */
static void read_measured(const mxArray *a, const char *name, double *value, double *dev)
{
    char text[160];
    const mxArray *v;
    const mxArray *s;
    if (is_real_scalar(a)) {
        *value = value_at(a, 0);
        *dev = 0.0;
        return;
    }
    if (!mxIsStruct(a)) {
        (void)snprintf(text, sizeof text, "%s must be a real scalar or a struct with value and std_dev",
                       name);
        raise_input(text);
    }
    if (mxGetNumberOfElements(a) != 1U) {
        (void)snprintf(text, sizeof text,
                       "%s is a struct array; give one scalar struct with value and std_dev", name);
        raise_input(text);
    }
    v = mxGetField(a, 0, "value");
    s = mxGetField(a, 0, "std_dev");
    if (v == NULL || s == NULL || mxGetNumberOfFields(a) != 2) {
        (void)snprintf(text, sizeof text, "%s struct must have exactly the fields value and std_dev",
                       name);
        raise_input(text);
    }
    if (!is_real_scalar(v)) {
        (void)snprintf(text, sizeof text, "value of %s must be a real scalar", name);
        raise_input(text);
    }
    if (!is_real_scalar(s)) {
        (void)snprintf(text, sizeof text, "std_dev of %s must be a real scalar", name);
        raise_kind(6, "", text);
    }
    *value = value_at(v, 0);
    *dev = value_at(s, 0);
    if (!(*dev >= 0.0) || *dev - *dev != 0.0) {
        (void)snprintf(text, sizeof text, "std_dev of %s must be finite and not negative", name);
        raise_kind(6, "", text);
    }
}

static void add_value(mxArray *s, const char *name, mxArray *v)
{
    mxAddField(s, name);
    mxSetField(s, 0, name, v);
}

/* One output row as a struct: value, std_dev, gradient (1 x n), or NaN and a reason. */
static mxArray *make_row(const rm_outdoorsound_uncertain *row, const double *grad, int n)
{
    int unavailable = (int)(row->note & 255U) == RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE;
    mxArray *s = mxCreateStructMatrix(1, 1, 0, NULL);
    mxArray *g = mxCreateDoubleMatrix(1, (mwSize)n, mxREAL);
    for (int k = 0; k < n; k++) {
        mxGetPr(g)[k] = unavailable ? mxGetNaN() : grad[k];
    }
    add_value(s, "value", mxCreateDoubleScalar(unavailable ? mxGetNaN() : row->value));
    add_value(s, "std_dev", mxCreateDoubleScalar(unavailable ? mxGetNaN() : row->std_dev));
    add_value(s, "gradient", g);
    if (unavailable) {
        add_text(s, "unavailable", rm_outdoor_sound_note_text(row->note));
    }
    return s;
}

/* A struct input was found: gather values and deviations in the original order, then propagate. */
static mxArray *call_uncertain(const rm_entry *e, const mxArray *const *args, int count, int soft)
{
    double values[RM_MAX_SLOTS];
    double devs[RM_MAX_SLOTS];
    rm_outdoorsound_uncertain out[2];
    double grad[2 * RM_MAX_SLOTS];
    rm_outdoorsound_error_detail detail;
    char label[96];
    int slot = 0;
    int rows = e->outputs;
    int available = 0;
    int32_t status;
    mxArray *res[2] = {NULL, NULL};
    const char *warned = NULL;
    char last[96] = {0};
    if (e->prop == NULL) {
        raise_input("this function does not accept uncertain inputs; see docs/uncertainty-scope.md");
    }
    if (count != (int)strlen(e->kinds)) {
        raise_input("wrong number of input arguments");
    }
    for (int i = 0; i < count; i++) {
        if (e->kinds[i] == 'p') {
            const mxArray *part[2] = {NULL, NULL};
            if (mxIsCell(args[i]) && mxGetNumberOfElements(args[i]) == 2U) {
                part[0] = mxGetCell(args[i], 0);
                part[1] = mxGetCell(args[i], 1);
            } else if (is_real_array(args[i]) && mxGetNumberOfElements(args[i]) == 2U) {
                part[0] = args[i];
                part[1] = args[i];
            } else {
                raise_input("a point or pair argument needs exactly two elements");
            }
            for (int j = 0; j < 2; j++) {
                (void)name_at(e->names, slot, label, sizeof label);
                if (part[0] == part[1]) {
                    values[slot] = value_at(part[0], (mwSize)j);
                    devs[slot] = 0.0;
                } else {
                    read_measured(part[j], label, &values[slot], &devs[slot]);
                }
                slot++;
            }
        } else {
            (void)name_at(e->names, slot, label, sizeof label);
            read_measured(args[i], label, &values[slot], &devs[slot]);
            slot++;
        }
    }
    (void)memset(out, 0, sizeof out);
    status = e->prop(values, devs, out, grad, &detail);
    if (status != RM_OUTDOORSOUND_OK) {
        if (soft) {
            error_out = make_error(status, &detail);
            return mxCreateDoubleMatrix(0, 0, mxREAL);
        }
        raise_detail(status, &detail);
    }
    for (int r = 0; r < rows; r++) {
        int position = (int)((out[r].note >> 8) & 255U);
        res[r] = make_row(&out[r], &grad[r * slot], slot);
        if ((int)(out[r].note & 255U) != RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE) {
            available++;
        }
        if ((int)(out[r].note & 255U) == RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT) {
            (void)name_at(e->names, position - 1, label, sizeof label);
            if (position < 1 || position > slot) {
                (void)snprintf(label, sizeof label, "corner");
            }
            if (warned == NULL || strcmp(last, label) != 0) {
                mexWarnMsgIdAndTxt(RM_ID_PREFIX "near_limit", "near_limit: %s", label);
                (void)snprintf(last, sizeof last, "%s", label);
                warned = last;
            }
        }
    }
    if (available == 0) {
        mxDestroyArray(res[0]);
        if (rows == 2) {
            mxDestroyArray(res[1]);
        }
        raise_kind(RM_OUTDOORSOUND_UNAVAILABLE, "", rm_outdoor_sound_note_text(RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE));
    }
    return finish(e, res[0], res[1]);
}

static mxArray *call_entry(const rm_entry *e, const mxArray *const *args, int count, int soft)
{
    const mxArray *shape;
    if (!all_numeric(args, count)) {
        for (int i = 0; i < count; i++) {
            if (mxIsStruct(args[i]) || mxIsCell(args[i])) {
                return call_uncertain(e, args, count, soft);
            }
        }
    }
    shape = check_args(e, args, count);
    int single = any_single(args, count);
    mxClassID cls = single ? mxSINGLE_CLASS : mxDOUBLE_CLASS;
    mxArray *re = make_array(shape, cls);
    mxArray *im = e->outputs == 2 ? make_array(shape, cls) : NULL;
    mwSize n = mxGetNumberOfElements(re);
    double in[RM_MAX_SLOTS];
    double out[2] = {0.0, 0.0};
    const void *vecs[RM_MAX_VECS] = {NULL};
    size_t lens[RM_MAX_VECS] = {0U};
    load_vectors(e, args, single, vecs, lens);
    for (mwSize k = 0; k < n; k++) {
        rm_outdoorsound_error_detail detail;
        int32_t status;
        gather(e, args, k, in);
        status = e->call(single, in, vecs, lens, out, &detail);
        if (status != RM_OUTDOORSOUND_OK) {
            if (soft) {
                error_out = make_error(status, &detail);
                return mxCreateDoubleMatrix(0, 0, mxREAL);
            }
            raise_detail(status, &detail);
        }
        store(re, k, out[0]);
        if (im != NULL) {
            store(im, k, out[1]);
        }
    }
    return finish(e, re, im);
}

static mxArray *list_functions(void)
{
    mxArray *cells = mxCreateCellMatrix((mwSize)RM_TABLE_COUNT, 1);
    for (size_t i = 0; i < RM_TABLE_COUNT; i++) {
        mxSetCell(cells, (mwIndex)i, mxCreateString(rm_table[i].name));
    }
    return cells;
}

static mxArray *dispatch(const char *name, const mxArray *const *args, int count, int soft)
{
    if (strcmp(name, "version") == 0) {
        return mxCreateString(rm_outdoorsound_version());
    }
    if (strcmp(name, "functions") == 0) {
        return list_functions();
    }
    for (size_t i = 0; i < RM_TABLE_COUNT; i++) {
        if (strcmp(name, rm_table[i].name) == 0) {
            return call_entry(&rm_table[i], args, count, soft);
        }
    }
    raise_input("unknown function name");
    return NULL;
}

void mexFunction(int nlhs, mxArray *plhs[], int nrhs, const mxArray *prhs[])
{
    char name[64];
    if (nrhs < 1 || !mxIsChar(prhs[0])) {
        raise_input("the first argument must be a function name");
    }
    if (nlhs > 2) {
        raise_input("too many output arguments");
    }
    if (mxGetString(prhs[0], name, sizeof name) != 0) {
        raise_input("function name too long");
    }
    error_out = NULL;
    plhs[0] = dispatch(name, &prhs[1], nrhs - 1, nlhs > 1);
    if (nlhs > 1) {
        plhs[1] = error_out != NULL ? error_out : mxCreateDoubleMatrix(0, 0, mxREAL);
    }
}
