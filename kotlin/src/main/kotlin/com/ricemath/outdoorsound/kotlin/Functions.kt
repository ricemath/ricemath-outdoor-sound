// DO NOT EDIT. Written by tools/gen_kotlin.py from the Java sources.
// Run: python3 tools/gen_kotlin.py

package com.ricemath.outdoorsound.kotlin

import com.ricemath.outdoorsound.OutdoorSound as Java

/**
 * Returns the error kind for an encoded C status.
 * @param code encoded C status
 * @return the kind, never a numeric status
 *
 * C function: `rm_outdoorsound_error_kind`
 */
fun errorKind(
    code: Int,
): ErrorKind = Java.errorKind(code)

/**
 * Returns the C error kind name.
 * @param code encoded C status
 * @return a Java copy of the static C name
 *
 * C function: `rm_outdoorsound_error_kind_name`
 */
fun errorKindName(
    code: Int,
): String = Java.errorKindName(code)

/**
 * Returns the version of the loaded C library.
 * @return the version string
 *
 * C function: `rm_outdoorsound_version`
 */
fun version(): String = Java.version()

/**
 * Water vapour molar concentration in percent.
 * @param relativeHumidity relative humidity
 * @param temperature temperature
 * @param pressure pressure
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_molar_concentration_water_vapour`
 */
fun molarConcentrationWaterVapour(
    relativeHumidity: Double,
    temperature: Double,
    pressure: Double,
): Double = Java.molarConcentrationWaterVapour(relativeHumidity, temperature, pressure)

/**
 * Water vapour molar concentration in percent.
 * @param relativeHumidity relative humidity
 * @param temperature temperature
 * @param pressure pressure
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_molar_concentration_water_vapour_f32`
 */
fun molarConcentrationWaterVapour(
    relativeHumidity: Float,
    temperature: Float,
    pressure: Float,
): Float = Java.molarConcentrationWaterVapour(relativeHumidity, temperature, pressure)

/**
 * Signed path difference over a thin barrier edge.
 * @param source source; two components
 * @param edge edge; two components
 * @param receiver receiver; two components
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_barrier_path_difference`
 */
fun barrierPathDifference(
    source: DoubleArray,
    edge: DoubleArray,
    receiver: DoubleArray,
): Double = Java.barrierPathDifference(source, edge, receiver)

/**
 * Signed path difference over a thin barrier edge.
 * @param source source; two components
 * @param edge edge; two components
 * @param receiver receiver; two components
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_barrier_path_difference_f32`
 */
fun barrierPathDifference(
    source: FloatArray,
    edge: FloatArray,
    receiver: FloatArray,
): Float = Java.barrierPathDifference(source, edge, receiver)

/**
 * Dimensionless Fresnel number.
 * @param pathDifference path difference
 * @param wavelength wavelength
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_fresnel_number`
 */
fun fresnelNumber(
    pathDifference: Double,
    wavelength: Double,
): Double = Java.fresnelNumber(pathDifference, wavelength)

/**
 * Dimensionless Fresnel number.
 * @param pathDifference path difference
 * @param wavelength wavelength
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_fresnel_number_f32`
 */
fun fresnelNumber(
    pathDifference: Float,
    wavelength: Float,
): Float = Java.fresnelNumber(pathDifference, wavelength)

/**
 * Barrier attenuation with caller coefficients in decibels.
 * @param pathDifference path difference
 * @param wavelength wavelength
 * @param c2 c2
 * @param c3 c3
 * @param meteorologicalFactor meteorological factor
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_barrier_attenuation`
 */
fun barrierAttenuation(
    pathDifference: Double,
    wavelength: Double,
    c2: Double,
    c3: Double,
    meteorologicalFactor: Double,
): Double = Java.barrierAttenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor)

/**
 * Barrier attenuation with caller coefficients in decibels.
 * @param pathDifference path difference
 * @param wavelength wavelength
 * @param c2 c2
 * @param c3 c3
 * @param meteorologicalFactor meteorological factor
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_barrier_attenuation_f32`
 */
