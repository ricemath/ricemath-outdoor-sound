// DO NOT EDIT: written by tools/gen_swift.py from the C headers.
// Maps the function names of the replay data to Swift calls.

import RiceMathOutdoorSound

/// Calls with Double arguments; each returns re and im.
let replayTable: [String: @Sendable ([Double]) throws -> [Double]] = [
    "saturation_pressure_ratio": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.saturationPressureRatio(temperature: Double(v[0])))]
    },
    "molar_concentration_water_vapour": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.molarConcentrationWaterVapour(relativeHumidity: Double(v[0]), temperature: Double(v[1]), pressure: Double(v[2])))]
    },
    "relaxation_frequency_oxygen": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.relaxationFrequencyOxygen(molarConcentration: Double(v[0]), pressure: Double(v[1])))]
    },
    "relaxation_frequency_nitrogen": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.relaxationFrequencyNitrogen(molarConcentration: Double(v[0]), temperature: Double(v[1]), pressure: Double(v[2])))]
    },
    "attenuation_coefficient": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.attenuationCoefficient(frequency: Double(v[0]), temperature: Double(v[1]), relativeHumidity: Double(v[2]), pressure: Double(v[3])))]
    },
    "barrier_path_difference": { (v: [Double]) throws -> [Double] in
        let source = [Double(v[0]), Double(v[1])]
        let edge = [Double(v[2]), Double(v[3])]
        let receiver = [Double(v[4]), Double(v[5])]
        return [Double(try OutdoorSound.barrierPathDifference(source: source, edge: edge, receiver: receiver))]
    },
    "fresnel_number": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.fresnelNumber(pathDifference: Double(v[0]), wavelength: Double(v[1])))]
    },
    "barrier_attenuation": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.barrierAttenuation(pathDifference: Double(v[0]), wavelength: Double(v[1]), c2: Double(v[2]), c3: Double(v[3]), meteorologicalFactor: Double(v[4])))]
    },
    "kurze_anderson_attenuation": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.kurzeAndersonAttenuation(fresnelNumber: Double(v[0])))]
    },
    "receiver_level": { (v: [Double]) throws -> [Double] in
        let attenuations = v[2..<v.count].map { Double($0) }
        return [Double(try OutdoorSound.receiverLevel(soundPowerLevel: Double(v[0]), directivityCorrection: Double(v[1]), attenuations: attenuations))]
    },
    "meteorological_correction": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.meteorologicalCorrection(c0: Double(v[0]), sourceHeight: Double(v[1]), receiverHeight: Double(v[2]), distance: Double(v[3])))]
    },
    "a_weighted_level": { (v: [Double]) throws -> [Double] in
        let bandLevels = v[0..<v.count / 2].map { Double($0) }
        let aCorrections = v[v.count / 2..<v.count].map { Double($0) }
        return [Double(try OutdoorSound.aWeightedLevel(bandLevels: bandLevels, aCorrections: aCorrections))]
    },
    "ground_attenuation_alternative": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.groundAttenuationAlternative(meanHeight: Double(v[0]), distance: Double(v[1])))]
    },
    "path_length_difference": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.pathLengthDifference(sourceHeight: Double(v[0]), receiverHeight: Double(v[1]), distance: Double(v[2])))]
    },
    "specular_cos_angle": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.specularCosAngle(sourceHeight: Double(v[0]), receiverHeight: Double(v[1]), distance: Double(v[2])))]
    },
    "two_ray_excess_attenuation": { (v: [Double]) throws -> [Double] in
        let reflection = [Double(v[4]), Double(v[5])]
        return [Double(try OutdoorSound.twoRayExcessAttenuation(sourceHeight: Double(v[0]), receiverHeight: Double(v[1]), distance: Double(v[2]), wavenumber: Double(v[3]), reflection: reflection))]
    },
    "delany_bazley_impedance": { (v: [Double]) throws -> [Double] in
        let z = try OutdoorSound.delanyBazleyImpedance(frequency: Double(v[0]), flowResistivity: Double(v[1]))
        return [Double(z.re), Double(z.im)]
    },
    "plane_wave_reflection_coefficient": { (v: [Double]) throws -> [Double] in
        let impedance = [Double(v[0]), Double(v[1])]
        let z = try OutdoorSound.planeWaveReflectionCoefficient(impedance: impedance, cosAngle: Double(v[2]))
        return [Double(z.re), Double(z.im)]
    },
    "ray_radius_of_curvature": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.rayRadiusOfCurvature(soundSpeed: Double(v[0]), gradient: Double(v[1]), launchAngle: Double(v[2])))]
    },
    "ray_height": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.rayHeight(soundSpeed: Double(v[0]), gradient: Double(v[1]), launchAngle: Double(v[2]), distance: Double(v[3])))]
    },
    "shadow_zone_distance": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.shadowZoneDistance(sourceHeight: Double(v[0]), receiverHeight: Double(v[1]), soundSpeed: Double(v[2]), gradient: Double(v[3])))]
    },
    "point_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.pointSourceLevel(soundPowerLevel: Double(v[0]), directivityFactor: Double(v[1]), distance: Double(v[2])))]
    },
    "divergence_between": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.divergenceBetween(referenceDistance: Double(v[0]), distance: Double(v[1])))]
    },
    "line_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.lineSourceLevel(soundPowerLevel: Double(v[0]), distance: Double(v[1])))]
    },
    "finite_line_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.finiteLineSourceLevel(soundPowerLevel: Double(v[0]), distance: Double(v[1]), start: Double(v[2]), end: Double(v[3])))]
    },
]

