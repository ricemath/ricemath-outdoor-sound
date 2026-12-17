import type { Complex, Point } from "../../wasm/js/outdoor-sound.js";
import { call, engine } from "./engine.ts";

/** Flattens a range (row by row) to a list of numbers. */
function list(range: number[][]): number[] {
  return range.flat();
}

/** Reads a point from a range of two cells. */
function point(range: number[][]): Point {
  const [x, y] = range.flat();
  return { x: x ?? Number.NaN, y: y ?? Number.NaN };
}

/** Reads a complex number from a range of two cells. */
function complex(range: number[][]): Complex {
  const [re, im] = range.flat();
  return { re: re ?? Number.NaN, im: im ?? Number.NaN };
}

/** A complex result as a one-row array. */
function row(value: Complex): number[][] {
  return [[value.re, value.im]];
}


/**
 * Saturation vapour pressure divided by the reference pressure.
 * @customfunction SATURATION_PRESSURE_RATIO
 * @param temperature Air temperature in K, finite and greater than 0.
 * @returns Ratio of pressures, dimensionless.
 */
export function saturationPressureRatio(temperature: number): number {
  return call(() => engine().f64.saturationPressureRatio(temperature));
}

/**
 * Molar concentration of water vapour in air, in percent.
 * @customfunction MOLAR_CONCENTRATION_WATER_VAPOUR
 * @param relativeHumidity Relative humidity in percent, from 0 to 100.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @returns Molar concentration in percent.
 */
export function molarConcentrationWaterVapour(
  relativeHumidity: number,
  temperature: number,
  pressure: number,
): number {
  return call(() =>
    engine().f64.molarConcentrationWaterVapour(relativeHumidity, temperature, pressure),
  );
}

/**
 * Relaxation frequency of oxygen.
 * @customfunction RELAXATION_FREQUENCY_OXYGEN
 * @param molarConcentration Molar concentration of water vapour in percent, finite and at least 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @returns Relaxation frequency in Hz.
 */
export function relaxationFrequencyOxygen(molarConcentration: number, pressure: number): number {
  return call(() => engine().f64.relaxationFrequencyOxygen(molarConcentration, pressure));
}

/**
 * Relaxation frequency of nitrogen.
 * @customfunction RELAXATION_FREQUENCY_NITROGEN
 * @param molarConcentration Molar concentration of water vapour in percent, finite and at least 0.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @returns Relaxation frequency in Hz.
 */
export function relaxationFrequencyNitrogen(
  molarConcentration: number,
  temperature: number,
  pressure: number,
): number {
  return call(() =>
    engine().f64.relaxationFrequencyNitrogen(molarConcentration, temperature, pressure),
  );
}

/**
 * Atmospheric absorption coefficient of pure tones.
 * @customfunction ATTENUATION_COEFFICIENT
 * @param frequency Frequency in Hz, finite and greater than 0.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param relativeHumidity Relative humidity in percent, from 0 to 100.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @returns Attenuation coefficient in dB/m.
 */
export function attenuationCoefficient(frequency: number, temperature: number, relativeHumidity: number, pressure: number): number {
  return call(() => engine().f64.attenuationCoefficient(frequency, temperature, relativeHumidity, pressure));
}

/**
 * Path difference over a barrier edge in a vertical plane.
 * @customfunction BARRIER_PATH_DIFFERENCE
 * @param source Source point as a range of x and y in m.
 * @param edge Edge point as a range of x and y in m.
 * @param receiver Receiver point as a range of x and y in m.
 * @returns Path difference in m.
 */
export function barrierPathDifference(source: number[][], edge: number[][], receiver: number[][]): number {
  return call(() => engine().f64.barrierPathDifference(point(source), point(edge), point(receiver)));
}

/**
 * Fresnel number of a barrier path.
 * @customfunction FRESNEL_NUMBER
 * @param pathDifference Path difference in m, finite.
 * @param wavelength Wavelength in m, finite and greater than 0.
 * @returns Fresnel number, dimensionless.
 */
export function fresnelNumber(pathDifference: number, wavelength: number): number {
  return call(() => engine().f64.fresnelNumber(pathDifference, wavelength));
}

