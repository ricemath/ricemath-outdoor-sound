package com.ricemath.outdoorsound;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;

/** Plain Java acceptance tests; every check throws on failure without requiring -ea. */
public final class BindingTest {
    private BindingTest() { }

    private record Declaration(String symbol, String name, List<String> inputs, boolean single) { }

    private static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static String camel(String name) {
        var result = new StringBuilder();
        boolean upper = false;
        for (char c : name.toCharArray()) {
            if (c == '_') upper = true;
            else { result.append(upper ? Character.toUpperCase(c) : c); upper = false; }
        }
        return result.toString();
    }

    private static List<Declaration> declarations() throws Exception {
        String header = Files.readString(Path.of("capi/include/ricemath_outdoorsound.h"));
        var matcher = Pattern.compile("(rm_outdoorsound_(\\w+))\\(([^;]*)\\);").matcher(header);
        var declarations = new ArrayList<Declaration>();
        while (matcher.find()) {
            String name = matcher.group(2);
            boolean single = name.endsWith("_f32");
            var inputs = new ArrayList<String>();
            for (String parameter : matcher.group(3).split(",")) {
                String p = parameter.strip();
                if (!p.equals("void") && !p.contains("* out") && !p.contains("* detail")
                        && !p.startsWith("size_t ")) inputs.add(p);
            }
            declarations.add(new Declaration(matcher.group(1), camel(name.replaceFirst("_f32$", "")),
                    inputs, single));
        }
        check(!declarations.isEmpty(), "header parser found no exports");
        return declarations;
    }

    private static Method method(Declaration d) throws Exception {
        var types = new ArrayList<Class<?>>();
        for (String input : d.inputs()) {
            types.add(input.contains("*") ? (d.single() ? float[].class : double[].class)
                    : input.startsWith("int32_t") ? int.class : d.single() ? float.class : double.class);
        }
        return OutdoorSound.class.getMethod(d.name(), types.toArray(Class<?>[]::new));
    }

    private static void coverage(List<Declaration> declarations) throws Exception {
        String readme = Files.readString(Path.of("java/README.md"));
        for (Declaration d : declarations) {
            try { method(d); }
            catch (NoSuchMethodException missing) {
                check(readme.contains("Excluded C function: `" + d.symbol() + "` — "),
                        "uncovered export: " + d.symbol());
            }
        }
        System.out.println("coverage: " + declarations.size() + " C exports accounted for");
    }

    private static Object[] arguments(Declaration d, double[] values) {
        var arguments = new ArrayList<Object>();
        int at = 0;
        for (String input : d.inputs()) {
            if (input.contains("*")) {
                int count = switch (d.name()) {
                    case "receiverLevel" -> values.length - 2;
                    case "aWeightedLevel" -> values.length / 2;
                    default -> 2;
                };
                double[] slice = Arrays.copyOfRange(values, at, at + count);
                if (d.single()) {
                    float[] single = new float[count];
                    for (int i = 0; i < count; i++) single[i] = (float) slice[i];
                    arguments.add(single);
                } else arguments.add(slice);
                at += count;
            } else {
                if (d.single()) arguments.add(Float.valueOf((float) values[at++]));
                else arguments.add(Double.valueOf(values[at++]));
            }
        }
        check(at == values.length, "unused fixture inputs: " + d.name());
        return arguments.toArray();
    }

    private static double number(String value) {
        return switch (value) {
            case "nan" -> Double.NaN;
            case "inf" -> Double.POSITIVE_INFINITY;
            case "-inf" -> Double.NEGATIVE_INFINITY;
            default -> Double.parseDouble(value);
        };
    }

    private static void replay(List<Declaration> declarations, boolean single) throws Exception {
        Path path = Path.of("tests/fixtures/" + (single ? "values_f32.tsv" : "values.tsv"));
        int rows = 0;
        Set<String> seen = new HashSet<>();
        Set<String> withdrawn = new HashSet<>();
        for (String gone : Files.readAllLines(Path.of("docs/withdrawn.txt"))) {
            if (!gone.isBlank()) withdrawn.add(gone.split("\t", -1)[0]);
        }
        for (String line : Files.readAllLines(path)) {
            if (line.startsWith("#") || line.startsWith("function\t") || line.isBlank()) continue;
            String[] c = line.split("\t", -1);
            if (withdrawn.contains(c[0])) continue; // withdrawn: docs/WITHDRAWN.md
            String name = camel(c[0]);
            Declaration d = declarations.stream().filter(x -> x.name().equals(name)
                    && x.single() == single).findFirst().orElseThrow();
            Method method = method(d);
            double[] values = c[2].equals("-") ? new double[0]
                    : Arrays.stream(c[2].split(";")).mapToDouble(BindingTest::number).toArray();
            String context = path + ": " + line;
            try {
                Object result = method.invoke(null, arguments(d, values));
                check(c[3].equals("-"), "missing error: " + context);
                double actual;
                if (result instanceof OutdoorSound.Complex z) actual = c[1].equals("re") ? z.re() : z.im();
                else if (result instanceof OutdoorSound.ComplexF32 z) actual = c[1].equals("re") ? z.re() : z.im();
                else actual = ((Number) result).doubleValue();
                double oracle = number(c[4]);
                double bound = number(c[7]) * Math.scalb(1.0, single ? -23 : -52) * number(c[6]);
                check(Math.abs(actual - oracle) <= bound, "oracle mismatch: " + actual + " " + context);
                if (!c[8].equals("-")) {
                    double mirror = number(c[8]);
                    check(Math.abs(actual - mirror) <= bound + Math.abs(mirror - oracle),
                            "independent value mismatch: " + context);
                }
            } catch (InvocationTargetException failure) {
                if (!(failure.getCause() instanceof OutdoorSoundException error)) throw failure;
                check(!c[3].equals("-"), "unexpected error: " + context + " " + error);
                if (c[3].startsWith("InvalidInput:")) {
                    check(error.kind() == OutdoorSoundException.Kind.INVALID_INPUT, context);
                    check(error.field().equals(c[3].substring(13)), "wrong field: " + context);
                } else check(error.kind() == OutdoorSoundException.Kind.NO_VALUE, context);
                check(!error.reason().isEmpty(), "missing error reason: " + context);
            }
            rows++;
            seen.add(d.name());
        }
        check(seen.size() == 20 && rows > 700, "incomplete replay " + path);
        System.out.println("replay: " + path + " " + rows + " rows, 20 functions");
    }

