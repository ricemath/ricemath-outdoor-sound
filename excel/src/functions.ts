import type { Complex, OutdoorSound, Point } from "../../wasm/js/outdoor-sound.js";
import { call, engine } from "./engine.ts";

type N = number;
type R = number[][];
const f64 = (): OutdoorSound["f64"] => engine().f64;

/** Flattens a range (row by row) to a list of numbers. */
const list = (range: R): number[] => range.flat();

/** One cell of a range, row by row; NaN when missing. */
const cell = (range: R, i: number): N => range.flat()[i] ?? Number.NaN;

/** Reads a point from a range of two cells. */
const point = (range: R): Point => ({ x: cell(range, 0), y: cell(range, 1) });

/** Reads a complex number from a range of two cells. */
const complex = (range: R): Complex => ({ re: cell(range, 0), im: cell(range, 1) });

/** A complex result as a one-row array. */
const row = (value: Complex): R => [[value.re, value.im]];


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
export function attenuationCoefficient(
  frequency: N,
  temperature: N,
  relativeHumidity: N,
  pressure: N,
): N {
  return call(() =>
    f64().attenuationCoefficient(frequency, temperature, relativeHumidity, pressure),
  );
}
/**
 * Path difference over a barrier edge in a vertical plane.
 * @customfunction BARRIER_PATH_DIFFERENCE
 * @param source Source point as a range of x and y in m.
 * @param edge Edge point as a range of x and y in m.
 * @param receiver Receiver point as a range of x and y in m.
 * @returns Path difference in m.
 */
export function barrierPathDifference(source: R, edge: R, receiver: R): N {
  return call(() => f64().barrierPathDifference(point(source), point(edge), point(receiver)));
}
/**
 * Fresnel number of a barrier path.
 * @customfunction FRESNEL_NUMBER
 * @param pathDifference Path difference in m, finite.
 * @param wavelength Wavelength in m, finite and greater than 0.
 * @returns Fresnel number, dimensionless.
 */