/**
 * Barrier attenuation of a path.
 * @customfunction BARRIER_ATTENUATION
 * @param pathDifference Path difference in m, finite.
 * @param wavelength Wavelength in m, finite and greater than 0.
 * @param c2 Coefficient C2, finite.
 * @param c3 Coefficient C3, finite.
 * @param meteorologicalFactor Meteorological factor, finite.
 * @returns Attenuation in dB.
 */
export function barrierAttenuation(pathDifference: number, wavelength: number, c2: number, c3: number, meteorologicalFactor: number): number {
  return call(() => engine().f64.barrierAttenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor));
}

/**
 * Barrier attenuation by the Kurze-Anderson formula.
 * @customfunction KURZE_ANDERSON_ATTENUATION
 * @param fresnelNumber Fresnel number, finite.
 * @returns Attenuation in dB.
 */
export function kurzeAndersonAttenuation(fresnelNumber: number): number {
  return call(() => engine().f64.kurzeAndersonAttenuation(fresnelNumber));
}

/**
 * Sound level at the receiver from the power level and the attenuations.
 * @customfunction RECEIVER_LEVEL
 * @param soundPowerLevel Sound power level in dB, finite.
 * @param directivityCorrection Directivity correction in dB, finite.
 * @param attenuations Attenuations in dB as a range, finite.
 * @returns Level in dB.
 */
export function receiverLevel(soundPowerLevel: number, directivityCorrection: number, attenuations: number[][]): number {
  return call(() => engine().f64.receiverLevel(soundPowerLevel, directivityCorrection, list(attenuations)));
}

/**
 * Meteorological correction for a path.
 * @customfunction METEOROLOGICAL_CORRECTION
 * @param c0 Coefficient C0 in dB, finite and at least 0.
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @returns Correction in dB.
 */
export function meteorologicalCorrection(c0: number, sourceHeight: number, receiverHeight: number, distance: number): number {
  return call(() => engine().f64.meteorologicalCorrection(c0, sourceHeight, receiverHeight, distance));
}

/**
 * A-weighted level from band levels.
 * @customfunction A_WEIGHTED_LEVEL
 * @param bandLevels Band levels in dB as a range, finite.
 * @param aCorrections A-weighting corrections in dB as a range of the same size, finite.
 * @returns Level in dB.
 */
export function aWeightedLevel(bandLevels: number[][], aCorrections: number[][]): number {
  return call(() => engine().f64.aWeightedLevel(list(bandLevels), list(aCorrections)));
}

/**
 * Alternative ground attenuation.
 * @customfunction GROUND_ATTENUATION_ALTERNATIVE
 * @param meanHeight Mean height in m, finite and at least 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Attenuation in dB.
 */
export function groundAttenuationAlternative(meanHeight: number, distance: number): number {
  return call(() => engine().f64.groundAttenuationAlternative(meanHeight, distance));
}

/**
 * Path length difference of the reflected and the direct ray.
 * @customfunction PATH_LENGTH_DIFFERENCE
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @returns Length difference in m.
 */
export function pathLengthDifference(sourceHeight: number, receiverHeight: number, distance: number): number {
  return call(() => engine().f64.pathLengthDifference(sourceHeight, receiverHeight, distance));
}

/**
 * Cosine of the angle of the specular ray.
 * @customfunction SPECULAR_COS_ANGLE
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @returns Cosine, dimensionless.
 */
export function specularCosAngle(sourceHeight: number, receiverHeight: number, distance: number): number {
  return call(() => engine().f64.specularCosAngle(sourceHeight, receiverHeight, distance));
}

/**
 * Excess attenuation of the two-ray ground model.
 * @customfunction TWO_RAY_EXCESS_ATTENUATION
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @param wavenumber Wavenumber in rad/m, finite and greater than 0.
 * @param reflection Reflection coefficient as a range of real and imaginary part.
 * @returns Excess attenuation in dB.
 */
export function twoRayExcessAttenuation(sourceHeight: number, receiverHeight: number, distance: number, wavenumber: number, reflection: number[][]): number {
  return call(() => engine().f64.twoRayExcessAttenuation(sourceHeight, receiverHeight, distance, wavenumber, complex(reflection)));
}

