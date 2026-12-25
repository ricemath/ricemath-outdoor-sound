package com.ricemath.outdoorsound;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Handler;
import java.util.logging.Level;
import java.util.logging.LogRecord;
import java.util.logging.Logger;

/** Tests of the Measured overloads: coverage, plain calls, reference replay, warnings and errors. */
public final class OverloadTest {
    private OverloadTest() { }

    private static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static String camel(String snake) {
        var out = new StringBuilder();
        boolean up = false;
        for (char c : snake.toCharArray()) {
            if (c == '_') up = true;
            else { out.append(up ? Character.toUpperCase(c) : c); up = false; }
        }
        return out.toString();
    }

    private static Method overload(String name) {
        for (Method m : OutdoorSound.class.getMethods()) {
            if (m.getName().equals(name) && m.getParameterCount() > 0 && m.getParameterTypes()[0].getSimpleName().startsWith("Measured")) return m;
        }
        throw new AssertionError("no Measured overload: " + name);
    }

    private static Method plain(String name) {
        for (Method m : OutdoorSound.class.getMethods()) {
            Class<?> first = m.getParameterTypes().length > 0 ? m.getParameterTypes()[0] : null;
            if (m.getName().equals(name) && (first == double.class || first == double[].class)) return m;
        }
        throw new AssertionError("no plain method: " + name);
    }

    /** Builds the arguments of a method from flat values and deviations; an array parameter takes two. */
    private static Object[] measuredArgs(Method m, double[] values, double[] devs) {
        Class<?>[] types = m.getParameterTypes();
        Object[] args = new Object[types.length];
        int at = 0;
        for (int i = 0; i < types.length; i++) {
            if (types[i] == Measured.class) { args[i] = new Measured(values[at], devs[at]); at++; }
            else {
                args[i] = new Measured[] {new Measured(values[at], devs[at]), new Measured(values[at + 1], devs[at + 1])};
                at += 2;
            }
        }
        check(at == values.length, "all inputs used by " + m.getName());
        return args;
    }

    private static Object[] plainArgs(Method m, double[] values) {
        Class<?>[] types = m.getParameterTypes();
        Object[] args = new Object[types.length];
        int at = 0;
        for (int i = 0; i < types.length; i++) {
            if (types[i] == double.class) args[i] = values[at++];
            else { args[i] = new double[] {values[at], values[at + 1]}; at += 2; }
        }
        return args;
    }

    private static Object invoke(Method m, Object[] args) throws Exception {
        try { return m.invoke(null, args); }
        catch (InvocationTargetException failure) {
            if (failure.getCause() instanceof Exception e) throw e;
            throw failure;
        }
    }

    private static double[] numbers(String text) {
        String[] parts = text.split(",");
        double[] out = new double[parts.length];
        for (int i = 0; i < out.length; i++) out[i] = Double.parseDouble(parts[i]);
        return out;
    }

    private static boolean close(double a, double b) {
        return Math.abs(a - b) <= 1e-7 * Math.max(Math.abs(a), Math.abs(b)) + 1e-12;
    }

    /** One in-memory log handler. */
    private static final class Capture extends Handler {
        final List<LogRecord> records = new ArrayList<>();
        @Override public void publish(LogRecord r) { records.add(r); }
        @Override public void flush() { }
        @Override public void close() { }
    }

    private static final java.util.Set<String> WITHDRAWN = withdrawnNames();

    private static java.util.Set<String> withdrawnNames() {
        var names = new java.util.HashSet<String>();
        try {
            for (String line : Files.readAllLines(Path.of("docs/withdrawn.txt"))) {
                if (!line.isBlank()) names.add(line.split("\t", -1)[0]);
            }
        } catch (java.io.IOException e) { throw new AssertionError(e); }
        return names;
    }

