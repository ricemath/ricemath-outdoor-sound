/* Check of docs/excel-xll.md. Included by harness.c, so it is one unit with it (it uses ROWS of replay.c).
 * The example lines come from the exported UDFs; the document must hold the same lines after the marker. */
#define DOC_CAP 262144u
#define DOC_MARKER "<!-- expected output of the XLL harness example -->"
#define EXAMPLE_COUNT 4u
#define LINE_TEXT_CAP 160u

typedef struct {
    const char *name;
    double args[3];
    size_t count;
} example_t;

/* Absorption, barrier and spreading modules; one invalid input (relative humidity above 100). */
static const example_t EXAMPLES[EXAMPLE_COUNT] = {
    {"molar_concentration_water_vapour", {50.0, 293.15, 101325.0}, 3u},
    {"fresnel_number", {0.5, 0.25, 0.0}, 2u},
    {"divergence_between", {1.0, 100.0, 0.0}, 2u},
    {"molar_concentration_water_vapour", {101.0, 293.15, 101325.0}, 3u},
};

static const row_t *docs_find(const char *name)
{
    size_t i;
    for (i = 0; i < ROW_COUNT; i++) {
        if (strcmp(ROWS[i].name, name) == 0) { return &ROWS[i]; }
    }
    return NULL;
}

static void docs_line(HMODULE lib, const example_t *ex, char *out)
{
    const row_t *row = docs_find(ex->name);
    FARPROC proc = row == NULL ? NULL : GetProcAddress(lib, row->proc);
    const XLOPER12 *res;
    int used;
    size_t i;
    out[0] = '\0';
    if (proc == NULL) {
        (void)snprintf(out, LINE_TEXT_CAP, "missing %s", ex->name);
        return;
    }
    used = snprintf(out, LINE_TEXT_CAP, "%s(", row->excel);
    for (i = 0; i < ex->count && used > 0 && (size_t)used < LINE_TEXT_CAP; i++) {
        used += snprintf(out + used, LINE_TEXT_CAP - (size_t)used, i == 0u ? "%.12g" : ", %.12g", ex->args[i]);
    }
    res = row->uc(proc, ex->args, ex->count);
    if (used <= 0 || (size_t)used >= LINE_TEXT_CAP) { return; }
    if (res != NULL && (res->xltype & 0x0fffu) == xltypeNum) {
        (void)snprintf(out + used, LINE_TEXT_CAP - (size_t)used, ") = %.12g", res->val.num);
    } else if (res != NULL && (res->xltype & 0x0fffu) == xltypeErr && res->val.err == xlerrNum) {
        (void)snprintf(out + used, LINE_TEXT_CAP - (size_t)used, ") = #NUM!");
    } else {
        (void)snprintf(out + used, LINE_TEXT_CAP - (size_t)used, ") = unexpected type");
    }
}

/* Returns the number of failures; prints the first differing line. */
static int docs_run(HMODULE lib, const char *path)
{
    static char text[DOC_CAP];
    char line[LINE_TEXT_CAP];
    FILE *file = fopen(path, "rb");
    size_t size;
    size_t i;
    const char *cursor;
    int failures = 0;
    if (file == NULL) {
        (void)fprintf(stderr, "DOC: cannot open %s\n", path);
        return 1;
    }
    size = fread(text, 1u, DOC_CAP - 1u, file);
    (void)fclose(file);
    text[size] = '\0';
    for (i = 0; i < ROW_COUNT; i++) {
        if (strstr(text, ROWS[i].excel) == NULL) {
            (void)fprintf(stderr, "DOC: %s does not name %s\n", path, ROWS[i].excel);
            failures++;
        }
    }
    cursor = strstr(text, DOC_MARKER);
    if (cursor == NULL) {
        (void)fprintf(stderr, "DOC: marker missing in %s\n", path);
        return failures + 1;
    }
    cursor = strchr(cursor, '\n');
    cursor = cursor == NULL ? NULL : strchr(cursor + 1, '\n'); /* skip the text fence line */
    for (i = 0; i < EXAMPLE_COUNT && cursor != NULL; i++) {
        const char *end = strchr(cursor + 1, '\n');
        size_t length = end == NULL ? 0u : (size_t)(end - (cursor + 1));
        docs_line(lib, &EXAMPLES[i], line);
        if (end == NULL || length != strlen(line) || strncmp(cursor + 1, line, length) != 0) {
            (void)fprintf(stderr, "DOC: example line %lu differs: expected \"%s\"\n", (unsigned long)(i + 1u), line);
            return failures + 1;
        }
        cursor = end;
    }
    (void)printf("docs: %lu example lines and %lu function names checked, %d failures\n", (unsigned long)EXAMPLE_COUNT,
                 (unsigned long)ROW_COUNT, failures);
    return failures;
}
