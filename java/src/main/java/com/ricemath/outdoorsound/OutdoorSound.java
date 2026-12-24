package com.ricemath.outdoorsound;

import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemoryLayout;
import java.lang.foreign.MemorySegment;
import java.lang.invoke.MethodHandle;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentMap;

import static java.lang.foreign.ValueLayout.ADDRESS;
import static java.lang.foreign.ValueLayout.JAVA_DOUBLE;
import static java.lang.foreign.ValueLayout.JAVA_FLOAT;
import static java.lang.foreign.ValueLayout.JAVA_INT;

/** Outdoor propagation equations over the C library. All quantities use SI units.
 * Numeric calls own a confined arena and retain no input or output memory.
 * Shared method handles and the loaded library may be used concurrently.
 */
public final class OutdoorSound {
    private static final Linker LINKER = Linker.nativeLinker();
    private static final MemoryLayout SIZE_T = LINKER.canonicalLayouts().get("size_t");
    private static final ConcurrentMap<String, MethodHandle> HANDLES = new ConcurrentHashMap<>();

    /** A double precision complex result.
     * @param re real component
     * @param im imaginary component
     */
    public record Complex(double re, double im) { }

    /** A single precision complex result.
     * @param re real component
     * @param im imaginary component
     */
    public record ComplexF32(float re, float im) { }

    private OutdoorSound() { }

    private static Object size(int length) {
        if (SIZE_T.byteSize() == Long.BYTES) return Long.valueOf(length);
        return Integer.valueOf(length);
    }

    private static void pair(int length, String name) {
        if (length != 2) throw new IllegalArgumentException(name + " must have exactly two components");
    }

    // The C header fixes this native signature or static zero-terminated text lifetime.
    @SuppressWarnings("restricted")
    private static MethodHandle handle(String name, FunctionDescriptor descriptor) {
        return HANDLES.computeIfAbsent(name, key -> LINKER.downcallHandle(
                NativeLibrary.lookup().find(key).orElseThrow(
                        () -> new UnsatisfiedLinkError("Missing C symbol: " + key)), descriptor));
    }

    private static Object invoke(MethodHandle handle, List<Object> args) {
        try { return handle.invokeWithArguments(args); }
        catch (RuntimeException | Error failure) { throw failure; }
        catch (Throwable failure) { throw new IllegalStateException("Native invocation failed", failure); }
    }

    private static double[] calculate(String symbol, boolean single, boolean complex,
                                      MemoryLayout[] inputLayouts, Object... inputs) {
        var layouts = new ArrayList<MemoryLayout>(List.of(inputLayouts));
        layouts.add(ADDRESS);
        layouts.add(ADDRESS);
        MethodHandle method = handle(symbol, FunctionDescriptor.of(JAVA_INT, layouts.toArray(MemoryLayout[]::new)));
        try (Arena arena = Arena.ofConfined()) {
            var args = new ArrayList<Object>();
            for (Object input : inputs) {
                if (input instanceof double[] a) {
                    MemorySegment segment = arena.allocate(Math.max(1, a.length) * (long) Double.BYTES, Double.BYTES);
                    MemorySegment.copy(a, 0, segment, JAVA_DOUBLE, 0, a.length);
                    args.add(segment);
                } else if (input instanceof float[] a) {
                    MemorySegment segment = arena.allocate(Math.max(1, a.length) * (long) Float.BYTES, Float.BYTES);
                    MemorySegment.copy(a, 0, segment, JAVA_FLOAT, 0, a.length);
                    args.add(segment);
                } else args.add(input);
            }
            MemorySegment out = arena.allocate((single ? Float.BYTES : Double.BYTES) * (complex ? 2L : 1L),
                    single ? Float.BYTES : Double.BYTES);
            MemorySegment detail = arena.allocate(208, 8);
            args.add(out);
            args.add(detail);
            int status = (int) invoke(method, args);
            if (status != 0) throw new OutdoorSoundException(detail);
            return single ? new double[] {out.get(JAVA_FLOAT, 0), complex ? out.get(JAVA_FLOAT, 4) : 0}
                    : new double[] {out.get(JAVA_DOUBLE, 0), complex ? out.get(JAVA_DOUBLE, 8) : 0};
        }
    }

    /** Returns the error kind for an encoded C status.
     * @param code encoded C status
     * @return the kind, never a numeric status
     */
    public static OutdoorSoundException.Kind errorKind(int code) {
        int kind = (int) invoke(handle("rm_outdoorsound_error_kind", FunctionDescriptor.of(JAVA_INT, JAVA_INT)),
                List.of(code));
        return OutdoorSoundException.Kind.fromCode(kind);
    }

    /** Returns the C error kind name.
     * @param code encoded C status
     * @return a Java copy of the static C name
     */
    // The C header fixes this native signature or static zero-terminated text lifetime.
    @SuppressWarnings("restricted")
    public static String errorKindName(int code) {
        MemorySegment text = (MemorySegment) invoke(handle("rm_outdoorsound_error_kind_name",
                FunctionDescriptor.of(ADDRESS, JAVA_INT)), List.of(code));
        return text.reinterpret(4096).getString(0);
    }

    /** Returns the version of the loaded C library.
     * @return the version string
     */
    // The C header fixes this native signature or static zero-terminated text lifetime.
    @SuppressWarnings("restricted")
    public static String version() {
        MemorySegment text = (MemorySegment) invoke(handle("rm_outdoorsound_version",
                FunctionDescriptor.of(ADDRESS)), List.of());
        return text.reinterpret(4096).getString(0);
    }

