package com.ricemath.outdoorsound;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.Arrays;
import java.util.LinkedHashMap;
import java.util.Map;

/** Acceptance tests of the Measured values and the Propagate methods; every check throws on failure. */
public final class PropagateTest {
    private PropagateTest() { }

    /** Sample inputs for every in-scope function, in the order of its plain function. */
    private static final Map<String, double[]> SAMPLES = new LinkedHashMap<>();
    static {
        SAMPLES.put("saturationPressureRatio", new double[] {293.15});
        SAMPLES.put("molarConcentrationWaterVapour", new double[] {50, 293.15, 101325});
        SAMPLES.put("relaxationFrequencyOxygen", new double[] {1.0, 101325});
        SAMPLES.put("relaxationFrequencyNitrogen", new double[] {1.0, 293.15, 101325});
        SAMPLES.put("attenuationCoefficient", new double[] {1000, 293.15, 50, 101325});
        SAMPLES.put("fresnelNumber", new double[] {2.0, 0.5});
        SAMPLES.put("barrierAttenuation", new double[] {1.0, 0.5, 20, 40, 1.0});
        SAMPLES.put("barrierPathDifference", new double[] {0, 0, 10, 2, 30, 1});
        SAMPLES.put("kurzeAndersonAttenuation", new double[] {1.5});
        SAMPLES.put("meteorologicalCorrection", new double[] {2, 2, 1.5, 100});
        SAMPLES.put("groundAttenuationAlternative", new double[] {1.5, 100});
        SAMPLES.put("pathLengthDifference", new double[] {2, 1.5, 50});
        SAMPLES.put("specularCosAngle", new double[] {2, 1.5, 50});
        SAMPLES.put("twoRayExcessAttenuation", new double[] {2, 1.5, 50, 18, 0.5, 0.1});
        SAMPLES.put("delanyBazleyImpedance", new double[] {1000, 20000});
        SAMPLES.put("planeWaveReflectionCoefficient", new double[] {1.5, 0.5, 0.7});
        SAMPLES.put("rayRadiusOfCurvature", new double[] {340, 0.1, 0.2});
        SAMPLES.put("rayHeight", new double[] {340, -0.05, 0.1, 100});
        SAMPLES.put("shadowZoneDistance", new double[] {2, 1.5, 340, -0.1});
        SAMPLES.put("pointSourceLevel", new double[] {100, 1, 50});
        SAMPLES.put("divergenceBetween", new double[] {10, 50});
        SAMPLES.put("lineSourceLevel", new double[] {100, 50});
        SAMPLES.put("finiteLineSourceLevel", new double[] {100, 10, -5, 5});
    }

    private static void check(boolean condition, String message) {
        if (!condition) throw new AssertionError(message);
    }

    private static Object run(String name, double[] values, double[] stds, double[] correlation) throws Exception {
        Method method = OutdoorSound.class.getMethod(name + "Propagate", double[].class, double[].class, double[].class);
        try { return method.invoke(null, values, stds, correlation); }
        catch (InvocationTargetException failure) {
            if (failure.getCause() instanceof Exception e) throw e;
            throw failure;
        }
    }

    private static UncertainResult[] rows(Object result) {
        if (result instanceof UncertainResult one) return new UncertainResult[] {one};
        var pair = (ComplexUncertainResult) result;
        return new UncertainResult[] {pair.re(), pair.im()};
    }

    private static OutdoorSoundException failure(String name, double[] values, double[] stds, double[] correlation)
            throws Exception {
        try { run(name, values, stds, correlation); }
        catch (OutdoorSoundException error) { return error; }
        throw new AssertionError("missing error: " + name);
    }

    private static void constructMeasured() {
        var m = new Measured(2.5, 0.25);
        check(m.value() == 2.5 && m.stdDev() == 0.25, "Measured keeps value and standard deviation");
        var exact = Measured.exact(-3.0);
        check(exact.value() == -3.0 && exact.stdDev() == 0.0, "exact has zero standard deviation");
        check(new Measured(1.0, 0.0).stdDev() == 0.0, "zero standard deviation");
        System.out.println("measured: construction passed");
    }

    private static void rejectBadStdDev() {
        for (double bad : new double[] {-1.0, Double.POSITIVE_INFINITY, Double.NaN, Double.NEGATIVE_INFINITY}) {
            try {
                new Measured(1.0, bad);
                throw new AssertionError("accepted " + bad);
            } catch (OutdoorSoundException error) {
                check(error.kind() == OutdoorSoundException.Kind.BAD_STD_DEV, "kind");
                check(error.field().equals("std_dev") && !error.reason().isEmpty(), "field and reason");
            }
        }
        System.out.println("measured: bad standard deviations rejected");
    }