    private static void replayReference(Path file) throws Exception {
        int rows = 0;
        for (String line : Files.readAllLines(file)) {
            if (line.startsWith("#") || line.isBlank()) continue;
            String[] f = line.split("\t");
            String function = f[0];
            if (WITHDRAWN.contains(function.split("[.]")[0])) continue; // withdrawn: docs/WITHDRAWN.md
            String part = "";
            int dot = function.indexOf('.');
            if (dot >= 0) { part = function.substring(dot + 1); function = function.substring(0, dot); }
            Method m = overload(camel(function));
            double[] values = numbers(f[1]);
            double[] devs = numbers(f[2]);
            double[] gradient = numbers(f[3]);
            double sd = Double.parseDouble(f[4]);
            Object result = invoke(m, measuredArgs(m, values, devs));
            UncertainResult row = result instanceof ComplexUncertainResult c ? (part.equals("im") ? c.im() : c.re()) : (UncertainResult) result;
            check(close(row.stdDev(), sd), "stdDev " + line);
            for (int i = 0; i < gradient.length; i++) check(close(row.gradient()[i], gradient[i]), "gradient " + i + " " + line);
            Method p = plain(camel(function));
            Object nominal = invoke(p, plainArgs(p, values));
            double expected = nominal instanceof OutdoorSound.Complex z ? (part.equals("im") ? z.im() : z.re()) : (Double) nominal;
            check(Double.doubleToLongBits(expected) == Double.doubleToLongBits(row.value()), "nominal bits " + line);
            rows++;
        }
        check(rows >= 60, "reference rows replayed");
        System.out.println("overloads: " + rows + " reference rows replayed");
    }

    private static void warnings() throws Exception {
        Logger logger = Logger.getLogger("com.ricemath.outdoorsound");
        var capture = new Capture();
        logger.setUseParentHandlers(false);
        logger.setLevel(Level.ALL);
        logger.addHandler(capture);
        try {
            // 0 is the corner of kurze_anderson_attenuation (the input must be at least 0)
            var corner = OutdoorSound.kurzeAndersonAttenuation(new Measured(0, 0.01));
            check(corner.isNearLimit() && corner.warnings().size() == 1, "corner warns");
            check(corner.warnings().get(0).contains("fresnel_number") && corner.toString().contains("fresnel_number"), "toString names the input");
            check(capture.records.size() == 1 && capture.records.get(0).getLevel() == Level.WARNING, "one WARNING for the call");
            // in range, with the two-sigma interval below zero
            var near = OutdoorSound.kurzeAndersonAttenuation(new Measured(1.0, 0.8));
            check(near.warnings().equals(List.of("near_limit: fresnel_number")), "near_limit names fresnel_number: " + near.warnings());
            check(Double.isFinite(near.value()) && near.gradient().length == 1, "full result");
            check(capture.records.size() == 2, "one more WARNING");
            OutdoorSound.kurzeAndersonAttenuation(Measured.exact(293.15));
            check(capture.records.size() == 2 && OutdoorSound.kurzeAndersonAttenuation(Measured.exact(293.15)).warnings().isEmpty(), "no warning, no log");
        } finally {
            logger.removeHandler(capture);
            logger.setUseParentHandlers(true);
        }
        System.out.println("overloads: warnings and logging passed");
    }

    private static void errors() throws Exception {
        try {
            OutdoorSound.kurzeAndersonAttenuation(Measured.exact(-5));
            throw new AssertionError("out-of-range accepted");
        } catch (OutdoorSoundException e) {
            try { OutdoorSound.kurzeAndersonAttenuation(-5.0); throw new AssertionError("plain accepted"); }
            catch (OutdoorSoundException plain) {
                check(e.field().equals(plain.field()) && e.reason().equals(plain.reason()) && e.kind() == plain.kind(), "same field and reason");
            }
        }
        try {
            OutdoorSound.shadowZoneDistance(new Measured(0, 0.1), Measured.exact(1.5), Measured.exact(340), Measured.exact(-0.1));
            throw new AssertionError("jump output readable");
        } catch (OutdoorSoundException e) {
            check(e.kind() == OutdoorSoundException.Kind.UNAVAILABLE, "unavailable");
        }
        System.out.println("overloads: errors passed");
    }

    private static void coverage() {
        String scope = "";
        try { scope = Files.readString(Path.of("docs/uncertainty-scope.md")); } catch (Exception e) { throw new AssertionError(e); }
        int found = 0;
        for (String line : scope.split("\n")) {
            if (!line.contains("_propagate` | in scope")) continue;
            String name = camel(line.substring(line.indexOf('`') + 1, line.indexOf("_propagate`")));
            overload(name);
            plain(name);
            found++;
        }
        check(found == 23, "every in-scope function has an overload: " + found);
        System.out.println("overloads: " + found + " functions covered");
    }

    /** Runs every check.
     * @param args unused
     * @throws Exception on any failed check
     */
    public static void main(String[] args) throws Exception {
        long start = System.nanoTime();
        coverage();
        replayReference(Path.of("tests/data/uncertain_reference.tsv"));
        warnings();
        errors();
        check(System.nanoTime() - start < 60_000_000_000L, "under one minute");
        System.out.println("OVERLOAD TESTS GREEN");
    }
}