    private static void errors() {
        try {
            OutdoorSound.kurzeAndersonAttenuation(-1);
            throw new AssertionError("missing invalid humidity error");
        } catch (OutdoorSoundException error) {
            check(error.kind() == OutdoorSoundException.Kind.INVALID_INPUT, "kind");
            check(error.field().equals("fresnel_number") && !error.reason().isBlank(), "texts");
            check(error.getMessage().contains("INVALID_INPUT") && error.getMessage().contains(error.field()), "message");
        }
        try {
            OutdoorSound.aWeightedLevel(new double[] {60, 70}, new double[] {0});
            throw new AssertionError("missing length error");
        } catch (OutdoorSoundException error) {
            check(!error.hasExpected() && !error.hasFound() && error.set() == 0, "absent counts");
            check(error.expected() == 0 && error.found() == 0, "cleared numeric detail");
            check(error.parameterPosition() == 3 && error.field().equals("a_corrections"), "C position");
            check(!error.hasIndex() && !error.hasExpectedValue() && !error.hasFoundValue(), "absent fields");
        }
        check(Double.isFinite(OutdoorSound.pointSourceLevel(100, 1, 50)), "process recovers");
        check(OutdoorSound.errorKind(769) == OutdoorSoundException.Kind.INVALID_INPUT, "kind query");
        check(OutdoorSound.errorKindName(769).equals("invalid_input"), "kind name");
        check(OutdoorSound.errorKind(255) == OutdoorSoundException.Kind.UNKNOWN_ERROR, "unknown kind");
        System.out.println("errors: kind, fields, numeric presence and recovery passed");
    }

    private static void detailCopyAndArrays() {
        // The current core has no numeric error fields; exercise the complete documented C detail ABI.
        OutdoorSoundException copied;
        try (var arena = java.lang.foreign.Arena.ofConfined()) {
            var detail = arena.allocate(208, 8);
            detail.set(java.lang.foreign.ValueLayout.JAVA_INT, 0, 769);
            detail.set(java.lang.foreign.ValueLayout.JAVA_INT, 4, 31);
            detail.set(java.lang.foreign.ValueLayout.JAVA_LONG, 8, 12);
            detail.set(java.lang.foreign.ValueLayout.JAVA_LONG, 16, 8);
            detail.set(java.lang.foreign.ValueLayout.JAVA_LONG, 24, 3);
            detail.set(java.lang.foreign.ValueLayout.JAVA_DOUBLE, 32, 4.5);
            detail.set(java.lang.foreign.ValueLayout.JAVA_DOUBLE, 40, -2.5);
            detail.setString(48, "sample");
            detail.setString(80, "numeric detail");
            copied = new OutdoorSoundException(detail);
        }
        check(copied.hasExpected() && copied.hasFound() && copied.hasIndex()
                && copied.hasExpectedValue() && copied.hasFoundValue(), "complete presence mask");
        check(copied.expected() == 12 && copied.found() == 8 && copied.index() == 3, "copied counts");
        check(Math.abs(copied.expectedValue() - 4.5) < 1e-15
                && Math.abs(copied.foundValue() + 2.5) < 1e-15, "copied values");
        check(copied.reason().equals("numeric detail") && copied.field().equals("sample"), "owned text");
        for (int length : new int[] {0, 1, 3}) {
            try {
                OutdoorSound.barrierPathDifference(new double[length], new double[2], new double[2]);
                throw new AssertionError("unsafe point accepted");
            } catch (IllegalArgumentException expected) { check(expected.getMessage().contains("source"), "point name"); }
            try {
                OutdoorSound.planeWaveReflectionCoefficient(new float[length], 1f);
                throw new AssertionError("unsafe complex accepted");
            } catch (IllegalArgumentException expected) { check(expected.getMessage().contains("impedance"), "complex name"); }
        }
        try {
            OutdoorSound.receiverLevel(100.0, 0.0, (double[]) null);
            throw new AssertionError("null array accepted");
        } catch (NullPointerException expected) { check(expected.getMessage().contains("attenuations"), "null name"); }
        System.out.println("memory: copied error details survive arena close; array guards passed");
    }

    private static void threads(List<Declaration> declarations) throws Exception {
        var executor = Executors.newFixedThreadPool(4);
        try {
            var jobs = new ArrayList<Callable<Void>>();
            for (int i = 0; i < 4; i++) jobs.add(() -> {
                replay(declarations, false);
                replay(declarations, true);
                errors();
                return null;
            });
            for (var result : executor.invokeAll(jobs, 30, TimeUnit.SECONDS)) result.get();
        } finally { executor.shutdownNow(); }
        System.out.println("threads: four concurrent full replays passed");
    }

    /** Runs coverage, both precision replays, error checks, and four threads.
     * @param args unused
     * @throws Exception on any failed check
     */
    public static void main(String[] args) throws Exception {
        var declarations = declarations();
        coverage(declarations);
        replay(declarations, false);
        replay(declarations, true);
        errors();
        detailCopyAndArrays();
        threads(declarations);
        System.out.println("JAVA TESTS GREEN");
    }
}
