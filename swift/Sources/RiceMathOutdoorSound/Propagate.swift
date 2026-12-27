// DO NOT EDIT: written by tools/gen_swift.py from the C headers.
// Propagate calls with a correlation matrix.
import CRiceMathOutdoorSound

extension OutdoorSound {
    /// Propagate standard deviations through `saturation_pressure_ratio`: 1 inputs.
    public static func saturationPressureRatioPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 1, "values")
        try requireCount(stdDevs, 1, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 1, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 1)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_saturation_pressure_ratio_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `saturation_pressure_ratio`: 1 inputs.
    @_disfavoredOverload
    public static func saturationPressureRatioPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 1, "values")
        try requireCount(stdDevs, 1, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 1, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 1)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_saturation_pressure_ratio_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `molar_concentration_water_vapour`: 3 inputs.
    public static func molarConcentrationWaterVapourPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_molar_concentration_water_vapour_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `molar_concentration_water_vapour`: 3 inputs.
    @_disfavoredOverload
    public static func molarConcentrationWaterVapourPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_molar_concentration_water_vapour_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `relaxation_frequency_oxygen`: 2 inputs.
    public static func relaxationFrequencyOxygenPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_oxygen_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `relaxation_frequency_oxygen`: 2 inputs.
    @_disfavoredOverload
    public static func relaxationFrequencyOxygenPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `relaxation_frequency_nitrogen`: 3 inputs.
    public static func relaxationFrequencyNitrogenPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_nitrogen_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `relaxation_frequency_nitrogen`: 3 inputs.
    @_disfavoredOverload
    public static func relaxationFrequencyNitrogenPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `attenuation_coefficient`: 4 inputs.
    public static func attenuationCoefficientPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_attenuation_coefficient_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `attenuation_coefficient`: 4 inputs.
    @_disfavoredOverload
    public static func attenuationCoefficientPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_attenuation_coefficient_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `fresnel_number`: 2 inputs.
    public static func fresnelNumberPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_fresnel_number_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `fresnel_number`: 2 inputs.
    @_disfavoredOverload
    public static func fresnelNumberPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_fresnel_number_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `barrier_attenuation`: 5 inputs.
    public static func barrierAttenuationPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 5, "values")
        try requireCount(stdDevs, 5, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 25, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 5)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_attenuation_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `barrier_attenuation`: 5 inputs.
    @_disfavoredOverload
    public static func barrierAttenuationPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 5, "values")
        try requireCount(stdDevs, 5, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 25, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 5)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_attenuation_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `barrier_path_difference`: 6 inputs.
    public static func barrierPathDifferencePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 6, "values")
        try requireCount(stdDevs, 6, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 36, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_path_difference_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `barrier_path_difference`: 6 inputs.
    @_disfavoredOverload
    public static func barrierPathDifferencePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 6, "values")
        try requireCount(stdDevs, 6, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 36, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_barrier_path_difference_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `kurze_anderson_attenuation`: 1 inputs.
    public static func kurzeAndersonAttenuationPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 1, "values")
        try requireCount(stdDevs, 1, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 1, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 1)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_kurze_anderson_attenuation_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `kurze_anderson_attenuation`: 1 inputs.
    @_disfavoredOverload
    public static func kurzeAndersonAttenuationPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 1, "values")
        try requireCount(stdDevs, 1, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 1, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 1)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_kurze_anderson_attenuation_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `meteorological_correction`: 4 inputs.
    public static func meteorologicalCorrectionPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_meteorological_correction_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `meteorological_correction`: 4 inputs.
    @_disfavoredOverload
    public static func meteorologicalCorrectionPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_meteorological_correction_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ground_attenuation_alternative`: 2 inputs.
    public static func groundAttenuationAlternativePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ground_attenuation_alternative_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ground_attenuation_alternative`: 2 inputs.
    @_disfavoredOverload
    public static func groundAttenuationAlternativePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ground_attenuation_alternative_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `path_length_difference`: 3 inputs.
    public static func pathLengthDifferencePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_path_length_difference_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `path_length_difference`: 3 inputs.
    @_disfavoredOverload
    public static func pathLengthDifferencePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_path_length_difference_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `specular_cos_angle`: 3 inputs.
    public static func specularCosAnglePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_specular_cos_angle_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `specular_cos_angle`: 3 inputs.
    @_disfavoredOverload
    public static func specularCosAnglePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_specular_cos_angle_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `two_ray_excess_attenuation`: 6 inputs.
    public static func twoRayExcessAttenuationPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 6, "values")
        try requireCount(stdDevs, 6, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 36, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_two_ray_excess_attenuation_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `two_ray_excess_attenuation`: 6 inputs.
    @_disfavoredOverload
    public static func twoRayExcessAttenuationPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 6, "values")
        try requireCount(stdDevs, 6, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 36, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_two_ray_excess_attenuation_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `delany_bazley_impedance`: 2 inputs.
    public static func delanyBazleyImpedancePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 2)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_delany_bazley_impedance_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `delany_bazley_impedance`: 2 inputs.
    @_disfavoredOverload
    public static func delanyBazleyImpedancePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 2)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_delany_bazley_impedance_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `plane_wave_reflection_coefficient`: 3 inputs.
    public static func planeWaveReflectionCoefficientPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 2)
        var gradient = [Double](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_plane_wave_reflection_coefficient_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `plane_wave_reflection_coefficient`: 3 inputs.
    @_disfavoredOverload
    public static func planeWaveReflectionCoefficientPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 2)
        var gradient = [Float](repeating: 0, count: 6)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ray_radius_of_curvature`: 3 inputs.
    public static func rayRadiusOfCurvaturePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_radius_of_curvature_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ray_radius_of_curvature`: 3 inputs.
    @_disfavoredOverload
    public static func rayRadiusOfCurvaturePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_radius_of_curvature_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ray_height`: 4 inputs.
    public static func rayHeightPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_height_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `ray_height`: 4 inputs.
    @_disfavoredOverload
    public static func rayHeightPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_ray_height_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `shadow_zone_distance`: 4 inputs.
    public static func shadowZoneDistancePropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_shadow_zone_distance_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `shadow_zone_distance`: 4 inputs.
    @_disfavoredOverload
    public static func shadowZoneDistancePropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_shadow_zone_distance_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `point_source_level`: 3 inputs.
    public static func pointSourceLevelPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_point_source_level_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `point_source_level`: 3 inputs.
    @_disfavoredOverload
    public static func pointSourceLevelPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 3, "values")
        try requireCount(stdDevs, 3, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 9, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 3)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_point_source_level_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `divergence_between`: 2 inputs.
    public static func divergenceBetweenPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_divergence_between_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `divergence_between`: 2 inputs.
    @_disfavoredOverload
    public static func divergenceBetweenPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_divergence_between_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `line_source_level`: 2 inputs.
    public static func lineSourceLevelPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_line_source_level_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `line_source_level`: 2 inputs.
    @_disfavoredOverload
    public static func lineSourceLevelPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 2, "values")
        try requireCount(stdDevs, 2, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 4, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 2)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_line_source_level_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }

    /// Propagate standard deviations through `finite_line_source_level`: 4 inputs.
    public static func finiteLineSourceLevelPropagate(values: [Double],
        stdDevs: [Double], correlation: [Double]? = nil) throws -> Propagated {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain](repeating: .init(), count: 1)
        var gradient = [Double](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_finite_line_source_level_propagate(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return Propagated(values: out.map(Uncertain.init), gradient: gradient)
    }

    /// Propagate standard deviations through `finite_line_source_level`: 4 inputs.
    @_disfavoredOverload
    public static func finiteLineSourceLevelPropagate(values: [Float],
        stdDevs: [Float], correlation: [Float]? = nil) throws -> PropagatedF32 {
        try requireCount(values, 4, "values")
        try requireCount(stdDevs, 4, "std_devs")
        if let matrix = correlation {
            try requireCount(matrix, 16, "correlation")
        }
        var out = [rm_outdoorsound_uncertain_f32](repeating: .init(), count: 1)
        var gradient = [Float](repeating: 0, count: 4)
        var detail = rm_outdoorsound_error_detail()
        let code = rm_outdoorsound_finite_line_source_level_propagate_f32(values, stdDevs, correlation, &out, &gradient, &detail)
        try check(code, detail)
        return PropagatedF32(values: out.map(UncertainF32.init), gradient: gradient)
    }
}