fun barrierAttenuation(
    pathDifference: Float,
    wavelength: Float,
    c2: Float,
    c3: Float,
    meteorologicalFactor: Float,
): Float = Java.barrierAttenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor)

/**
 * Kurze-Anderson attenuation in decibels.
 * @param fresnelNumber fresnel number
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_kurze_anderson_attenuation`
 */
fun kurzeAndersonAttenuation(
    fresnelNumber: Double,
): Double = Java.kurzeAndersonAttenuation(fresnelNumber)

/**
 * Kurze-Anderson attenuation in decibels.
 * @param fresnelNumber fresnel number
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_kurze_anderson_attenuation_f32`
 */
fun kurzeAndersonAttenuation(
    fresnelNumber: Float,
): Float = Java.kurzeAndersonAttenuation(fresnelNumber)

/**
 * Receiver level in decibels.
 * @param soundPowerLevel sound power level
 * @param directivityCorrection directivity correction
 * @param attenuations attenuations
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_receiver_level`
 */
fun receiverLevel(
    soundPowerLevel: Double,
    directivityCorrection: Double,
    attenuations: DoubleArray,
): Double = Java.receiverLevel(soundPowerLevel, directivityCorrection, attenuations)

/**
 * Receiver level in decibels.
 * @param soundPowerLevel sound power level
 * @param directivityCorrection directivity correction
 * @param attenuations attenuations
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_receiver_level_f32`
 */
fun receiverLevel(
    soundPowerLevel: Float,
    directivityCorrection: Float,
    attenuations: FloatArray,
): Float = Java.receiverLevel(soundPowerLevel, directivityCorrection, attenuations)

/**
 * A-weighted band energy sum in decibels.
 * @param bandLevels band levels
 * @param aCorrections a corrections
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_a_weighted_level`
 */
fun aWeightedLevel(
    bandLevels: DoubleArray,
    aCorrections: DoubleArray,
): Double = Java.aWeightedLevel(bandLevels, aCorrections)

/**
 * A-weighted band energy sum in decibels.
 * @param bandLevels band levels
 * @param aCorrections a corrections
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_a_weighted_level_f32`
 */
fun aWeightedLevel(
    bandLevels: FloatArray,
    aCorrections: FloatArray,
): Float = Java.aWeightedLevel(bandLevels, aCorrections)

/**
 * Alternative ground attenuation in decibels.
 * @param meanHeight mean height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ground_attenuation_alternative`
 */
fun groundAttenuationAlternative(
    meanHeight: Double,
    distance: Double,
): Double = Java.groundAttenuationAlternative(meanHeight, distance)

/**
 * Alternative ground attenuation in decibels.
 * @param meanHeight mean height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ground_attenuation_alternative_f32`
 */
fun groundAttenuationAlternative(
    meanHeight: Float,
    distance: Float,
): Float = Java.groundAttenuationAlternative(meanHeight, distance)

/**
 * Path length difference of the reflected ray in metres.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_path_length_difference`
 */
fun pathLengthDifference(
    sourceHeight: Double,
    receiverHeight: Double,
    distance: Double,
): Double = Java.pathLengthDifference(sourceHeight, receiverHeight, distance)

/**
 * Path length difference of the reflected ray in metres.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_path_length_difference_f32`
 */
fun pathLengthDifference(
    sourceHeight: Float,
    receiverHeight: Float,
    distance: Float,
): Float = Java.pathLengthDifference(sourceHeight, receiverHeight, distance)

/**
 * Cosine of the specular grazing angle.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_specular_cos_angle`
 */
fun specularCosAngle(
    sourceHeight: Double,
    receiverHeight: Double,
    distance: Double,
): Double = Java.specularCosAngle(sourceHeight, receiverHeight, distance)

/**
 * Cosine of the specular grazing angle.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_specular_cos_angle_f32`
 */
fun specularCosAngle(
    sourceHeight: Float,
    receiverHeight: Float,
    distance: Float,
): Float = Java.specularCosAngle(sourceHeight, receiverHeight, distance)

/**
 * Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @param wavenumber wavenumber
 * @param reflection reflection; two components
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_two_ray_excess_attenuation`
 */