export function fresnelNumber(pathDifference: N, wavelength: N): N {
  return call(() => f64().fresnelNumber(pathDifference, wavelength));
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
export function barrierAttenuation(
  pathDifference: N,
  wavelength: N,
  c2: N,
  c3: N,
  meteorologicalFactor: N,
): N {
  return call(() =>
    f64().barrierAttenuation(pathDifference, wavelength, c2, c3, meteorologicalFactor),
  );
}
/**
 * Barrier attenuation by the Kurze-Anderson formula.
 * @customfunction KURZE_ANDERSON_ATTENUATION
 * @param fresnelNumber Fresnel number, finite.
 * @returns Attenuation in dB.
 */
export function kurzeAndersonAttenuation(fresnelNumber: N): N {
  return call(() => f64().kurzeAndersonAttenuation(fresnelNumber));
}
/**
 * Sound level at the receiver from the power level and the attenuations.
 * @customfunction RECEIVER_LEVEL
 * @param soundPowerLevel Sound power level in dB, finite.
 * @param directivityCorrection Directivity correction in dB, finite.
 * @param attenuations Attenuations in dB as a range, finite.
 * @returns Level in dB.
 */
export function receiverLevel(soundPowerLevel: N, directivityCorrection: N, attenuations: R): N {
  return call(() =>
    f64().receiverLevel(soundPowerLevel, directivityCorrection, list(attenuations)),
  );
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
export function meteorologicalCorrection(
  c0: N,
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
): N {
  return call(() => f64().meteorologicalCorrection(c0, sourceHeight, receiverHeight, distance));
}
/**
 * A-weighted level from band levels.
 * @customfunction A_WEIGHTED_LEVEL
 * @param bandLevels Band levels in dB as a range, finite.
 * @param aCorrections A-weighting corrections in dB as a range of the same size, finite.
 * @returns Level in dB.
 */
export function aWeightedLevel(bandLevels: R, aCorrections: R): N {
  return call(() => f64().aWeightedLevel(list(bandLevels), list(aCorrections)));
}
/**
 * Alternative ground attenuation.
 * @customfunction GROUND_ATTENUATION_ALTERNATIVE
 * @param meanHeight Mean height in m, finite and at least 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Attenuation in dB.
 */
export function groundAttenuationAlternative(meanHeight: N, distance: N): N {
  return call(() => f64().groundAttenuationAlternative(meanHeight, distance));
}
/**
 * Path length difference of the reflected and the direct ray.
 * @customfunction PATH_LENGTH_DIFFERENCE
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @returns Length difference in m.
 */
export function pathLengthDifference(sourceHeight: N, receiverHeight: N, distance: N): N {
  return call(() => f64().pathLengthDifference(sourceHeight, receiverHeight, distance));
}
/**
 * Cosine of the angle of the specular ray.
 * @customfunction SPECULAR_COS_ANGLE
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @returns Cosine, dimensionless.
 */
export function specularCosAngle(sourceHeight: N, receiverHeight: N, distance: N): N {
  return call(() => f64().specularCosAngle(sourceHeight, receiverHeight, distance));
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
export function twoRayExcessAttenuation(
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
  wavenumber: N,
  reflection: R,
): N {
  const r = complex(reflection);
  return call(() =>
    f64().twoRayExcessAttenuation(sourceHeight, receiverHeight, distance, wavenumber, r),
  );
}
/**
 * Normalised surface impedance of the Delany-Bazley model.
 * @customfunction DELANY_BAZLEY_IMPEDANCE
 * @param frequency Frequency in Hz, finite and greater than 0.
 * @param flowResistivity Flow resistivity in Pa s/m2, finite and greater than 0.
 * @returns One row: real part, imaginary part, dimensionless.
 */
export function delanyBazleyImpedance(frequency: N, flowResistivity: N): R {
  return call(() => row(f64().delanyBazleyImpedance(frequency, flowResistivity)));
}
/**
 * Plane wave reflection coefficient of a surface.
 * @customfunction PLANE_WAVE_REFLECTION_COEFFICIENT
 * @param impedance Normalised impedance as a range of real and imaginary part.
 * @param cosAngle Cosine of the angle, from 0 to 1.
 * @returns One row: real part, imaginary part, dimensionless.
 */
export function planeWaveReflectionCoefficient(impedance: R, cosAngle: N): R {
  return call(() => row(f64().planeWaveReflectionCoefficient(complex(impedance), cosAngle)));
}
/**
 * Radius of curvature of a ray in a linear sound speed profile.
 * @customfunction RAY_RADIUS_OF_CURVATURE
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param launchAngle Launch angle in rad, finite.
 * @returns Radius in m.
 */
export function rayRadiusOfCurvature(soundSpeed: N, gradient: N, launchAngle: N): N {
  return call(() => f64().rayRadiusOfCurvature(soundSpeed, gradient, launchAngle));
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
export function rayHeight(soundSpeed: N, gradient: N, launchAngle: N, distance: N): N {
  return call(() => f64().rayHeight(soundSpeed, gradient, launchAngle, distance));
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
export function shadowZoneDistance(
  sourceHeight: N,
  receiverHeight: N,
  soundSpeed: N,
  gradient: N,
): N {
  return call(() => f64().shadowZoneDistance(sourceHeight, receiverHeight, soundSpeed, gradient));
}
/**
 * Level of a point source at a distance.
 * @customfunction POINT_SOURCE_LEVEL
 * @param soundPowerLevel Sound power level in dB, finite.
 * @param directivityFactor Directivity factor, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level in dB.
 */
export function pointSourceLevel(soundPowerLevel: N, directivityFactor: N, distance: N): N {
  return call(() => f64().pointSourceLevel(soundPowerLevel, directivityFactor, distance));
}
/**
 * Level change from spherical spreading between two distances.
 * @customfunction DIVERGENCE_BETWEEN
 * @param referenceDistance Reference distance in m, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level change in dB.
 */
export function divergenceBetween(referenceDistance: N, distance: N): N {
  return call(() => f64().divergenceBetween(referenceDistance, distance));
}
/**
 * Level of an infinite line source at a distance.
 * @customfunction LINE_SOURCE_LEVEL
 * @param soundPowerLevel Sound power level per length in dB, finite.
 * @param distance Distance in m, finite and greater than 0.
 * @returns Level in dB.
 */
export function lineSourceLevel(soundPowerLevel: N, distance: N): N {
  return call(() => f64().lineSourceLevel(soundPowerLevel, distance));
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
export function finiteLineSourceLevel(soundPowerLevel: N, distance: N, start: N, end: N): N {
  return call(() => f64().finiteLineSourceLevel(soundPowerLevel, distance, start, end));
}