/// Calls with Float arguments; each returns re and im.
let replayTableF32: [String: @Sendable ([Double]) throws -> [Double]] = [
    "saturation_pressure_ratio": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.saturationPressureRatio(temperature: Float(v[0])))]
    },
    "molar_concentration_water_vapour": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.molarConcentrationWaterVapour(relativeHumidity: Float(v[0]), temperature: Float(v[1]), pressure: Float(v[2])))]
    },
    "relaxation_frequency_oxygen": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.relaxationFrequencyOxygen(molarConcentration: Float(v[0]), pressure: Float(v[1])))]
    },
    "relaxation_frequency_nitrogen": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.relaxationFrequencyNitrogen(molarConcentration: Float(v[0]), temperature: Float(v[1]), pressure: Float(v[2])))]
    },
    "attenuation_coefficient": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.attenuationCoefficient(frequency: Float(v[0]), temperature: Float(v[1]), relativeHumidity: Float(v[2]), pressure: Float(v[3])))]
    },
    "barrier_path_difference": { (v: [Double]) throws -> [Double] in
        let source = [Float(v[0]), Float(v[1])]
        let edge = [Float(v[2]), Float(v[3])]
        let receiver = [Float(v[4]), Float(v[5])]
        return [Double(try OutdoorSound.barrierPathDifference(source: source, edge: edge, receiver: receiver))]
    },
    "fresnel_number": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.fresnelNumber(pathDifference: Float(v[0]), wavelength: Float(v[1])))]
    },
    "barrier_attenuation": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.barrierAttenuation(pathDifference: Float(v[0]), wavelength: Float(v[1]), c2: Float(v[2]), c3: Float(v[3]), meteorologicalFactor: Float(v[4])))]
    },
    "kurze_anderson_attenuation": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.kurzeAndersonAttenuation(fresnelNumber: Float(v[0])))]
    },
    "receiver_level": { (v: [Double]) throws -> [Double] in
        let attenuations = v[2..<v.count].map { Float($0) }
        return [Double(try OutdoorSound.receiverLevel(soundPowerLevel: Float(v[0]), directivityCorrection: Float(v[1]), attenuations: attenuations))]
    },
    "meteorological_correction": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.meteorologicalCorrection(c0: Float(v[0]), sourceHeight: Float(v[1]), receiverHeight: Float(v[2]), distance: Float(v[3])))]
    },
    "a_weighted_level": { (v: [Double]) throws -> [Double] in
        let bandLevels = v[0..<v.count / 2].map { Float($0) }
        let aCorrections = v[v.count / 2..<v.count].map { Float($0) }
        return [Double(try OutdoorSound.aWeightedLevel(bandLevels: bandLevels, aCorrections: aCorrections))]
    },
    "ground_attenuation_alternative": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.groundAttenuationAlternative(meanHeight: Float(v[0]), distance: Float(v[1])))]
    },
    "path_length_difference": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.pathLengthDifference(sourceHeight: Float(v[0]), receiverHeight: Float(v[1]), distance: Float(v[2])))]
    },
    "specular_cos_angle": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.specularCosAngle(sourceHeight: Float(v[0]), receiverHeight: Float(v[1]), distance: Float(v[2])))]
    },
    "two_ray_excess_attenuation": { (v: [Double]) throws -> [Double] in
        let reflection = [Float(v[4]), Float(v[5])]
        return [Double(try OutdoorSound.twoRayExcessAttenuation(sourceHeight: Float(v[0]), receiverHeight: Float(v[1]), distance: Float(v[2]), wavenumber: Float(v[3]), reflection: reflection))]
    },
    "delany_bazley_impedance": { (v: [Double]) throws -> [Double] in
        let z = try OutdoorSound.delanyBazleyImpedance(frequency: Float(v[0]), flowResistivity: Float(v[1]))
        return [Double(z.re), Double(z.im)]
    },
    "plane_wave_reflection_coefficient": { (v: [Double]) throws -> [Double] in
        let impedance = [Float(v[0]), Float(v[1])]
        let z = try OutdoorSound.planeWaveReflectionCoefficient(impedance: impedance, cosAngle: Float(v[2]))
        return [Double(z.re), Double(z.im)]
    },
    "ray_radius_of_curvature": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.rayRadiusOfCurvature(soundSpeed: Float(v[0]), gradient: Float(v[1]), launchAngle: Float(v[2])))]
    },
    "ray_height": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.rayHeight(soundSpeed: Float(v[0]), gradient: Float(v[1]), launchAngle: Float(v[2]), distance: Float(v[3])))]
    },
    "shadow_zone_distance": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.shadowZoneDistance(sourceHeight: Float(v[0]), receiverHeight: Float(v[1]), soundSpeed: Float(v[2]), gradient: Float(v[3])))]
    },
    "point_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.pointSourceLevel(soundPowerLevel: Float(v[0]), directivityFactor: Float(v[1]), distance: Float(v[2])))]
    },
    "divergence_between": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.divergenceBetween(referenceDistance: Float(v[0]), distance: Float(v[1])))]
    },
    "line_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.lineSourceLevel(soundPowerLevel: Float(v[0]), distance: Float(v[1])))]
    },
    "finite_line_source_level": { (v: [Double]) throws -> [Double] in
        return [Double(try OutdoorSound.finiteLineSourceLevel(soundPowerLevel: Float(v[0]), distance: Float(v[1]), start: Float(v[2]), end: Float(v[3])))]
    },
]