fun twoRayExcessAttenuation(
    sourceHeight: Double,
    receiverHeight: Double,
    distance: Double,
    wavenumber: Double,
    reflection: DoubleArray,
): Double = Java.twoRayExcessAttenuation(sourceHeight, receiverHeight, distance, wavenumber, reflection)

/**
 * Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param distance distance
 * @param wavenumber wavenumber
 * @param reflection reflection; two components
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_two_ray_excess_attenuation_f32`
 */
fun twoRayExcessAttenuation(
    sourceHeight: Float,
    receiverHeight: Float,
    distance: Float,
    wavenumber: Float,
    reflection: FloatArray,
): Float = Java.twoRayExcessAttenuation(sourceHeight, receiverHeight, distance, wavenumber, reflection)

/**
 * Delany-Bazley normalised impedance.
 * @param frequency frequency
 * @param flowResistivity flow resistivity
 * @return real and imaginary components
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_delany_bazley_impedance`
 */
fun delanyBazleyImpedance(
    frequency: Double,
    flowResistivity: Double,
): Complex = Java.delanyBazleyImpedance(frequency, flowResistivity)

/**
 * Delany-Bazley normalised impedance.
 * @param frequency frequency
 * @param flowResistivity flow resistivity
 * @return real and imaginary components
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_delany_bazley_impedance_f32`
 */
fun delanyBazleyImpedance(
    frequency: Float,
    flowResistivity: Float,
): ComplexF32 = Java.delanyBazleyImpedance(frequency, flowResistivity)

/**
 * Plane-wave reflection coefficient; impedance is real part then imaginary part.
 * @param impedance impedance; two components
 * @param cosAngle cos angle
 * @return real and imaginary components
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_plane_wave_reflection_coefficient`
 */
fun planeWaveReflectionCoefficient(
    impedance: DoubleArray,
    cosAngle: Double,
): Complex = Java.planeWaveReflectionCoefficient(impedance, cosAngle)

/**
 * Plane-wave reflection coefficient; impedance is real part then imaginary part.
 * @param impedance impedance; two components
 * @param cosAngle cos angle
 * @return real and imaginary components
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_plane_wave_reflection_coefficient_f32`
 */
fun planeWaveReflectionCoefficient(
    impedance: FloatArray,
    cosAngle: Float,
): ComplexF32 = Java.planeWaveReflectionCoefficient(impedance, cosAngle)

/**
 * Ray radius of curvature in metres.
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @param launchAngle launch angle
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ray_radius_of_curvature`
 */
fun rayRadiusOfCurvature(
    soundSpeed: Double,
    gradient: Double,
    launchAngle: Double,
): Double = Java.rayRadiusOfCurvature(soundSpeed, gradient, launchAngle)

/**
 * Ray radius of curvature in metres.
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @param launchAngle launch angle
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ray_radius_of_curvature_f32`
 */
fun rayRadiusOfCurvature(
    soundSpeed: Float,
    gradient: Float,
    launchAngle: Float,
): Float = Java.rayRadiusOfCurvature(soundSpeed, gradient, launchAngle)

/**
 * Ray height in metres.
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @param launchAngle launch angle
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ray_height`
 */
fun rayHeight(
    soundSpeed: Double,
    gradient: Double,
    launchAngle: Double,
    distance: Double,
): Double = Java.rayHeight(soundSpeed, gradient, launchAngle, distance)

/**
 * Ray height in metres.
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @param launchAngle launch angle
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_ray_height_f32`
 */
fun rayHeight(
    soundSpeed: Float,
    gradient: Float,
    launchAngle: Float,
    distance: Float,
): Float = Java.rayHeight(soundSpeed, gradient, launchAngle, distance)

/**
 * Shadow zone distance in metres.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_shadow_zone_distance`
 */
fun shadowZoneDistance(
    sourceHeight: Double,
    receiverHeight: Double,
    soundSpeed: Double,
    gradient: Double,
): Double = Java.shadowZoneDistance(sourceHeight, receiverHeight, soundSpeed, gradient)