    /** Saturation pressure ratio at temperature in kelvin.
     * @param temperature temperature
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double saturationPressureRatio(double temperature) {
        double[] result = calculate("rm_outdoorsound_saturation_pressure_ratio", false, false,
                new MemoryLayout[] {JAVA_DOUBLE}, temperature);
        return result[0];
    }

    /** Saturation pressure ratio at temperature in kelvin.
     * @param temperature temperature
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float saturationPressureRatio(float temperature) {
        double[] result = calculate("rm_outdoorsound_saturation_pressure_ratio_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT}, temperature);
        return (float) result[0];
    }

    /** Water vapour molar concentration in percent.
     * @param relativeHumidity relative humidity
     * @param temperature temperature
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double molarConcentrationWaterVapour(double relativeHumidity, double temperature, double pressure) {
        double[] result = calculate("rm_outdoorsound_molar_concentration_water_vapour", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, relativeHumidity, temperature, pressure);
        return result[0];
    }

    /** Water vapour molar concentration in percent.
     * @param relativeHumidity relative humidity
     * @param temperature temperature
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float molarConcentrationWaterVapour(float relativeHumidity, float temperature, float pressure) {
        double[] result = calculate("rm_outdoorsound_molar_concentration_water_vapour_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, relativeHumidity, temperature, pressure);
        return (float) result[0];
    }

    /** Oxygen relaxation frequency in hertz.
     * @param molarConcentration molar concentration
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double relaxationFrequencyOxygen(double molarConcentration, double pressure) {
        double[] result = calculate("rm_outdoorsound_relaxation_frequency_oxygen", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, molarConcentration, pressure);
        return result[0];
    }

    /** Oxygen relaxation frequency in hertz.
     * @param molarConcentration molar concentration
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float relaxationFrequencyOxygen(float molarConcentration, float pressure) {
        double[] result = calculate("rm_outdoorsound_relaxation_frequency_oxygen_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, molarConcentration, pressure);
        return (float) result[0];
    }

    /** Nitrogen relaxation frequency in hertz.
     * @param molarConcentration molar concentration
     * @param temperature temperature
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double relaxationFrequencyNitrogen(double molarConcentration, double temperature, double pressure) {
        double[] result = calculate("rm_outdoorsound_relaxation_frequency_nitrogen", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, molarConcentration, temperature, pressure);
        return result[0];
    }

    /** Nitrogen relaxation frequency in hertz.
     * @param molarConcentration molar concentration
     * @param temperature temperature
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float relaxationFrequencyNitrogen(float molarConcentration, float temperature, float pressure) {
        double[] result = calculate("rm_outdoorsound_relaxation_frequency_nitrogen_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, molarConcentration, temperature, pressure);
        return (float) result[0];
    }

    /** Atmospheric attenuation coefficient in dB/m.
     * @param frequency frequency
     * @param temperature temperature
     * @param relativeHumidity relative humidity
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double attenuationCoefficient(double frequency, double temperature, double relativeHumidity, double pressure) {
        double[] result = calculate("rm_outdoorsound_attenuation_coefficient", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, frequency, temperature, relativeHumidity, pressure);
        return result[0];
    }

    /** Atmospheric attenuation coefficient in dB/m.
     * @param frequency frequency
     * @param temperature temperature
     * @param relativeHumidity relative humidity
     * @param pressure pressure
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float attenuationCoefficient(float frequency, float temperature, float relativeHumidity, float pressure) {
        double[] result = calculate("rm_outdoorsound_attenuation_coefficient_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, frequency, temperature, relativeHumidity, pressure);
        return (float) result[0];
    }

    /** Signed path difference over a thin barrier edge.
     * @param source source; two components
     * @param edge edge; two components
     * @param receiver receiver; two components
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double barrierPathDifference(double[] source, double[] edge, double[] receiver) {
        Objects.requireNonNull(source, "source");
        pair(source.length, "source");
        Objects.requireNonNull(edge, "edge");
        pair(edge.length, "edge");
        Objects.requireNonNull(receiver, "receiver");
        pair(receiver.length, "receiver");
        double[] result = calculate("rm_outdoorsound_barrier_path_difference", false, false,
                new MemoryLayout[] {ADDRESS, ADDRESS, ADDRESS}, source, edge, receiver);
        return result[0];
    }

    /** Signed path difference over a thin barrier edge.
     * @param source source; two components
     * @param edge edge; two components
     * @param receiver receiver; two components
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float barrierPathDifference(float[] source, float[] edge, float[] receiver) {
        Objects.requireNonNull(source, "source");
        pair(source.length, "source");
        Objects.requireNonNull(edge, "edge");
        pair(edge.length, "edge");
        Objects.requireNonNull(receiver, "receiver");
        pair(receiver.length, "receiver");
        double[] result = calculate("rm_outdoorsound_barrier_path_difference_f32", true, false,
                new MemoryLayout[] {ADDRESS, ADDRESS, ADDRESS}, source, edge, receiver);
        return (float) result[0];
    }

    /** Dimensionless Fresnel number.
     * @param pathDifference path difference
     * @param wavelength wavelength
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double fresnelNumber(double pathDifference, double wavelength) {
        double[] result = calculate("rm_outdoorsound_fresnel_number", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, pathDifference, wavelength);
        return result[0];
    }

    /** Dimensionless Fresnel number.
     * @param pathDifference path difference
     * @param wavelength wavelength
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float fresnelNumber(float pathDifference, float wavelength) {
        double[] result = calculate("rm_outdoorsound_fresnel_number_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, pathDifference, wavelength);
        return (float) result[0];
    }

    /** Barrier attenuation with caller coefficients in decibels.
     * @param pathDifference path difference
     * @param wavelength wavelength
     * @param c2 c2
     * @param c3 c3
     * @param meteorologicalFactor meteorological factor
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double barrierAttenuation(double pathDifference, double wavelength, double c2, double c3, double meteorologicalFactor) {
        double[] result = calculate("rm_outdoorsound_barrier_attenuation", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, pathDifference, wavelength, c2, c3, meteorologicalFactor);
        return result[0];
    }

    /** Barrier attenuation with caller coefficients in decibels.
     * @param pathDifference path difference
     * @param wavelength wavelength
     * @param c2 c2
     * @param c3 c3
     * @param meteorologicalFactor meteorological factor
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float barrierAttenuation(float pathDifference, float wavelength, float c2, float c3, float meteorologicalFactor) {
        double[] result = calculate("rm_outdoorsound_barrier_attenuation_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, pathDifference, wavelength, c2, c3, meteorologicalFactor);
        return (float) result[0];
    }

    /** Kurze-Anderson attenuation in decibels.
     * @param fresnelNumber fresnel number
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double kurzeAndersonAttenuation(double fresnelNumber) {
        double[] result = calculate("rm_outdoorsound_kurze_anderson_attenuation", false, false,
                new MemoryLayout[] {JAVA_DOUBLE}, fresnelNumber);
        return result[0];
    }

    /** Kurze-Anderson attenuation in decibels.
     * @param fresnelNumber fresnel number
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float kurzeAndersonAttenuation(float fresnelNumber) {
        double[] result = calculate("rm_outdoorsound_kurze_anderson_attenuation_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT}, fresnelNumber);
        return (float) result[0];
    }

    /** Receiver level in decibels.
     * @param soundPowerLevel sound power level
     * @param directivityCorrection directivity correction
     * @param attenuations attenuations
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double receiverLevel(double soundPowerLevel, double directivityCorrection, double[] attenuations) {
        Objects.requireNonNull(attenuations, "attenuations");
        double[] result = calculate("rm_outdoorsound_receiver_level", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, ADDRESS, SIZE_T}, soundPowerLevel, directivityCorrection, attenuations, size(attenuations.length));
        return result[0];
    }

    /** Receiver level in decibels.
     * @param soundPowerLevel sound power level
     * @param directivityCorrection directivity correction
     * @param attenuations attenuations
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float receiverLevel(float soundPowerLevel, float directivityCorrection, float[] attenuations) {
        Objects.requireNonNull(attenuations, "attenuations");
        double[] result = calculate("rm_outdoorsound_receiver_level_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, ADDRESS, SIZE_T}, soundPowerLevel, directivityCorrection, attenuations, size(attenuations.length));
        return (float) result[0];
    }

    /** Meteorological correction in decibels.
     * @param c0 c0
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double meteorologicalCorrection(double c0, double sourceHeight, double receiverHeight, double distance) {
        double[] result = calculate("rm_outdoorsound_meteorological_correction", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, c0, sourceHeight, receiverHeight, distance);
        return result[0];
    }

    /** Meteorological correction in decibels.
     * @param c0 c0
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float meteorologicalCorrection(float c0, float sourceHeight, float receiverHeight, float distance) {
        double[] result = calculate("rm_outdoorsound_meteorological_correction_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, c0, sourceHeight, receiverHeight, distance);
        return (float) result[0];
    }

    /** A-weighted band energy sum in decibels.
     * @param bandLevels band levels
     * @param aCorrections a corrections
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double aWeightedLevel(double[] bandLevels, double[] aCorrections) {
        Objects.requireNonNull(bandLevels, "bandLevels");
        Objects.requireNonNull(aCorrections, "aCorrections");
        double[] result = calculate("rm_outdoorsound_a_weighted_level", false, false,
                new MemoryLayout[] {ADDRESS, SIZE_T, ADDRESS, SIZE_T}, bandLevels, size(bandLevels.length), aCorrections, size(aCorrections.length));
        return result[0];
    }

    /** A-weighted band energy sum in decibels.
     * @param bandLevels band levels
     * @param aCorrections a corrections
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float aWeightedLevel(float[] bandLevels, float[] aCorrections) {
        Objects.requireNonNull(bandLevels, "bandLevels");
        Objects.requireNonNull(aCorrections, "aCorrections");
        double[] result = calculate("rm_outdoorsound_a_weighted_level_f32", true, false,
                new MemoryLayout[] {ADDRESS, SIZE_T, ADDRESS, SIZE_T}, bandLevels, size(bandLevels.length), aCorrections, size(aCorrections.length));
        return (float) result[0];
    }

    /** Alternative ground attenuation in decibels.
     * @param meanHeight mean height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double groundAttenuationAlternative(double meanHeight, double distance) {
        double[] result = calculate("rm_outdoorsound_ground_attenuation_alternative", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, meanHeight, distance);
        return result[0];
    }

    /** Alternative ground attenuation in decibels.
     * @param meanHeight mean height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float groundAttenuationAlternative(float meanHeight, float distance) {
        double[] result = calculate("rm_outdoorsound_ground_attenuation_alternative_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, meanHeight, distance);
        return (float) result[0];
    }

    /** Path length difference of the reflected ray in metres.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double pathLengthDifference(double sourceHeight, double receiverHeight, double distance) {
        double[] result = calculate("rm_outdoorsound_path_length_difference", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, sourceHeight, receiverHeight, distance);
        return result[0];
    }

    /** Path length difference of the reflected ray in metres.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float pathLengthDifference(float sourceHeight, float receiverHeight, float distance) {
        double[] result = calculate("rm_outdoorsound_path_length_difference_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, sourceHeight, receiverHeight, distance);
        return (float) result[0];
    }

    /** Cosine of the specular grazing angle.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double specularCosAngle(double sourceHeight, double receiverHeight, double distance) {
        double[] result = calculate("rm_outdoorsound_specular_cos_angle", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, sourceHeight, receiverHeight, distance);
        return result[0];
    }

    /** Cosine of the specular grazing angle.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float specularCosAngle(float sourceHeight, float receiverHeight, float distance) {
        double[] result = calculate("rm_outdoorsound_specular_cos_angle_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, sourceHeight, receiverHeight, distance);
        return (float) result[0];
    }

    /** Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @param wavenumber wavenumber
     * @param reflection reflection; two components
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double twoRayExcessAttenuation(double sourceHeight, double receiverHeight, double distance, double wavenumber, double[] reflection) {
        Objects.requireNonNull(reflection, "reflection");
        pair(reflection.length, "reflection");
        double[] result = calculate("rm_outdoorsound_two_ray_excess_attenuation", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, ADDRESS}, sourceHeight, receiverHeight, distance, wavenumber, reflection);
        return result[0];
    }

    /** Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param distance distance
     * @param wavenumber wavenumber
     * @param reflection reflection; two components
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float twoRayExcessAttenuation(float sourceHeight, float receiverHeight, float distance, float wavenumber, float[] reflection) {
        Objects.requireNonNull(reflection, "reflection");
        pair(reflection.length, "reflection");
        double[] result = calculate("rm_outdoorsound_two_ray_excess_attenuation_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, ADDRESS}, sourceHeight, receiverHeight, distance, wavenumber, reflection);
        return (float) result[0];
    }

    /** Delany-Bazley normalised impedance.
     * @param frequency frequency
     * @param flowResistivity flow resistivity
     * @return real and imaginary components
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static Complex delanyBazleyImpedance(double frequency, double flowResistivity) {
        double[] result = calculate("rm_outdoorsound_delany_bazley_impedance", false, true,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, frequency, flowResistivity);
        return new Complex(result[0], result[1]);
    }

    /** Delany-Bazley normalised impedance.
     * @param frequency frequency
     * @param flowResistivity flow resistivity
     * @return real and imaginary components
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static ComplexF32 delanyBazleyImpedance(float frequency, float flowResistivity) {
        double[] result = calculate("rm_outdoorsound_delany_bazley_impedance_f32", true, true,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, frequency, flowResistivity);
        return new ComplexF32((float) result[0], (float) result[1]);
    }

    /** Plane-wave reflection coefficient; impedance is real part then imaginary part.
     * @param impedance impedance; two components
     * @param cosAngle cos angle
     * @return real and imaginary components
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static Complex planeWaveReflectionCoefficient(double[] impedance, double cosAngle) {
        Objects.requireNonNull(impedance, "impedance");
        pair(impedance.length, "impedance");
        double[] result = calculate("rm_outdoorsound_plane_wave_reflection_coefficient", false, true,
                new MemoryLayout[] {ADDRESS, JAVA_DOUBLE}, impedance, cosAngle);
        return new Complex(result[0], result[1]);
    }

    /** Plane-wave reflection coefficient; impedance is real part then imaginary part.
     * @param impedance impedance; two components
     * @param cosAngle cos angle
     * @return real and imaginary components
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static ComplexF32 planeWaveReflectionCoefficient(float[] impedance, float cosAngle) {
        Objects.requireNonNull(impedance, "impedance");
        pair(impedance.length, "impedance");
        double[] result = calculate("rm_outdoorsound_plane_wave_reflection_coefficient_f32", true, true,
                new MemoryLayout[] {ADDRESS, JAVA_FLOAT}, impedance, cosAngle);
        return new ComplexF32((float) result[0], (float) result[1]);
    }

    /** Ray radius of curvature in metres.
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @param launchAngle launch angle
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double rayRadiusOfCurvature(double soundSpeed, double gradient, double launchAngle) {
        double[] result = calculate("rm_outdoorsound_ray_radius_of_curvature", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, soundSpeed, gradient, launchAngle);
        return result[0];
    }

    /** Ray radius of curvature in metres.
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @param launchAngle launch angle
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float rayRadiusOfCurvature(float soundSpeed, float gradient, float launchAngle) {
        double[] result = calculate("rm_outdoorsound_ray_radius_of_curvature_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, soundSpeed, gradient, launchAngle);
        return (float) result[0];
    }

    /** Ray height in metres.
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @param launchAngle launch angle
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double rayHeight(double soundSpeed, double gradient, double launchAngle, double distance) {
        double[] result = calculate("rm_outdoorsound_ray_height", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, soundSpeed, gradient, launchAngle, distance);
        return result[0];
    }

    /** Ray height in metres.
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @param launchAngle launch angle
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float rayHeight(float soundSpeed, float gradient, float launchAngle, float distance) {
        double[] result = calculate("rm_outdoorsound_ray_height_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, soundSpeed, gradient, launchAngle, distance);
        return (float) result[0];
    }

    /** Shadow zone distance in metres.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double shadowZoneDistance(double sourceHeight, double receiverHeight, double soundSpeed, double gradient) {
        double[] result = calculate("rm_outdoorsound_shadow_zone_distance", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, sourceHeight, receiverHeight, soundSpeed, gradient);
        return result[0];
    }

    /** Shadow zone distance in metres.
     * @param sourceHeight source height
     * @param receiverHeight receiver height
     * @param soundSpeed sound speed
     * @param gradient gradient
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float shadowZoneDistance(float sourceHeight, float receiverHeight, float soundSpeed, float gradient) {
        double[] result = calculate("rm_outdoorsound_shadow_zone_distance_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, sourceHeight, receiverHeight, soundSpeed, gradient);
        return (float) result[0];
    }

    /** Point source sound level in decibels.
     * @param soundPowerLevel sound power level
     * @param directivityFactor directivity factor
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double pointSourceLevel(double soundPowerLevel, double directivityFactor, double distance) {
        double[] result = calculate("rm_outdoorsound_point_source_level", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, soundPowerLevel, directivityFactor, distance);
        return result[0];
    }

    /** Point source sound level in decibels.
     * @param soundPowerLevel sound power level
     * @param directivityFactor directivity factor
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float pointSourceLevel(float soundPowerLevel, float directivityFactor, float distance) {
        double[] result = calculate("rm_outdoorsound_point_source_level_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, soundPowerLevel, directivityFactor, distance);
        return (float) result[0];
    }

    /** Geometric divergence between two distances in decibels.
     * @param referenceDistance reference distance
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double divergenceBetween(double referenceDistance, double distance) {
        double[] result = calculate("rm_outdoorsound_divergence_between", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, referenceDistance, distance);
        return result[0];
    }

    /** Geometric divergence between two distances in decibels.
     * @param referenceDistance reference distance
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float divergenceBetween(float referenceDistance, float distance) {
        double[] result = calculate("rm_outdoorsound_divergence_between_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, referenceDistance, distance);
        return (float) result[0];
    }

    /** Infinite line source level in decibels.
     * @param soundPowerLevel sound power level
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double lineSourceLevel(double soundPowerLevel, double distance) {
        double[] result = calculate("rm_outdoorsound_line_source_level", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE}, soundPowerLevel, distance);
        return result[0];
    }

    /** Infinite line source level in decibels.
     * @param soundPowerLevel sound power level
     * @param distance distance
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float lineSourceLevel(float soundPowerLevel, float distance) {
        double[] result = calculate("rm_outdoorsound_line_source_level_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT}, soundPowerLevel, distance);
        return (float) result[0];
    }

    /** Finite line source level in decibels.
     * @param soundPowerLevel sound power level
     * @param distance distance
     * @param start start
     * @param end end
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static double finiteLineSourceLevel(double soundPowerLevel, double distance, double start, double end) {
        double[] result = calculate("rm_outdoorsound_finite_line_source_level", false, false,
                new MemoryLayout[] {JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE}, soundPowerLevel, distance, start, end);
        return result[0];
    }

    /** Finite line source level in decibels.
     * @param soundPowerLevel sound power level
     * @param distance distance
     * @param start start
     * @param end end
     * @return the calculated value
     * @throws OutdoorSoundException when the C library rejects the calculation
     */
    public static float finiteLineSourceLevel(float soundPowerLevel, float distance, float start, float end) {
        double[] result = calculate("rm_outdoorsound_finite_line_source_level_f32", true, false,
                new MemoryLayout[] {JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT}, soundPowerLevel, distance, start, end);
        return (float) result[0];
    }

