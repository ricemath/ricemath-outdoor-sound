// DO NOT EDIT: written by tools/gen_swift.py from the C headers.
// Plain calls with numbers.
import CRiceMathOutdoorSound

extension OutdoorSound {
    /// Saturation pressure ratio at temperature in kelvin.
    public static func saturationPressureRatio(temperature: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_saturation_pressure_ratio(temperature, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Saturation pressure ratio at temperature in kelvin.
    @_disfavoredOverload
    public static func saturationPressureRatio(temperature: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_saturation_pressure_ratio_f32(temperature, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Water vapour molar concentration in percent.
    public static func molarConcentrationWaterVapour(relativeHumidity: Double, temperature: Double, pressure: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_molar_concentration_water_vapour(relativeHumidity, temperature, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Water vapour molar concentration in percent.
    @_disfavoredOverload
    public static func molarConcentrationWaterVapour(relativeHumidity: Float, temperature: Float, pressure: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_molar_concentration_water_vapour_f32(relativeHumidity, temperature, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Oxygen relaxation frequency in hertz.
    public static func relaxationFrequencyOxygen(molarConcentration: Double, pressure: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_oxygen(molarConcentration, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Oxygen relaxation frequency in hertz.
    @_disfavoredOverload
    public static func relaxationFrequencyOxygen(molarConcentration: Float, pressure: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_oxygen_f32(molarConcentration, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Nitrogen relaxation frequency in hertz.
    public static func relaxationFrequencyNitrogen(molarConcentration: Double, temperature: Double, pressure: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_nitrogen(molarConcentration, temperature, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Nitrogen relaxation frequency in hertz.
    @_disfavoredOverload
    public static func relaxationFrequencyNitrogen(molarConcentration: Float, temperature: Float, pressure: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_nitrogen_f32(molarConcentration, temperature, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Atmospheric attenuation coefficient in dB/m.
    public static func attenuationCoefficient(frequency: Double, temperature: Double, relativeHumidity: Double, pressure: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_attenuation_coefficient(frequency, temperature, relativeHumidity, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Atmospheric attenuation coefficient in dB/m.
    @_disfavoredOverload
    public static func attenuationCoefficient(frequency: Float, temperature: Float, relativeHumidity: Float, pressure: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_attenuation_coefficient_f32(frequency, temperature, relativeHumidity, pressure, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Signed path difference over a thin barrier edge.
    public static func barrierPathDifference(source: [Double], edge: [Double], receiver: [Double]) throws -> Double {
        try requireCount(source, 2, "source")
        try requireCount(edge, 2, "edge")
        try requireCount(receiver, 2, "receiver")
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_path_difference(source, edge, receiver, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Signed path difference over a thin barrier edge.
    @_disfavoredOverload
    public static func barrierPathDifference(source: [Float], edge: [Float], receiver: [Float]) throws -> Float {
        try requireCount(source, 2, "source")
        try requireCount(edge, 2, "edge")
        try requireCount(receiver, 2, "receiver")
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_path_difference_f32(source, edge, receiver, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Dimensionless Fresnel number.
    public static func fresnelNumber(pathDifference: Double, wavelength: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_fresnel_number(pathDifference, wavelength, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Dimensionless Fresnel number.
    @_disfavoredOverload
    public static func fresnelNumber(pathDifference: Float, wavelength: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_fresnel_number_f32(pathDifference, wavelength, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Barrier attenuation with caller coefficients in decibels.
    public static func barrierAttenuation(pathDifference: Double, wavelength: Double, c2: Double, c3: Double, meteorologicalFactor: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_attenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Barrier attenuation with caller coefficients in decibels.
    @_disfavoredOverload
    public static func barrierAttenuation(pathDifference: Float, wavelength: Float, c2: Float, c3: Float, meteorologicalFactor: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_attenuation_f32(pathDifference, wavelength, c2, c3, meteorologicalFactor, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Kurze-Anderson attenuation in decibels.
    public static func kurzeAndersonAttenuation(fresnelNumber: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_kurze_anderson_attenuation(fresnelNumber, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Kurze-Anderson attenuation in decibels.
    @_disfavoredOverload
    public static func kurzeAndersonAttenuation(fresnelNumber: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_kurze_anderson_attenuation_f32(fresnelNumber, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Receiver level in decibels.
    public static func receiverLevel(soundPowerLevel: Double, directivityCorrection: Double, attenuations: [Double]) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_receiver_level(soundPowerLevel, directivityCorrection, attenuations, attenuations.count, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Receiver level in decibels.
    @_disfavoredOverload
    public static func receiverLevel(soundPowerLevel: Float, directivityCorrection: Float, attenuations: [Float]) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_receiver_level_f32(soundPowerLevel, directivityCorrection, attenuations, attenuations.count, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Meteorological correction in decibels.
    public static func meteorologicalCorrection(c0: Double, sourceHeight: Double, receiverHeight: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_meteorological_correction(c0, sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Meteorological correction in decibels.
    @_disfavoredOverload
    public static func meteorologicalCorrection(c0: Float, sourceHeight: Float, receiverHeight: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_meteorological_correction_f32(c0, sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// A-weighted band energy sum in decibels.
    public static func aWeightedLevel(bandLevels: [Double], aCorrections: [Double]) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_a_weighted_level(bandLevels, bandLevels.count, aCorrections, aCorrections.count, &out, &detail)
        try check(code, detail)
        return out
    }

    /// A-weighted band energy sum in decibels.
    @_disfavoredOverload
    public static func aWeightedLevel(bandLevels: [Float], aCorrections: [Float]) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_a_weighted_level_f32(bandLevels, bandLevels.count, aCorrections, aCorrections.count, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Alternative ground attenuation in decibels.
    public static func groundAttenuationAlternative(meanHeight: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ground_attenuation_alternative(meanHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Alternative ground attenuation in decibels.
    @_disfavoredOverload
    public static func groundAttenuationAlternative(meanHeight: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ground_attenuation_alternative_f32(meanHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Path length difference of the reflected ray in metres.
    public static func pathLengthDifference(sourceHeight: Double, receiverHeight: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_path_length_difference(sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Path length difference of the reflected ray in metres.
    @_disfavoredOverload
    public static func pathLengthDifference(sourceHeight: Float, receiverHeight: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_path_length_difference_f32(sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Cosine of the specular grazing angle.
    public static func specularCosAngle(sourceHeight: Double, receiverHeight: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_specular_cos_angle(sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Cosine of the specular grazing angle.
    @_disfavoredOverload
    public static func specularCosAngle(sourceHeight: Float, receiverHeight: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_specular_cos_angle_f32(sourceHeight, receiverHeight, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
    public static func twoRayExcessAttenuation(sourceHeight: Double, receiverHeight: Double, distance: Double, wavenumber: Double, reflection: [Double]) throws -> Double {
        try requireCount(reflection, 2, "reflection")
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_two_ray_excess_attenuation(sourceHeight, receiverHeight, distance, wavenumber, reflection, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
    @_disfavoredOverload
    public static func twoRayExcessAttenuation(sourceHeight: Float, receiverHeight: Float, distance: Float, wavenumber: Float, reflection: [Float]) throws -> Float {
        try requireCount(reflection, 2, "reflection")
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_two_ray_excess_attenuation_f32(sourceHeight, receiverHeight, distance, wavenumber, reflection, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Delany-Bazley normalised impedance.
    public static func delanyBazleyImpedance(frequency: Double, flowResistivity: Double) throws -> Complex {
        var out = rm_outdoorsound_complex()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_delany_bazley_impedance(frequency, flowResistivity, &out, &detail)
        try check(code, detail)
        return Complex(out)
    }

    /// Delany-Bazley normalised impedance.
    @_disfavoredOverload
    public static func delanyBazleyImpedance(frequency: Float, flowResistivity: Float) throws -> ComplexF32 {
        var out = rm_outdoorsound_complex_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_delany_bazley_impedance_f32(frequency, flowResistivity, &out, &detail)
        try check(code, detail)
        return ComplexF32(out)
    }

    /// Plane-wave reflection coefficient; impedance is real part then imaginary part.
    public static func planeWaveReflectionCoefficient(impedance: [Double], cosAngle: Double) throws -> Complex {
        try requireCount(impedance, 2, "impedance")
        var out = rm_outdoorsound_complex()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_plane_wave_reflection_coefficient(impedance, cosAngle, &out, &detail)
        try check(code, detail)
        return Complex(out)
    }

    /// Plane-wave reflection coefficient; impedance is real part then imaginary part.
    @_disfavoredOverload
    public static func planeWaveReflectionCoefficient(impedance: [Float], cosAngle: Float) throws -> ComplexF32 {
        try requireCount(impedance, 2, "impedance")
        var out = rm_outdoorsound_complex_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_plane_wave_reflection_coefficient_f32(impedance, cosAngle, &out, &detail)
        try check(code, detail)
        return ComplexF32(out)
    }

    /// Ray radius of curvature in metres.
    public static func rayRadiusOfCurvature(soundSpeed: Double, gradient: Double, launchAngle: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_radius_of_curvature(soundSpeed, gradient, launchAngle, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Ray radius of curvature in metres.
    @_disfavoredOverload
    public static func rayRadiusOfCurvature(soundSpeed: Float, gradient: Float, launchAngle: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_radius_of_curvature_f32(soundSpeed, gradient, launchAngle, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Ray height in metres.
    public static func rayHeight(soundSpeed: Double, gradient: Double, launchAngle: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_height(soundSpeed, gradient, launchAngle, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Ray height in metres.
    @_disfavoredOverload
    public static func rayHeight(soundSpeed: Float, gradient: Float, launchAngle: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_height_f32(soundSpeed, gradient, launchAngle, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Shadow zone distance in metres.
    public static func shadowZoneDistance(sourceHeight: Double, receiverHeight: Double, soundSpeed: Double, gradient: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_shadow_zone_distance(sourceHeight, receiverHeight, soundSpeed, gradient, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Shadow zone distance in metres.
    @_disfavoredOverload
    public static func shadowZoneDistance(sourceHeight: Float, receiverHeight: Float, soundSpeed: Float, gradient: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_shadow_zone_distance_f32(sourceHeight, receiverHeight, soundSpeed, gradient, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Point source sound level in decibels.
    public static func pointSourceLevel(soundPowerLevel: Double, directivityFactor: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_point_source_level(soundPowerLevel, directivityFactor, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Point source sound level in decibels.
    @_disfavoredOverload
    public static func pointSourceLevel(soundPowerLevel: Float, directivityFactor: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_point_source_level_f32(soundPowerLevel, directivityFactor, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Geometric divergence between two distances in decibels.
    public static func divergenceBetween(referenceDistance: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_divergence_between(referenceDistance, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Geometric divergence between two distances in decibels.
    @_disfavoredOverload
    public static func divergenceBetween(referenceDistance: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_divergence_between_f32(referenceDistance, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Infinite line source level in decibels.
    public static func lineSourceLevel(soundPowerLevel: Double, distance: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_line_source_level(soundPowerLevel, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Infinite line source level in decibels.
    @_disfavoredOverload
    public static func lineSourceLevel(soundPowerLevel: Float, distance: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_line_source_level_f32(soundPowerLevel, distance, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Finite line source level in decibels.
    public static func finiteLineSourceLevel(soundPowerLevel: Double, distance: Double, start: Double, end: Double) throws -> Double {
        var out: Double = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_finite_line_source_level(soundPowerLevel, distance, start, end, &out, &detail)
        try check(code, detail)
        return out
    }

    /// Finite line source level in decibels.
    @_disfavoredOverload
    public static func finiteLineSourceLevel(soundPowerLevel: Float, distance: Float, start: Float, end: Float) throws -> Float {
        var out: Float = 0
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_finite_line_source_level_f32(soundPowerLevel, distance, start, end, &out, &detail)
        try check(code, detail)
        return out
    }
}