/**
 * Shadow zone distance in metres.
 * @param sourceHeight source height
 * @param receiverHeight receiver height
 * @param soundSpeed sound speed
 * @param gradient gradient
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_shadow_zone_distance_f32`
 */
fun shadowZoneDistance(
    sourceHeight: Float,
    receiverHeight: Float,
    soundSpeed: Float,
    gradient: Float,
): Float = Java.shadowZoneDistance(sourceHeight, receiverHeight, soundSpeed, gradient)

/**
 * Point source sound level in decibels.
 * @param soundPowerLevel sound power level
 * @param directivityFactor directivity factor
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_point_source_level`
 */
fun pointSourceLevel(
    soundPowerLevel: Double,
    directivityFactor: Double,
    distance: Double,
): Double = Java.pointSourceLevel(soundPowerLevel, directivityFactor, distance)

/**
 * Point source sound level in decibels.
 * @param soundPowerLevel sound power level
 * @param directivityFactor directivity factor
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_point_source_level_f32`
 */
fun pointSourceLevel(
    soundPowerLevel: Float,
    directivityFactor: Float,
    distance: Float,
): Float = Java.pointSourceLevel(soundPowerLevel, directivityFactor, distance)

/**
 * Geometric divergence between two distances in decibels.
 * @param referenceDistance reference distance
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_divergence_between`
 */
fun divergenceBetween(
    referenceDistance: Double,
    distance: Double,
): Double = Java.divergenceBetween(referenceDistance, distance)

/**
 * Geometric divergence between two distances in decibels.
 * @param referenceDistance reference distance
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_divergence_between_f32`
 */
fun divergenceBetween(
    referenceDistance: Float,
    distance: Float,
): Float = Java.divergenceBetween(referenceDistance, distance)

/**
 * Infinite line source level in decibels.
 * @param soundPowerLevel sound power level
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_line_source_level`
 */
fun lineSourceLevel(
    soundPowerLevel: Double,
    distance: Double,
): Double = Java.lineSourceLevel(soundPowerLevel, distance)

/**
 * Infinite line source level in decibels.
 * @param soundPowerLevel sound power level
 * @param distance distance
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_line_source_level_f32`
 */
fun lineSourceLevel(
    soundPowerLevel: Float,
    distance: Float,
): Float = Java.lineSourceLevel(soundPowerLevel, distance)

/**
 * Finite line source level in decibels.
 * @param soundPowerLevel sound power level
 * @param distance distance
 * @param start start
 * @param end end
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_finite_line_source_level`
 */
fun finiteLineSourceLevel(
    soundPowerLevel: Double,
    distance: Double,
    start: Double,
    end: Double,
): Double = Java.finiteLineSourceLevel(soundPowerLevel, distance, start, end)

/**
 * Finite line source level in decibels.
 * @param soundPowerLevel sound power level
 * @param distance distance
 * @param start start
 * @param end end
 * @return the calculated value
 * @throws OutdoorSoundException when the C library rejects the calculation
 *
 * C function: `rm_outdoorsound_finite_line_source_level_f32`
 */
fun finiteLineSourceLevel(
    soundPowerLevel: Float,
    distance: Float,
    start: Float,
    end: Float,
): Float = Java.finiteLineSourceLevel(soundPowerLevel, distance, start, end)

/**
 * Propagates uncertainty through `molar_concentration_water_vapour` with double precision numbers.
 * @param values 3 input values, in the order relative_humidity, temperature, pressure
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_molar_concentration_water_vapour_propagate`
 */
fun molarConcentrationWaterVapourPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.molarConcentrationWaterVapourPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `molar_concentration_water_vapour` with single precision numbers.
 * @param values 3 input values, in the order relative_humidity, temperature, pressure
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_molar_concentration_water_vapour_propagate_f32`
 */
fun molarConcentrationWaterVapourPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.molarConcentrationWaterVapourPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `fresnel_number` with double precision numbers.
 * @param values 2 input values, in the order path_difference, wavelength
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_fresnel_number_propagate`
 */