    static Object call(String name, FunctionDescriptor descriptor, List<Object> args) {
        return invoke(handle(name, descriptor), args);
    }

    private static MemorySegment copyIn(Arena arena, Object array, boolean single) {
        int length = single ? ((float[]) array).length : ((double[]) array).length;
        long width = single ? Float.BYTES : Double.BYTES;
        MemorySegment segment = arena.allocate(Math.max(1, length) * width, width);
        if (single) MemorySegment.copy((float[]) array, 0, segment, JAVA_FLOAT, 0, length);
        else MemorySegment.copy((double[]) array, 0, segment, JAVA_DOUBLE, 0, length);
        return segment;
    }

    private static UncertainResult[] propagate(String symbol, boolean single, int inputs, int outputs,
                                               Object values, Object stdDevs, Object correlation) {
        Objects.requireNonNull(values, "values");
        Objects.requireNonNull(stdDevs, "stdDevs");
        int valueCount = single ? ((float[]) values).length : ((double[]) values).length;
        int deviationCount = single ? ((float[]) stdDevs).length : ((double[]) stdDevs).length;
        if (valueCount != inputs) throw new IllegalArgumentException("values must have exactly " + inputs + " components");
        if (deviationCount != inputs) throw new IllegalArgumentException("stdDevs must have exactly " + inputs + " components");
        if (correlation != null) {
            int count = single ? ((float[]) correlation).length : ((double[]) correlation).length;
            if (count != inputs * inputs) {
                throw new IllegalArgumentException("correlation must be null or have exactly " + inputs * inputs + " components");
            }
        }
        MethodHandle method = handle(symbol, FunctionDescriptor.of(JAVA_INT,
                ADDRESS, ADDRESS, ADDRESS, ADDRESS, ADDRESS, ADDRESS));
        long width = single ? Float.BYTES : Double.BYTES;
        long stride = single ? 16 : 24;
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment out = arena.allocate(stride * outputs, 8);
            MemorySegment gradient = arena.allocate(width * inputs * outputs, width);
            MemorySegment detail = arena.allocate(208, 8);
            int status = (int) invoke(method, List.of(copyIn(arena, values, single), copyIn(arena, stdDevs, single),
                    correlation == null ? MemorySegment.NULL : copyIn(arena, correlation, single),
                    out, gradient, detail));
            if (status != 0) throw new OutdoorSoundException(detail);
            var results = new UncertainResult[outputs];
            for (int row = 0; row < outputs; row++) {
                long at = row * stride;
                double[] slope = new double[inputs];
                for (int i = 0; i < inputs; i++) {
                    long slot = (row * (long) inputs + i) * width;
                    slope[i] = single ? gradient.get(JAVA_FLOAT, slot) : gradient.get(JAVA_DOUBLE, slot);
                }
                results[row] = single
                        ? new UncertainResult(out.get(JAVA_FLOAT, at), out.get(JAVA_FLOAT, at + 4), out.get(JAVA_INT, at + 8), slope)
                        : new UncertainResult(out.get(JAVA_DOUBLE, at), out.get(JAVA_DOUBLE, at + 8), out.get(JAVA_INT, at + 16), slope);
            }
            return results;
        }
    }

    /** Propagates uncertainty through {@code saturation_pressure_ratio} with double precision numbers.
     * @param values 1 input values, in the order temperature
     * @param stdDevs 1 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult saturationPressureRatioPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_saturation_pressure_ratio_propagate", false, 1, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code saturation_pressure_ratio} with single precision numbers.
     * @param values 1 input values, in the order temperature
     * @param stdDevs 1 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult saturationPressureRatioPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_saturation_pressure_ratio_propagate_f32", true, 1, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code molar_concentration_water_vapour} with double precision numbers.
     * @param values 3 input values, in the order relative_humidity, temperature, pressure
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult molarConcentrationWaterVapourPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_molar_concentration_water_vapour_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code molar_concentration_water_vapour} with single precision numbers.
     * @param values 3 input values, in the order relative_humidity, temperature, pressure
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult molarConcentrationWaterVapourPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_molar_concentration_water_vapour_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_oxygen} with double precision numbers.
     * @param values 2 input values, in the order molar_concentration, pressure
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyOxygenPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_relaxation_frequency_oxygen_propagate", false, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_oxygen} with single precision numbers.
     * @param values 2 input values, in the order molar_concentration, pressure
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyOxygenPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32", true, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_nitrogen} with double precision numbers.
     * @param values 3 input values, in the order molar_concentration, temperature, pressure
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyNitrogenPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_relaxation_frequency_nitrogen_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_nitrogen} with single precision numbers.
     * @param values 3 input values, in the order molar_concentration, temperature, pressure
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyNitrogenPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code attenuation_coefficient} with double precision numbers.
     * @param values 4 input values, in the order frequency, temperature, relative_humidity, pressure
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult attenuationCoefficientPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_attenuation_coefficient_propagate", false, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code attenuation_coefficient} with single precision numbers.
     * @param values 4 input values, in the order frequency, temperature, relative_humidity, pressure
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult attenuationCoefficientPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_attenuation_coefficient_propagate_f32", true, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code fresnel_number} with double precision numbers.
     * @param values 2 input values, in the order path_difference, wavelength
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult fresnelNumberPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_fresnel_number_propagate", false, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code fresnel_number} with single precision numbers.
     * @param values 2 input values, in the order path_difference, wavelength
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult fresnelNumberPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_fresnel_number_propagate_f32", true, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code barrier_attenuation} with double precision numbers.
     * @param values 5 input values, in the order path_difference, wavelength, c2, c3, meteorological_factor
     * @param stdDevs 5 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 5 by 5 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierAttenuationPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_barrier_attenuation_propagate", false, 5, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code barrier_attenuation} with single precision numbers.
     * @param values 5 input values, in the order path_difference, wavelength, c2, c3, meteorological_factor
     * @param stdDevs 5 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 5 by 5 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierAttenuationPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_barrier_attenuation_propagate_f32", true, 5, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code barrier_path_difference} with double precision numbers.
     * @param values 6 input values, in the order source_x, source_y, edge_x, edge_y, receiver_x, receiver_y
     * @param stdDevs 6 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierPathDifferencePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_barrier_path_difference_propagate", false, 6, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code barrier_path_difference} with single precision numbers.
     * @param values 6 input values, in the order source_x, source_y, edge_x, edge_y, receiver_x, receiver_y
     * @param stdDevs 6 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierPathDifferencePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_barrier_path_difference_propagate_f32", true, 6, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code kurze_anderson_attenuation} with double precision numbers.
     * @param values 1 input values, in the order fresnel_number
     * @param stdDevs 1 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult kurzeAndersonAttenuationPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_kurze_anderson_attenuation_propagate", false, 1, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code kurze_anderson_attenuation} with single precision numbers.
     * @param values 1 input values, in the order fresnel_number
     * @param stdDevs 1 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult kurzeAndersonAttenuationPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_kurze_anderson_attenuation_propagate_f32", true, 1, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code meteorological_correction} with double precision numbers.
     * @param values 4 input values, in the order c0, source_height, receiver_height, distance
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult meteorologicalCorrectionPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_meteorological_correction_propagate", false, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code meteorological_correction} with single precision numbers.
     * @param values 4 input values, in the order c0, source_height, receiver_height, distance
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult meteorologicalCorrectionPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_meteorological_correction_propagate_f32", true, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code ground_attenuation_alternative} with double precision numbers.
     * @param values 2 input values, in the order mean_height, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult groundAttenuationAlternativePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ground_attenuation_alternative_propagate", false, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code ground_attenuation_alternative} with single precision numbers.
     * @param values 2 input values, in the order mean_height, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult groundAttenuationAlternativePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ground_attenuation_alternative_propagate_f32", true, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code path_length_difference} with double precision numbers.
     * @param values 3 input values, in the order source_height, receiver_height, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pathLengthDifferencePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_path_length_difference_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code path_length_difference} with single precision numbers.
     * @param values 3 input values, in the order source_height, receiver_height, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pathLengthDifferencePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_path_length_difference_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code specular_cos_angle} with double precision numbers.
     * @param values 3 input values, in the order source_height, receiver_height, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult specularCosAnglePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_specular_cos_angle_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code specular_cos_angle} with single precision numbers.
     * @param values 3 input values, in the order source_height, receiver_height, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult specularCosAnglePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_specular_cos_angle_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code two_ray_excess_attenuation} with double precision numbers.
     * @param values 6 input values, in the order source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im
     * @param stdDevs 6 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult twoRayExcessAttenuationPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_two_ray_excess_attenuation_propagate", false, 6, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code two_ray_excess_attenuation} with single precision numbers.
     * @param values 6 input values, in the order source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im
     * @param stdDevs 6 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult twoRayExcessAttenuationPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_two_ray_excess_attenuation_propagate_f32", true, 6, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code delany_bazley_impedance} with double precision numbers.
     * @param values 2 input values, in the order frequency, flow_resistivity
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the real and imaginary results with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult delanyBazleyImpedancePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_delany_bazley_impedance_propagate", false, 2, 2, values, stdDevs, correlation);
        return new ComplexUncertainResult(r[0], r[1]);
    }

    /** Propagates uncertainty through {@code delany_bazley_impedance} with single precision numbers.
     * @param values 2 input values, in the order frequency, flow_resistivity
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the real and imaginary results with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult delanyBazleyImpedancePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_delany_bazley_impedance_propagate_f32", true, 2, 2, values, stdDevs, correlation);
        return new ComplexUncertainResult(r[0], r[1]);
    }

    /** Propagates uncertainty through {@code plane_wave_reflection_coefficient} with double precision numbers.
     * @param values 3 input values, in the order impedance_re, impedance_im, cos_angle
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the real and imaginary results with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult planeWaveReflectionCoefficientPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_plane_wave_reflection_coefficient_propagate", false, 3, 2, values, stdDevs, correlation);
        return new ComplexUncertainResult(r[0], r[1]);
    }

    /** Propagates uncertainty through {@code plane_wave_reflection_coefficient} with single precision numbers.
     * @param values 3 input values, in the order impedance_re, impedance_im, cos_angle
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the real and imaginary results with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult planeWaveReflectionCoefficientPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32", true, 3, 2, values, stdDevs, correlation);
        return new ComplexUncertainResult(r[0], r[1]);
    }

    /** Propagates uncertainty through {@code ray_radius_of_curvature} with double precision numbers.
     * @param values 3 input values, in the order sound_speed, gradient, launch_angle
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayRadiusOfCurvaturePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ray_radius_of_curvature_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code ray_radius_of_curvature} with single precision numbers.
     * @param values 3 input values, in the order sound_speed, gradient, launch_angle
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayRadiusOfCurvaturePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ray_radius_of_curvature_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code ray_height} with double precision numbers.
     * @param values 4 input values, in the order sound_speed, gradient, launch_angle, distance
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayHeightPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ray_height_propagate", false, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code ray_height} with single precision numbers.
     * @param values 4 input values, in the order sound_speed, gradient, launch_angle, distance
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayHeightPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_ray_height_propagate_f32", true, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code shadow_zone_distance} with double precision numbers.
     * @param values 4 input values, in the order source_height, receiver_height, sound_speed, gradient
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult shadowZoneDistancePropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_shadow_zone_distance_propagate", false, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code shadow_zone_distance} with single precision numbers.
     * @param values 4 input values, in the order source_height, receiver_height, sound_speed, gradient
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult shadowZoneDistancePropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_shadow_zone_distance_propagate_f32", true, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code point_source_level} with double precision numbers.
     * @param values 3 input values, in the order sound_power_level, directivity_factor, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pointSourceLevelPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_point_source_level_propagate", false, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code point_source_level} with single precision numbers.
     * @param values 3 input values, in the order sound_power_level, directivity_factor, distance
     * @param stdDevs 3 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pointSourceLevelPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_point_source_level_propagate_f32", true, 3, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code divergence_between} with double precision numbers.
     * @param values 2 input values, in the order reference_distance, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult divergenceBetweenPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_divergence_between_propagate", false, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code divergence_between} with single precision numbers.
     * @param values 2 input values, in the order reference_distance, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult divergenceBetweenPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_divergence_between_propagate_f32", true, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code line_source_level} with double precision numbers.
     * @param values 2 input values, in the order sound_power_level, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult lineSourceLevelPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_line_source_level_propagate", false, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code line_source_level} with single precision numbers.
     * @param values 2 input values, in the order sound_power_level, distance
     * @param stdDevs 2 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult lineSourceLevelPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_line_source_level_propagate_f32", true, 2, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code finite_line_source_level} with double precision numbers.
     * @param values 4 input values, in the order sound_power_level, distance, start, end
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult finiteLineSourceLevelPropagate(double[] values, double[] stdDevs, double[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_finite_line_source_level_propagate", false, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    /** Propagates uncertainty through {@code finite_line_source_level} with single precision numbers.
     * @param values 4 input values, in the order sound_power_level, distance, start, end
     * @param stdDevs 4 standard deviations, finite and not negative
     * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult finiteLineSourceLevelPropagate(float[] values, float[] stdDevs, float[] correlation) {
        UncertainResult[] r = propagate("rm_outdoorsound_finite_line_source_level_propagate_f32", true, 4, 1, values, stdDevs, correlation);
        return r[0];
    }

    private static final System.Logger LOG = System.getLogger("com.ricemath.outdoorsound");

    private static Measured[] flatten(Object... parts) {
        var list = new ArrayList<Measured>();
        for (Object part : parts) {
            if (part instanceof Measured one) list.add(Objects.requireNonNull(one));
            else for (Measured m : (Measured[]) part) list.add(Objects.requireNonNull(m, "measured input"));
        }
        return list.toArray(new Measured[0]);
    }

    private static Measured[] pair(Measured[] array, String name) {
        Objects.requireNonNull(array, name);
        if (array.length != 2) throw new IllegalArgumentException(name + " must have exactly 2 components");
        return array;
    }

    private static double[] values(Measured[] all) {
        double[] out = new double[all.length];
        for (int i = 0; i < out.length; i++) out[i] = all[i].value();
        return out;
    }

    private static double[] deviations(Measured[] all) {
        double[] out = new double[all.length];
        for (int i = 0; i < out.length; i++) out[i] = all[i].stdDev();
        return out;
    }

    // Adds the input names to the rows and logs one WARNING when any row has a near_limit note.
    private static UncertainResult[] named(String function, String[] names, UncertainResult[] rows) {
        var named = new UncertainResult[rows.length];
        var warnings = new ArrayList<String>();
        for (int i = 0; i < rows.length; i++) {
            named[i] = rows[i].withInputNames(names);
            for (String w : named[i].warnings()) if (!warnings.contains(w)) warnings.add(w);
        }
        if (!warnings.isEmpty()) LOG.log(System.Logger.Level.WARNING, function + ": " + String.join("; ", warnings));
        return named;
    }

    /** Propagates uncertainty through {@code saturation_pressure_ratio}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param temperature measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult saturationPressureRatio(Measured temperature) {
        Measured[] all = flatten(temperature);
        UncertainResult[] rows = named("saturationPressureRatio", new String[] {"temperature"},
                propagate("rm_outdoorsound_saturation_pressure_ratio_propagate", false, 1, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code molar_concentration_water_vapour}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param relativeHumidity measured input
     * @param temperature measured input
     * @param pressure measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult molarConcentrationWaterVapour(Measured relativeHumidity, Measured temperature, Measured pressure) {
        Measured[] all = flatten(relativeHumidity, temperature, pressure);
        UncertainResult[] rows = named("molarConcentrationWaterVapour", new String[] {"relative_humidity", "temperature", "pressure"},
                propagate("rm_outdoorsound_molar_concentration_water_vapour_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_oxygen}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param molarConcentration measured input
     * @param pressure measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyOxygen(Measured molarConcentration, Measured pressure) {
        Measured[] all = flatten(molarConcentration, pressure);
        UncertainResult[] rows = named("relaxationFrequencyOxygen", new String[] {"molar_concentration", "pressure"},
                propagate("rm_outdoorsound_relaxation_frequency_oxygen_propagate", false, 2, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code relaxation_frequency_nitrogen}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param molarConcentration measured input
     * @param temperature measured input
     * @param pressure measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult relaxationFrequencyNitrogen(Measured molarConcentration, Measured temperature, Measured pressure) {
        Measured[] all = flatten(molarConcentration, temperature, pressure);
        UncertainResult[] rows = named("relaxationFrequencyNitrogen", new String[] {"molar_concentration", "temperature", "pressure"},
                propagate("rm_outdoorsound_relaxation_frequency_nitrogen_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code attenuation_coefficient}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param frequency measured input
     * @param temperature measured input
     * @param relativeHumidity measured input
     * @param pressure measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult attenuationCoefficient(Measured frequency, Measured temperature, Measured relativeHumidity, Measured pressure) {
        Measured[] all = flatten(frequency, temperature, relativeHumidity, pressure);
        UncertainResult[] rows = named("attenuationCoefficient", new String[] {"frequency", "temperature", "relative_humidity", "pressure"},
                propagate("rm_outdoorsound_attenuation_coefficient_propagate", false, 4, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code fresnel_number}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param pathDifference measured input
     * @param wavelength measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult fresnelNumber(Measured pathDifference, Measured wavelength) {
        Measured[] all = flatten(pathDifference, wavelength);
        UncertainResult[] rows = named("fresnelNumber", new String[] {"path_difference", "wavelength"},
                propagate("rm_outdoorsound_fresnel_number_propagate", false, 2, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code barrier_attenuation}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param pathDifference measured input
     * @param wavelength measured input
     * @param c2 measured input
     * @param c3 measured input
     * @param meteorologicalFactor measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierAttenuation(Measured pathDifference, Measured wavelength, Measured c2, Measured c3, Measured meteorologicalFactor) {
        Measured[] all = flatten(pathDifference, wavelength, c2, c3, meteorologicalFactor);
        UncertainResult[] rows = named("barrierAttenuation", new String[] {"path_difference", "wavelength", "c2", "c3", "meteorological_factor"},
                propagate("rm_outdoorsound_barrier_attenuation_propagate", false, 5, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code barrier_path_difference}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param source measured input
     * @param edge measured input
     * @param receiver measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult barrierPathDifference(Measured[] source, Measured[] edge, Measured[] receiver) {
        Measured[] all = flatten(pair(source, "source"), pair(edge, "edge"), pair(receiver, "receiver"));
        UncertainResult[] rows = named("barrierPathDifference", new String[] {"source_x", "source_y", "edge_x", "edge_y", "receiver_x", "receiver_y"},
                propagate("rm_outdoorsound_barrier_path_difference_propagate", false, 6, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code kurze_anderson_attenuation}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param fresnelNumber measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult kurzeAndersonAttenuation(Measured fresnelNumber) {
        Measured[] all = flatten(fresnelNumber);
        UncertainResult[] rows = named("kurzeAndersonAttenuation", new String[] {"fresnel_number"},
                propagate("rm_outdoorsound_kurze_anderson_attenuation_propagate", false, 1, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code meteorological_correction}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param c0 measured input
     * @param sourceHeight measured input
     * @param receiverHeight measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult meteorologicalCorrection(Measured c0, Measured sourceHeight, Measured receiverHeight, Measured distance) {
        Measured[] all = flatten(c0, sourceHeight, receiverHeight, distance);
        UncertainResult[] rows = named("meteorologicalCorrection", new String[] {"c0", "source_height", "receiver_height", "distance"},
                propagate("rm_outdoorsound_meteorological_correction_propagate", false, 4, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code ground_attenuation_alternative}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param meanHeight measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult groundAttenuationAlternative(Measured meanHeight, Measured distance) {
        Measured[] all = flatten(meanHeight, distance);
        UncertainResult[] rows = named("groundAttenuationAlternative", new String[] {"mean_height", "distance"},
                propagate("rm_outdoorsound_ground_attenuation_alternative_propagate", false, 2, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code path_length_difference}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param sourceHeight measured input
     * @param receiverHeight measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pathLengthDifference(Measured sourceHeight, Measured receiverHeight, Measured distance) {
        Measured[] all = flatten(sourceHeight, receiverHeight, distance);
        UncertainResult[] rows = named("pathLengthDifference", new String[] {"source_height", "receiver_height", "distance"},
                propagate("rm_outdoorsound_path_length_difference_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code specular_cos_angle}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param sourceHeight measured input
     * @param receiverHeight measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult specularCosAngle(Measured sourceHeight, Measured receiverHeight, Measured distance) {
        Measured[] all = flatten(sourceHeight, receiverHeight, distance);
        UncertainResult[] rows = named("specularCosAngle", new String[] {"source_height", "receiver_height", "distance"},
                propagate("rm_outdoorsound_specular_cos_angle_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code two_ray_excess_attenuation}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param sourceHeight measured input
     * @param receiverHeight measured input
     * @param distance measured input
     * @param wavenumber measured input
     * @param reflection measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult twoRayExcessAttenuation(Measured sourceHeight, Measured receiverHeight, Measured distance, Measured wavenumber, Measured[] reflection) {
        Measured[] all = flatten(sourceHeight, receiverHeight, distance, wavenumber, pair(reflection, "reflection"));
        UncertainResult[] rows = named("twoRayExcessAttenuation", new String[] {"source_height", "receiver_height", "distance", "wavenumber", "reflection_re", "reflection_im"},
                propagate("rm_outdoorsound_two_ray_excess_attenuation_propagate", false, 6, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code delany_bazley_impedance}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param frequency measured input
     * @param flowResistivity measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult delanyBazleyImpedance(Measured frequency, Measured flowResistivity) {
        Measured[] all = flatten(frequency, flowResistivity);
        UncertainResult[] rows = named("delanyBazleyImpedance", new String[] {"frequency", "flow_resistivity"},
                propagate("rm_outdoorsound_delany_bazley_impedance_propagate", false, 2, 2, values(all), deviations(all), null));
        return new ComplexUncertainResult(rows[0], rows[1]);
    }

    /** Propagates uncertainty through {@code plane_wave_reflection_coefficient}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param impedance measured input
     * @param cosAngle measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static ComplexUncertainResult planeWaveReflectionCoefficient(Measured[] impedance, Measured cosAngle) {
        Measured[] all = flatten(pair(impedance, "impedance"), cosAngle);
        UncertainResult[] rows = named("planeWaveReflectionCoefficient", new String[] {"impedance_re", "impedance_im", "cos_angle"},
                propagate("rm_outdoorsound_plane_wave_reflection_coefficient_propagate", false, 3, 2, values(all), deviations(all), null));
        return new ComplexUncertainResult(rows[0], rows[1]);
    }

    /** Propagates uncertainty through {@code ray_radius_of_curvature}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param soundSpeed measured input
     * @param gradient measured input
     * @param launchAngle measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayRadiusOfCurvature(Measured soundSpeed, Measured gradient, Measured launchAngle) {
        Measured[] all = flatten(soundSpeed, gradient, launchAngle);
        UncertainResult[] rows = named("rayRadiusOfCurvature", new String[] {"sound_speed", "gradient", "launch_angle"},
                propagate("rm_outdoorsound_ray_radius_of_curvature_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code ray_height}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param soundSpeed measured input
     * @param gradient measured input
     * @param launchAngle measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult rayHeight(Measured soundSpeed, Measured gradient, Measured launchAngle, Measured distance) {
        Measured[] all = flatten(soundSpeed, gradient, launchAngle, distance);
        UncertainResult[] rows = named("rayHeight", new String[] {"sound_speed", "gradient", "launch_angle", "distance"},
                propagate("rm_outdoorsound_ray_height_propagate", false, 4, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code shadow_zone_distance}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param sourceHeight measured input
     * @param receiverHeight measured input
     * @param soundSpeed measured input
     * @param gradient measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult shadowZoneDistance(Measured sourceHeight, Measured receiverHeight, Measured soundSpeed, Measured gradient) {
        Measured[] all = flatten(sourceHeight, receiverHeight, soundSpeed, gradient);
        UncertainResult[] rows = named("shadowZoneDistance", new String[] {"source_height", "receiver_height", "sound_speed", "gradient"},
                propagate("rm_outdoorsound_shadow_zone_distance_propagate", false, 4, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code point_source_level}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param soundPowerLevel measured input
     * @param directivityFactor measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult pointSourceLevel(Measured soundPowerLevel, Measured directivityFactor, Measured distance) {
        Measured[] all = flatten(soundPowerLevel, directivityFactor, distance);
        UncertainResult[] rows = named("pointSourceLevel", new String[] {"sound_power_level", "directivity_factor", "distance"},
                propagate("rm_outdoorsound_point_source_level_propagate", false, 3, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code divergence_between}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param referenceDistance measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult divergenceBetween(Measured referenceDistance, Measured distance) {
        Measured[] all = flatten(referenceDistance, distance);
        UncertainResult[] rows = named("divergenceBetween", new String[] {"reference_distance", "distance"},
                propagate("rm_outdoorsound_divergence_between_propagate", false, 2, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code line_source_level}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param soundPowerLevel measured input
     * @param distance measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult lineSourceLevel(Measured soundPowerLevel, Measured distance) {
        Measured[] all = flatten(soundPowerLevel, distance);
        UncertainResult[] rows = named("lineSourceLevel", new String[] {"sound_power_level", "distance"},
                propagate("rm_outdoorsound_line_source_level_propagate", false, 2, 1, values(all), deviations(all), null));
        return rows[0];
    }

    /** Propagates uncertainty through {@code finite_line_source_level}; same name and input order as the plain call.
     * A near_limit note is exposed by {@code warnings()} and {@code toString()} of the result and logged once at WARNING.
     * An array argument takes two measured components.
     * @param soundPowerLevel measured input
     * @param distance measured input
     * @param start measured input
     * @param end measured input
     * @return the result with its gradient
     * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
     */
    public static UncertainResult finiteLineSourceLevel(Measured soundPowerLevel, Measured distance, Measured start, Measured end) {
        Measured[] all = flatten(soundPowerLevel, distance, start, end);
        UncertainResult[] rows = named("finiteLineSourceLevel", new String[] {"sound_power_level", "distance", "start", "end"},
                propagate("rm_outdoorsound_finite_line_source_level_propagate", false, 4, 1, values(all), deviations(all), null));
        return rows[0];
    }
}