    private static double[] correlation(int n, double rho) {
        double[] c = new double[n * n];
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) c[i * n + j] = Math.pow(rho, Math.abs(i - j));
        }
        return c;
    }

    private static void correlated() throws Exception {
        for (var sample : SAMPLES.entrySet()) {
            String name = sample.getKey();
            double[] values = sample.getValue();
            int n = values.length;
            double[] stds = new double[n];
            for (int i = 0; i < n; i++) stds[i] = 0.01 * Math.max(1.0, Math.abs(values[i]));
            UncertainResult[] exact = rows(run(name, values, new double[n], null));
            for (UncertainResult r : exact) check(r.stdDev() == 0.0 && r.gradient().length == n, "exact inputs: " + name);
            for (double[] c : new double[][] {null, correlation(n, 0.0), correlation(n, 0.3)}) {
                UncertainResult[] result = rows(run(name, values, stds, c));
                for (int row = 0; row < result.length; row++) {
                    double[] g = result[row].gradient();
                    double variance = 0;
                    for (int i = 0; i < n; i++) {
                        for (int j = 0; j < n; j++) {
                            double r = c == null ? (i == j ? 1 : 0) : c[i * n + j];
                            variance += g[i] * g[j] * r * stds[i] * stds[j];
                        }
                    }
                    double sd = result[row].stdDev();
                    check(Math.abs(sd * sd - variance) <= 1e-9 * Math.max(variance, 1e-300) + 1e-300,
                            "variance equals the gradient sum: " + name + " " + sd * sd + " " + variance);
                    check(Double.compare(result[row].value(), exact[row].value()) == 0, "value is the plain value: " + name);
                    check(Arrays.stream(g).allMatch(Double::isFinite), "finite gradient: " + name);
                }
            }
            if (n == 3) { // single precision follows the same path
                float[] fv = new float[n];
                float[] fs = new float[n];
                for (int i = 0; i < n; i++) { fv[i] = (float) values[i]; fs[i] = (float) stds[i]; }
                Method m = OutdoorSound.class.getMethod(name + "Propagate", float[].class, float[].class, float[].class);
                Object single = m.invoke(null, fv, fs, null);
                check(rows(single)[0].gradient().length == n, "single precision gradient: " + name);
            }
        }
        System.out.println("propagate: " + SAMPLES.size() + " functions, three correlation forms");
    }

    private static void translateErrors() throws Exception {
        var domain = failure("saturationPressureRatio", new double[] {-5}, new double[] {0}, null);
        check(domain.kind() == OutdoorSoundException.Kind.INVALID_INPUT, "input kind");
        check(domain.field().equals("temperature") && !domain.reason().isEmpty(), "input field and reason");
        var deviation = failure("pointSourceLevel", new double[] {100, 1, 50}, new double[] {0, -1, 0}, null);
        check(deviation.kind() == OutdoorSoundException.Kind.BAD_STD_DEV, "deviation kind");
        check(deviation.field().equals("directivity_factor") && deviation.parameterPosition() == 2, "deviation input");
        var matrix = new double[] {1, 0.5, 0, 0.2, 1, 0, 0, 0, 1};
        var bad = failure("pointSourceLevel", new double[] {100, 1, 50}, new double[] {1, 1, 1}, matrix);
        check(bad.kind() == OutdoorSoundException.Kind.BAD_CORRELATION && bad.field().equals("correlation"), "matrix");
        try {
            OutdoorSound.pointSourceLevelPropagate(new double[] {1, 2}, new double[] {0, 0}, null);
            throw new AssertionError("short input accepted");
        } catch (IllegalArgumentException expected) { check(expected.getMessage().contains("values"), "length name"); }
        System.out.println("errors: input, standard deviation and correlation errors translated");
    }

    private static void partialAvailability() {
        var gone = new UncertainResult(1.0, Double.NaN, 2, new double[] {0.5});
        var fine = new UncertainResult(2.0, 0.1, 0, new double[] {0.25});
        var pair = new ComplexUncertainResult(fine, gone);
        check(!pair.im().isAvailable() && pair.re().isAvailable(), "availability flags");
        try {
            pair.im().stdDev();
            throw new AssertionError("unavailable output readable");
        } catch (OutdoorSoundException error) {
            check(error.kind() == OutdoorSoundException.Kind.UNAVAILABLE, "unavailable kind");
            check(error.reason().contains("unavailable"), "native reason");
        }
        check(pair.re().value() == 2.0 && pair.re().stdDev() == 0.1 && pair.re().gradient()[0] == 0.25, "rest usable");
        System.out.println("availability: partial results passed");
    }

    private static void wholeUnavailable() throws Exception {
        var shadow = failure("shadowZoneDistance", new double[] {0, 1.5, 340, -0.1}, new double[] {0.1, 0, 0, 0}, null);
        check(shadow.kind() == OutdoorSoundException.Kind.UNAVAILABLE && !shadow.reason().isEmpty(), "shadow zone");
        var same = failure("barrierPathDifference", new double[] {0, 0, 0, 0, 30, 1},
                new double[] {0.1, 0.1, 0.1, 0.1, 0.1, 0.1}, null);
        check(same.kind() == OutdoorSoundException.Kind.UNAVAILABLE && !same.reason().isEmpty(), "same points");
        System.out.println("availability: wholly unavailable results throw");
    }

    /** Runs every check and the time bound.
     * @param args unused
     * @throws Exception on any failed check
     */
    public static void main(String[] args) throws Exception {
        long start = System.nanoTime();
        constructMeasured();
        rejectBadStdDev();
        correlated();
        translateErrors();
        partialAvailability();
        wholeUnavailable();
        check(System.nanoTime() - start < 60_000_000_000L, "the tests take under one minute");
        System.out.println("PROPAGATE TESTS GREEN");
    }
}