fun fresnelNumberPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.fresnelNumberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `fresnel_number` with single precision numbers.
 * @param values 2 input values, in the order path_difference, wavelength
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_fresnel_number_propagate_f32`
 */
fun fresnelNumberPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.fresnelNumberPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `barrier_attenuation` with double precision numbers.
 * @param values 5 input values, in the order path_difference, wavelength, c2, c3, meteorological_factor
 * @param stdDevs 5 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 5 by 5 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_attenuation_propagate`
 */
fun barrierAttenuationPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.barrierAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `barrier_attenuation` with single precision numbers.
 * @param values 5 input values, in the order path_difference, wavelength, c2, c3, meteorological_factor
 * @param stdDevs 5 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 5 by 5 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_attenuation_propagate_f32`
 */
fun barrierAttenuationPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.barrierAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `barrier_path_difference` with double precision numbers.
 * @param values 6 input values, in the order source_x, source_y, edge_x, edge_y, receiver_x, receiver_y
 * @param stdDevs 6 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_path_difference_propagate`
 */
fun barrierPathDifferencePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.barrierPathDifferencePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `barrier_path_difference` with single precision numbers.
 * @param values 6 input values, in the order source_x, source_y, edge_x, edge_y, receiver_x, receiver_y
 * @param stdDevs 6 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_path_difference_propagate_f32`
 */
fun barrierPathDifferencePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.barrierPathDifferencePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `kurze_anderson_attenuation` with double precision numbers.
 * @param values 1 input values, in the order fresnel_number
 * @param stdDevs 1 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_kurze_anderson_attenuation_propagate`
 */
fun kurzeAndersonAttenuationPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.kurzeAndersonAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `kurze_anderson_attenuation` with single precision numbers.
 * @param values 1 input values, in the order fresnel_number
 * @param stdDevs 1 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 1 by 1 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_kurze_anderson_attenuation_propagate_f32`
 */
fun kurzeAndersonAttenuationPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.kurzeAndersonAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ground_attenuation_alternative` with double precision numbers.
 * @param values 2 input values, in the order mean_height, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ground_attenuation_alternative_propagate`
 */
fun groundAttenuationAlternativePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.groundAttenuationAlternativePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ground_attenuation_alternative` with single precision numbers.
 * @param values 2 input values, in the order mean_height, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ground_attenuation_alternative_propagate_f32`
 */
fun groundAttenuationAlternativePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.groundAttenuationAlternativePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `path_length_difference` with double precision numbers.
 * @param values 3 input values, in the order source_height, receiver_height, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_path_length_difference_propagate`
 */
fun pathLengthDifferencePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.pathLengthDifferencePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `path_length_difference` with single precision numbers.
 * @param values 3 input values, in the order source_height, receiver_height, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_path_length_difference_propagate_f32`
 */
fun pathLengthDifferencePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.pathLengthDifferencePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `specular_cos_angle` with double precision numbers.
 * @param values 3 input values, in the order source_height, receiver_height, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_specular_cos_angle_propagate`
 */
fun specularCosAnglePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.specularCosAnglePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `specular_cos_angle` with single precision numbers.
 * @param values 3 input values, in the order source_height, receiver_height, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_specular_cos_angle_propagate_f32`
 */
fun specularCosAnglePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.specularCosAnglePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `two_ray_excess_attenuation` with double precision numbers.
 * @param values 6 input values, in the order source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im
 * @param stdDevs 6 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_two_ray_excess_attenuation_propagate`
 */
fun twoRayExcessAttenuationPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.twoRayExcessAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `two_ray_excess_attenuation` with single precision numbers.
 * @param values 6 input values, in the order source_height, receiver_height, distance, wavenumber, reflection_re, reflection_im
 * @param stdDevs 6 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 6 by 6 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_two_ray_excess_attenuation_propagate_f32`
 */
fun twoRayExcessAttenuationPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.twoRayExcessAttenuationPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `delany_bazley_impedance` with double precision numbers.
 * @param values 2 input values, in the order frequency, flow_resistivity
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the real and imaginary results with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_delany_bazley_impedance_propagate`
 */