/**
 * Normalised surface impedance of the Delany-Bazley model.
 * @customfunction DELANY_BAZLEY_IMPEDANCE
 * @param frequency Frequency in Hz, finite and greater than 0.
 * @param flowResistivity Flow resistivity in Pa s/m2, finite and greater than 0.
 * @returns One row: real part, imaginary part, dimensionless.
 */
export function delanyBazleyImpedance(frequency: number, flowResistivity: number): number[][] {
  return call(() => row(engine().f64.delanyBazleyImpedance(frequency, flowResistivity)));
}

/**
 * Plane wave reflection coefficient of a surface.
 * @customfunction PLANE_WAVE_REFLECTION_COEFFICIENT
 * @param impedance Normalised impedance as a range of real and imaginary part.
 * @param cosAngle Cosine of the angle, from 0 to 1.
 * @returns One row: real part, imaginary part, dimensionless.
 */
export function planeWaveReflectionCoefficient(impedance: number[][], cosAngle: number): number[][] {
  return call(() => row(engine().f64.planeWaveReflectionCoefficient(complex(impedance), cosAngle)));
}

/**
 * Radius of curvature of a ray in a linear sound speed profile.
 * @customfunction RAY_RADIUS_OF_CURVATURE
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param launchAngle Launch angle in rad, finite.
 * @returns Radius in m.
 */
export function rayRadiusOfCurvature(soundSpeed: number, gradient: number, launchAngle: number): number {
  return call(() => engine().f64.rayRadiusOfCurvature(soundSpeed, gradient, launchAngle));
}

/**
 * Height of a ray at a distance.
 * @customfunction RAY_HEIGHT
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param launchAngle Launch angle in rad, finite.
 * @param distance Horizontal distance in m, finite.
 * @returns Height in m.
 */
export function rayHeight(soundSpeed: number, gradient: number, launchAngle: number, distance: number): number {
  return call(() => engine().f64.rayHeight(soundSpeed, gradient, launchAngle, distance));
}

/**
 * Distance to the start of the shadow zone.
 * @customfunction SHADOW_ZONE_DISTANCE
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @returns Distance in m.
 */
export function shadowZoneDistance(sourceHeight: number, receiverHeight: number, soundSpeed: number, gradient: number): number {
  return call(() => engine().f64.shadowZoneDistance(sourceHeight, receiverHeight, soundSpeed, gradient));
}

/**
 * Level of a point source at a distance.
 * @customfunction POINT_SOURCE_LEVEL
 * @param soundPowerLevel Sound power level in dB, finite.
 * @param directivityFactor Directivity factor, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level in dB.
 */
export function pointSourceLevel(soundPowerLevel: number, directivityFactor: number, distance: number): number {
  return call(() => engine().f64.pointSourceLevel(soundPowerLevel, directivityFactor, distance));
}

/**
 * Level change from spherical spreading between two distances.
 * @customfunction DIVERGENCE_BETWEEN
 * @param referenceDistance Reference distance in m, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level change in dB.
 */
export function divergenceBetween(referenceDistance: number, distance: number): number {
  return call(() => engine().f64.divergenceBetween(referenceDistance, distance));
}

/**
 * Level of an infinite line source at a distance.
 * @customfunction LINE_SOURCE_LEVEL
 * @param soundPowerLevel Sound power level per length in dB, finite.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level in dB.
 */
export function lineSourceLevel(soundPowerLevel: number, distance: number): number {
  return call(() => engine().f64.lineSourceLevel(soundPowerLevel, distance));
}

/**
 * Level of a finite line source at a distance.
 * @customfunction FINITE_LINE_SOURCE_LEVEL
 * @param soundPowerLevel Sound power level per length in dB, finite.
 * @param distance Distance in m, finite and greater than 0.
 * @param start Start of the line in m, finite.
 * @param end End of the line in m, finite and greater than start.
 * @returns Level in dB.
 */
export function finiteLineSourceLevel(soundPowerLevel: number, distance: number, start: number, end: number): number {
  return call(() => engine().f64.finiteLineSourceLevel(soundPowerLevel, distance, start, end));
}
