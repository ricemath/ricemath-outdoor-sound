// DO NOT EDIT: written by tools/gen_swift.py from the C headers.
// Calls with measured inputs.
import CRiceMathOutdoorSound

extension OutdoorSound {
    /// Measured form of `saturation_pressure_ratio`: standard deviation and note.
    public static func saturationPressureRatio(temperature: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_saturation_pressure_ratio_u(temperature.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `saturation_pressure_ratio`: standard deviation and note.
    public static func saturationPressureRatio(temperature: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_saturation_pressure_ratio_f32_u(temperature.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `molar_concentration_water_vapour`: standard deviation and note.
    public static func molarConcentrationWaterVapour(relativeHumidity: Measured, temperature: Measured, pressure: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_molar_concentration_water_vapour_u(relativeHumidity.c, temperature.c, pressure.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `molar_concentration_water_vapour`: standard deviation and note.
    public static func molarConcentrationWaterVapour(relativeHumidity: MeasuredF32, temperature: MeasuredF32, pressure: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_molar_concentration_water_vapour_f32_u(relativeHumidity.c, temperature.c, pressure.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `relaxation_frequency_oxygen`: standard deviation and note.
    public static func relaxationFrequencyOxygen(molarConcentration: Measured, pressure: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_relaxation_frequency_oxygen_u(molarConcentration.c, pressure.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `relaxation_frequency_oxygen`: standard deviation and note.
    public static func relaxationFrequencyOxygen(molarConcentration: MeasuredF32, pressure: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_relaxation_frequency_oxygen_f32_u(molarConcentration.c, pressure.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `relaxation_frequency_nitrogen`: standard deviation and note.
    public static func relaxationFrequencyNitrogen(molarConcentration: Measured, temperature: Measured, pressure: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_relaxation_frequency_nitrogen_u(molarConcentration.c, temperature.c, pressure.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `relaxation_frequency_nitrogen`: standard deviation and note.
    public static func relaxationFrequencyNitrogen(molarConcentration: MeasuredF32, temperature: MeasuredF32, pressure: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_relaxation_frequency_nitrogen_f32_u(molarConcentration.c, temperature.c, pressure.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `attenuation_coefficient`: standard deviation and note.
    public static func attenuationCoefficient(frequency: Measured, temperature: Measured, relativeHumidity: Measured, pressure: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_attenuation_coefficient_u(frequency.c, temperature.c, relativeHumidity.c, pressure.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `attenuation_coefficient`: standard deviation and note.
    public static func attenuationCoefficient(frequency: MeasuredF32, temperature: MeasuredF32, relativeHumidity: MeasuredF32, pressure: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_attenuation_coefficient_f32_u(frequency.c, temperature.c, relativeHumidity.c, pressure.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `fresnel_number`: standard deviation and note.
    public static func fresnelNumber(pathDifference: Measured, wavelength: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_fresnel_number_u(pathDifference.c, wavelength.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `fresnel_number`: standard deviation and note.
    public static func fresnelNumber(pathDifference: MeasuredF32, wavelength: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_fresnel_number_f32_u(pathDifference.c, wavelength.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `barrier_attenuation`: standard deviation and note.
    public static func barrierAttenuation(pathDifference: Measured, wavelength: Measured, c2: Measured, c3: Measured, meteorologicalFactor: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_barrier_attenuation_u(pathDifference.c, wavelength.c, c2.c, c3.c, meteorologicalFactor.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `barrier_attenuation`: standard deviation and note.
    public static func barrierAttenuation(pathDifference: MeasuredF32, wavelength: MeasuredF32, c2: MeasuredF32, c3: MeasuredF32, meteorologicalFactor: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_barrier_attenuation_f32_u(pathDifference.c, wavelength.c, c2.c, c3.c, meteorologicalFactor.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `barrier_path_difference`: standard deviation and note.
    public static func barrierPathDifference(source: MeasuredComplex, edge: MeasuredComplex, receiver: MeasuredComplex) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_barrier_path_difference_u([source.c], [edge.c], [receiver.c], &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `barrier_path_difference`: standard deviation and note.
    public static func barrierPathDifference(source: MeasuredComplexF32, edge: MeasuredComplexF32, receiver: MeasuredComplexF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_barrier_path_difference_f32_u([source.c], [edge.c], [receiver.c], &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `kurze_anderson_attenuation`: standard deviation and note.
    public static func kurzeAndersonAttenuation(fresnelNumber: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_kurze_anderson_attenuation_u(fresnelNumber.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `kurze_anderson_attenuation`: standard deviation and note.
    public static func kurzeAndersonAttenuation(fresnelNumber: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_kurze_anderson_attenuation_f32_u(fresnelNumber.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `meteorological_correction`: standard deviation and note.
    public static func meteorologicalCorrection(c0: Measured, sourceHeight: Measured, receiverHeight: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_meteorological_correction_u(c0.c, sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `meteorological_correction`: standard deviation and note.
    public static func meteorologicalCorrection(c0: MeasuredF32, sourceHeight: MeasuredF32, receiverHeight: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_meteorological_correction_f32_u(c0.c, sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `ground_attenuation_alternative`: standard deviation and note.
    public static func groundAttenuationAlternative(meanHeight: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ground_attenuation_alternative_u(meanHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `ground_attenuation_alternative`: standard deviation and note.
    public static func groundAttenuationAlternative(meanHeight: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ground_attenuation_alternative_f32_u(meanHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `path_length_difference`: standard deviation and note.
    public static func pathLengthDifference(sourceHeight: Measured, receiverHeight: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_path_length_difference_u(sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `path_length_difference`: standard deviation and note.
    public static func pathLengthDifference(sourceHeight: MeasuredF32, receiverHeight: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_path_length_difference_f32_u(sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `specular_cos_angle`: standard deviation and note.
    public static func specularCosAngle(sourceHeight: Measured, receiverHeight: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_specular_cos_angle_u(sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `specular_cos_angle`: standard deviation and note.
    public static func specularCosAngle(sourceHeight: MeasuredF32, receiverHeight: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_specular_cos_angle_f32_u(sourceHeight.c, receiverHeight.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `two_ray_excess_attenuation`: standard deviation and note.
    public static func twoRayExcessAttenuation(sourceHeight: Measured, receiverHeight: Measured, distance: Measured, wavenumber: Measured, reflection: MeasuredComplex) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_two_ray_excess_attenuation_u(sourceHeight.c, receiverHeight.c, distance.c, wavenumber.c, [reflection.c], &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `two_ray_excess_attenuation`: standard deviation and note.
    public static func twoRayExcessAttenuation(sourceHeight: MeasuredF32, receiverHeight: MeasuredF32, distance: MeasuredF32, wavenumber: MeasuredF32, reflection: MeasuredComplexF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_two_ray_excess_attenuation_f32_u(sourceHeight.c, receiverHeight.c, distance.c, wavenumber.c, [reflection.c], &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `delany_bazley_impedance`: standard deviation and note.
    public static func delanyBazleyImpedance(frequency: Measured, flowResistivity: Measured) throws -> UncertainComplex {
        var out = rm_outdoorsound_uncertain_complex()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_delany_bazley_impedance_u(frequency.c, flowResistivity.c, &out, &detail)
        try check(code, detail)
        return UncertainComplex(out)
    }

    /// Measured form of `delany_bazley_impedance`: standard deviation and note.
    public static func delanyBazleyImpedance(frequency: MeasuredF32, flowResistivity: MeasuredF32) throws -> UncertainComplexF32 {
        var out = rm_outdoorsound_uncertain_complex_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_delany_bazley_impedance_f32_u(frequency.c, flowResistivity.c, &out, &detail)
        try check(code, detail)
        return UncertainComplexF32(out)
    }

    /// Measured form of `plane_wave_reflection_coefficient`: standard deviation and note.
    public static func planeWaveReflectionCoefficient(impedance: MeasuredComplex, cosAngle: Measured) throws -> UncertainComplex {
        var out = rm_outdoorsound_uncertain_complex()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_plane_wave_reflection_coefficient_u([impedance.c], cosAngle.c, &out, &detail)
        try check(code, detail)
        return UncertainComplex(out)
    }

    /// Measured form of `plane_wave_reflection_coefficient`: standard deviation and note.
    public static func planeWaveReflectionCoefficient(impedance: MeasuredComplexF32, cosAngle: MeasuredF32) throws -> UncertainComplexF32 {
        var out = rm_outdoorsound_uncertain_complex_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u([impedance.c], cosAngle.c, &out, &detail)
        try check(code, detail)
        return UncertainComplexF32(out)
    }

    /// Measured form of `ray_radius_of_curvature`: standard deviation and note.
    public static func rayRadiusOfCurvature(soundSpeed: Measured, gradient: Measured, launchAngle: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ray_radius_of_curvature_u(soundSpeed.c, gradient.c, launchAngle.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `ray_radius_of_curvature`: standard deviation and note.
    public static func rayRadiusOfCurvature(soundSpeed: MeasuredF32, gradient: MeasuredF32, launchAngle: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ray_radius_of_curvature_f32_u(soundSpeed.c, gradient.c, launchAngle.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `ray_height`: standard deviation and note.
    public static func rayHeight(soundSpeed: Measured, gradient: Measured, launchAngle: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ray_height_u(soundSpeed.c, gradient.c, launchAngle.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `ray_height`: standard deviation and note.
    public static func rayHeight(soundSpeed: MeasuredF32, gradient: MeasuredF32, launchAngle: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_ray_height_f32_u(soundSpeed.c, gradient.c, launchAngle.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `shadow_zone_distance`: standard deviation and note.
    public static func shadowZoneDistance(sourceHeight: Measured, receiverHeight: Measured, soundSpeed: Measured, gradient: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_shadow_zone_distance_u(sourceHeight.c, receiverHeight.c, soundSpeed.c, gradient.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `shadow_zone_distance`: standard deviation and note.
    public static func shadowZoneDistance(sourceHeight: MeasuredF32, receiverHeight: MeasuredF32, soundSpeed: MeasuredF32, gradient: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_shadow_zone_distance_f32_u(sourceHeight.c, receiverHeight.c, soundSpeed.c, gradient.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `point_source_level`: standard deviation and note.
    public static func pointSourceLevel(soundPowerLevel: Measured, directivityFactor: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_point_source_level_u(soundPowerLevel.c, directivityFactor.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `point_source_level`: standard deviation and note.
    public static func pointSourceLevel(soundPowerLevel: MeasuredF32, directivityFactor: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_point_source_level_f32_u(soundPowerLevel.c, directivityFactor.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `divergence_between`: standard deviation and note.
    public static func divergenceBetween(referenceDistance: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_divergence_between_u(referenceDistance.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `divergence_between`: standard deviation and note.
    public static func divergenceBetween(referenceDistance: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_divergence_between_f32_u(referenceDistance.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `line_source_level`: standard deviation and note.
    public static func lineSourceLevel(soundPowerLevel: Measured, distance: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_line_source_level_u(soundPowerLevel.c, distance.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `line_source_level`: standard deviation and note.
    public static func lineSourceLevel(soundPowerLevel: MeasuredF32, distance: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_line_source_level_f32_u(soundPowerLevel.c, distance.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }

    /// Measured form of `finite_line_source_level`: standard deviation and note.
    public static func finiteLineSourceLevel(soundPowerLevel: Measured, distance: Measured, start: Measured, end: Measured) throws -> Uncertain {
        var out = rm_outdoorsound_uncertain()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_finite_line_source_level_u(soundPowerLevel.c, distance.c, start.c, end.c, &out, &detail)
        try check(code, detail)
        return Uncertain(out)
    }

    /// Measured form of `finite_line_source_level`: standard deviation and note.
    public static func finiteLineSourceLevel(soundPowerLevel: MeasuredF32, distance: MeasuredF32, start: MeasuredF32, end: MeasuredF32) throws -> UncertainF32 {
        var out = rm_outdoorsound_uncertain_f32()
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoor_sound_finite_line_source_level_f32_u(soundPowerLevel.c, distance.c, start.c, end.c, &out, &detail)
        try check(code, detail)
        return UncertainF32(out)
    }
}