fun delanyBazleyImpedancePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): ComplexUncertainResult = Java.delanyBazleyImpedancePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `delany_bazley_impedance` with single precision numbers.
 * @param values 2 input values, in the order frequency, flow_resistivity
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the real and imaginary results with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_delany_bazley_impedance_propagate_f32`
 */
fun delanyBazleyImpedancePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): ComplexUncertainResult = Java.delanyBazleyImpedancePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `plane_wave_reflection_coefficient` with double precision numbers.
 * @param values 3 input values, in the order impedance_re, impedance_im, cos_angle
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the real and imaginary results with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_plane_wave_reflection_coefficient_propagate`
 */
fun planeWaveReflectionCoefficientPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): ComplexUncertainResult = Java.planeWaveReflectionCoefficientPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `plane_wave_reflection_coefficient` with single precision numbers.
 * @param values 3 input values, in the order impedance_re, impedance_im, cos_angle
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the real and imaginary results with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32`
 */
fun planeWaveReflectionCoefficientPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): ComplexUncertainResult = Java.planeWaveReflectionCoefficientPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ray_radius_of_curvature` with double precision numbers.
 * @param values 3 input values, in the order sound_speed, gradient, launch_angle
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_radius_of_curvature_propagate`
 */
fun rayRadiusOfCurvaturePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.rayRadiusOfCurvaturePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ray_radius_of_curvature` with single precision numbers.
 * @param values 3 input values, in the order sound_speed, gradient, launch_angle
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_radius_of_curvature_propagate_f32`
 */
fun rayRadiusOfCurvaturePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.rayRadiusOfCurvaturePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ray_height` with double precision numbers.
 * @param values 4 input values, in the order sound_speed, gradient, launch_angle, distance
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_height_propagate`
 */
fun rayHeightPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.rayHeightPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `ray_height` with single precision numbers.
 * @param values 4 input values, in the order sound_speed, gradient, launch_angle, distance
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_height_propagate_f32`
 */
fun rayHeightPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.rayHeightPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `shadow_zone_distance` with double precision numbers.
 * @param values 4 input values, in the order source_height, receiver_height, sound_speed, gradient
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_shadow_zone_distance_propagate`
 */
fun shadowZoneDistancePropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.shadowZoneDistancePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `shadow_zone_distance` with single precision numbers.
 * @param values 4 input values, in the order source_height, receiver_height, sound_speed, gradient
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_shadow_zone_distance_propagate_f32`
 */
fun shadowZoneDistancePropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.shadowZoneDistancePropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `point_source_level` with double precision numbers.
 * @param values 3 input values, in the order sound_power_level, directivity_factor, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_point_source_level_propagate`
 */
fun pointSourceLevelPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.pointSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `point_source_level` with single precision numbers.
 * @param values 3 input values, in the order sound_power_level, directivity_factor, distance
 * @param stdDevs 3 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 3 by 3 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_point_source_level_propagate_f32`
 */
fun pointSourceLevelPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.pointSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `divergence_between` with double precision numbers.
 * @param values 2 input values, in the order reference_distance, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_divergence_between_propagate`
 */
fun divergenceBetweenPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.divergenceBetweenPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `divergence_between` with single precision numbers.
 * @param values 2 input values, in the order reference_distance, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_divergence_between_propagate_f32`
 */
fun divergenceBetweenPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.divergenceBetweenPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `line_source_level` with double precision numbers.
 * @param values 2 input values, in the order sound_power_level, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_line_source_level_propagate`
 */
fun lineSourceLevelPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.lineSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `line_source_level` with single precision numbers.
 * @param values 2 input values, in the order sound_power_level, distance
 * @param stdDevs 2 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 2 by 2 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_line_source_level_propagate_f32`
 */
fun lineSourceLevelPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.lineSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `finite_line_source_level` with double precision numbers.
 * @param values 4 input values, in the order sound_power_level, distance, start, end
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_finite_line_source_level_propagate`
 */
fun finiteLineSourceLevelPropagate(
    values: DoubleArray,
    stdDevs: DoubleArray,
    correlation: DoubleArray? = null,
): UncertainResult = Java.finiteLineSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `finite_line_source_level` with single precision numbers.
 * @param values 4 input values, in the order sound_power_level, distance, start, end
 * @param stdDevs 4 standard deviations, finite and not negative
 * @param correlation null for independent inputs, or the 4 by 4 row-major correlation matrix
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_finite_line_source_level_propagate_f32`
 */
fun finiteLineSourceLevelPropagate(
    values: FloatArray,
    stdDevs: FloatArray,
    correlation: FloatArray? = null,
): UncertainResult = Java.finiteLineSourceLevelPropagate(values, stdDevs, correlation)

/**
 * Propagates uncertainty through `molar_concentration_water_vapour`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param relativeHumidity measured input
 * @param temperature measured input
 * @param pressure measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_molar_concentration_water_vapour_propagate`
 */
fun molarConcentrationWaterVapour(
    relativeHumidity: Measured,
    temperature: Measured,
    pressure: Measured,
): UncertainResult = Java.molarConcentrationWaterVapour(relativeHumidity, temperature, pressure)

/**
 * Propagates uncertainty through `fresnel_number`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param pathDifference measured input
 * @param wavelength measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_fresnel_number_propagate`
 */
fun fresnelNumber(
    pathDifference: Measured,
    wavelength: Measured,
): UncertainResult = Java.fresnelNumber(pathDifference, wavelength)

/**
 * Propagates uncertainty through `barrier_attenuation`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param pathDifference measured input
 * @param wavelength measured input
 * @param c2 measured input
 * @param c3 measured input
 * @param meteorologicalFactor measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_attenuation_propagate`
 */
fun barrierAttenuation(
    pathDifference: Measured,
    wavelength: Measured,
    c2: Measured,
    c3: Measured,
    meteorologicalFactor: Measured,
): UncertainResult = Java.barrierAttenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor)

/**
 * Propagates uncertainty through `barrier_path_difference`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param source measured input
 * @param edge measured input
 * @param receiver measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_barrier_path_difference_propagate`
 */
fun barrierPathDifference(
    source: Array<Measured>,
    edge: Array<Measured>,
    receiver: Array<Measured>,
): UncertainResult = Java.barrierPathDifference(source, edge, receiver)

/**
 * Propagates uncertainty through `kurze_anderson_attenuation`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param fresnelNumber measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_kurze_anderson_attenuation_propagate`
 */
fun kurzeAndersonAttenuation(
    fresnelNumber: Measured,
): UncertainResult = Java.kurzeAndersonAttenuation(fresnelNumber)

/**
 * Propagates uncertainty through `ground_attenuation_alternative`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param meanHeight measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ground_attenuation_alternative_propagate`
 */
fun groundAttenuationAlternative(
    meanHeight: Measured,
    distance: Measured,
): UncertainResult = Java.groundAttenuationAlternative(meanHeight, distance)

/**
 * Propagates uncertainty through `path_length_difference`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param sourceHeight measured input
 * @param receiverHeight measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_path_length_difference_propagate`
 */
fun pathLengthDifference(
    sourceHeight: Measured,
    receiverHeight: Measured,
    distance: Measured,
): UncertainResult = Java.pathLengthDifference(sourceHeight, receiverHeight, distance)

/**
 * Propagates uncertainty through `specular_cos_angle`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param sourceHeight measured input
 * @param receiverHeight measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_specular_cos_angle_propagate`
 */
fun specularCosAngle(
    sourceHeight: Measured,
    receiverHeight: Measured,
    distance: Measured,
): UncertainResult = Java.specularCosAngle(sourceHeight, receiverHeight, distance)

/**
 * Propagates uncertainty through `two_ray_excess_attenuation`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param sourceHeight measured input
 * @param receiverHeight measured input
 * @param distance measured input
 * @param wavenumber measured input
 * @param reflection measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_two_ray_excess_attenuation_propagate`
 */
fun twoRayExcessAttenuation(
    sourceHeight: Measured,
    receiverHeight: Measured,
    distance: Measured,
    wavenumber: Measured,
    reflection: Array<Measured>,
): UncertainResult = Java.twoRayExcessAttenuation(sourceHeight, receiverHeight, distance, wavenumber, reflection)

/**
 * Propagates uncertainty through `delany_bazley_impedance`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param frequency measured input
 * @param flowResistivity measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_delany_bazley_impedance_propagate`
 */
fun delanyBazleyImpedance(
    frequency: Measured,
    flowResistivity: Measured,
): ComplexUncertainResult = Java.delanyBazleyImpedance(frequency, flowResistivity)

/**
 * Propagates uncertainty through `plane_wave_reflection_coefficient`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param impedance measured input
 * @param cosAngle measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_plane_wave_reflection_coefficient_propagate`
 */
fun planeWaveReflectionCoefficient(
    impedance: Array<Measured>,
    cosAngle: Measured,
): ComplexUncertainResult = Java.planeWaveReflectionCoefficient(impedance, cosAngle)

/**
 * Propagates uncertainty through `ray_radius_of_curvature`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param soundSpeed measured input
 * @param gradient measured input
 * @param launchAngle measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_radius_of_curvature_propagate`
 */
fun rayRadiusOfCurvature(
    soundSpeed: Measured,
    gradient: Measured,
    launchAngle: Measured,
): UncertainResult = Java.rayRadiusOfCurvature(soundSpeed, gradient, launchAngle)

/**
 * Propagates uncertainty through `ray_height`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param soundSpeed measured input
 * @param gradient measured input
 * @param launchAngle measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_ray_height_propagate`
 */
fun rayHeight(
    soundSpeed: Measured,
    gradient: Measured,
    launchAngle: Measured,
    distance: Measured,
): UncertainResult = Java.rayHeight(soundSpeed, gradient, launchAngle, distance)

/**
 * Propagates uncertainty through `shadow_zone_distance`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param sourceHeight measured input
 * @param receiverHeight measured input
 * @param soundSpeed measured input
 * @param gradient measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_shadow_zone_distance_propagate`
 */
fun shadowZoneDistance(
    sourceHeight: Measured,
    receiverHeight: Measured,
    soundSpeed: Measured,
    gradient: Measured,
): UncertainResult = Java.shadowZoneDistance(sourceHeight, receiverHeight, soundSpeed, gradient)

/**
 * Propagates uncertainty through `point_source_level`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param soundPowerLevel measured input
 * @param directivityFactor measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_point_source_level_propagate`
 */
fun pointSourceLevel(
    soundPowerLevel: Measured,
    directivityFactor: Measured,
    distance: Measured,
): UncertainResult = Java.pointSourceLevel(soundPowerLevel, directivityFactor, distance)

/**
 * Propagates uncertainty through `divergence_between`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param referenceDistance measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_divergence_between_propagate`
 */
fun divergenceBetween(
    referenceDistance: Measured,
    distance: Measured,
): UncertainResult = Java.divergenceBetween(referenceDistance, distance)

/**
 * Propagates uncertainty through `line_source_level`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param soundPowerLevel measured input
 * @param distance measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_line_source_level_propagate`
 */
fun lineSourceLevel(
    soundPowerLevel: Measured,
    distance: Measured,
): UncertainResult = Java.lineSourceLevel(soundPowerLevel, distance)

/**
 * Propagates uncertainty through `finite_line_source_level`; same name and input order as the plain call.
 * A near_limit note is exposed by `warnings()` and `toString()` of the result and logged once at WARNING.
 * An array argument takes two measured components.
 * @param soundPowerLevel measured input
 * @param distance measured input
 * @param start measured input
 * @param end measured input
 * @return the result with its gradient
 * @throws OutdoorSoundException when the C library rejects the inputs or no output is available
 *
 * C function: `rm_outdoorsound_finite_line_source_level_propagate`
 */
fun finiteLineSourceLevel(
    soundPowerLevel: Measured,
    distance: Measured,
    start: Measured,
    end: Measured,
): UncertainResult = Java.finiteLineSourceLevel(soundPowerLevel, distance, start, end)
