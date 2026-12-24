import type { UncertainComplex, UncertainResult } from "../../wasm/js/outdoor-sound.js";
import { call, cellError, engine, ExcelErrorCode } from "./engine.ts";

type N = number;
type R = number[][];
/** Rows of value, std_dev and note; one row for each output. */
type U = unknown[][];

/** Flattens a range (row by row) to a list of numbers. */
const list = (range: R): number[] => range.flat();
/** A standard deviation cell: an empty cell counts as 0. */
const std = (value: unknown): number =>
  value === "" || value === null || value === undefined ? 0 : (value as number);
/** The standard deviations of a range, row by row. */
const stdList = (range: R): number[] => range.flat().map(std);

/** Puts the name of the input in a near_limit note: the wrapper numbers the inputs. */
const named = (note: string, inputs: string[]): string =>
  note.replace(/input(\d+)/, (all, k: string) => inputs[Number(k) - 1] ?? all);

const NOT_AVAILABLE = "output not available at this point";

/** Value, std_dev and note of one output; an unavailable output has #N/A and the reason. */
function cells(result: UncertainResult, inputs: string[]): unknown[] {
  const reason = Object.values(result.unavailable).join("; ");
  if (reason !== "" || !Number.isFinite(result.value) || !Number.isFinite(result.stdDev)) {
    const text = reason === "" ? NOT_AVAILABLE : reason;
    return [cellError(text), cellError(text), text];
  }
  return [result.value, result.stdDev, result.warnings.map((w) => named(w, inputs)).join("; ")];
}

/** Runs the uncertain call of one function and lays out the rows. */
function uncertain(
  name: string,
  values: number[],
  stdDevs: number[],
  outputs: number,
  inputs: string[],
): U {
  const result = call(() => engine().f64.propagate(name, values, stdDevs));
  const rows =
    outputs === 2
      ? [
          cells((result as UncertainComplex).re, inputs),
          cells((result as UncertainComplex).im, inputs),
        ]
      : [cells(result as UncertainResult, inputs)];
  if (rows.every((r) => typeof r[0] !== "number")) {
    // Every output is unavailable: the call is an error, with the reason.
    const note = rows[0]?.[2];
    throw cellError(typeof note === "string" ? note : NOT_AVAILABLE, ExcelErrorCode.NA);
  }
  return rows;
}

/**
 * Saturation vapour pressure divided by the reference pressure, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction SATURATION_PRESSURE_RATIO_U
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param temperatureStdDev Standard deviation of temperature, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function saturationPressureRatioU(temperature: number, temperatureStdDev: number): U {
  return uncertain("saturation_pressure_ratio", [temperature], [std(temperatureStdDev)], 1, [
    "temperature",
  ]);
}
/**
 * Molar concentration of water vapour in air, in percent, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction MOLAR_CONCENTRATION_WATER_VAPOUR_U
 * @param relativeHumidity Relative humidity in percent, from 0 to 100.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @param relativeHumidityStdDev Standard deviation of relativeHumidity, in its unit; an empty cell counts as 0.
 * @param temperatureStdDev Standard deviation of temperature, in its unit; an empty cell counts as 0.
 * @param pressureStdDev Standard deviation of pressure, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function molarConcentrationWaterVapourU(
  relativeHumidity: number,
  temperature: number,
  pressure: number,
  relativeHumidityStdDev: number,
  temperatureStdDev: number,
  pressureStdDev: number,
): U {
  return uncertain(
    "molar_concentration_water_vapour",
    [relativeHumidity, temperature, pressure],
    [std(relativeHumidityStdDev), std(temperatureStdDev), std(pressureStdDev)],
    1,
    ["relativeHumidity", "temperature", "pressure"],
  );
}
/**
 * Relaxation frequency of oxygen, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction RELAXATION_FREQUENCY_OXYGEN_U
 * @param molarConcentration Molar concentration of water vapour in percent, finite and at least 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @param molarConcentrationStdDev Standard deviation of molarConcentration, in its unit; an empty cell counts as 0.
 * @param pressureStdDev Standard deviation of pressure, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function relaxationFrequencyOxygenU(
  molarConcentration: number,
  pressure: number,
  molarConcentrationStdDev: number,
  pressureStdDev: number,
): U {
  return uncertain(
    "relaxation_frequency_oxygen",
    [molarConcentration, pressure],
    [std(molarConcentrationStdDev), std(pressureStdDev)],
    1,
    ["molarConcentration", "pressure"],
  );
}
/**
 * Relaxation frequency of nitrogen, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction RELAXATION_FREQUENCY_NITROGEN_U
 * @param molarConcentration Molar concentration of water vapour in percent, finite and at least 0.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @param molarConcentrationStdDev Standard deviation of molarConcentration, in its unit; an empty cell counts as 0.
 * @param temperatureStdDev Standard deviation of temperature, in its unit; an empty cell counts as 0.
 * @param pressureStdDev Standard deviation of pressure, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function relaxationFrequencyNitrogenU(
  molarConcentration: number,
  temperature: number,
  pressure: number,
  molarConcentrationStdDev: number,
  temperatureStdDev: number,
  pressureStdDev: number,
): U {
  return uncertain(
    "relaxation_frequency_nitrogen",
    [molarConcentration, temperature, pressure],
    [std(molarConcentrationStdDev), std(temperatureStdDev), std(pressureStdDev)],
    1,
    ["molarConcentration", "temperature", "pressure"],
  );
}
/**
 * Atmospheric absorption coefficient of pure tones, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction ATTENUATION_COEFFICIENT_U
 * @param frequency Frequency in Hz, finite and greater than 0.
 * @param temperature Air temperature in K, finite and greater than 0.
 * @param relativeHumidity Relative humidity in percent, from 0 to 100.
 * @param pressure Ambient pressure in Pa, finite and greater than 0.
 * @param frequencyStdDev Standard deviation of frequency, in its unit; an empty cell counts as 0.
 * @param temperatureStdDev Standard deviation of temperature, in its unit; an empty cell counts as 0.
 * @param relativeHumidityStdDev Standard deviation of relativeHumidity, in its unit; an empty cell counts as 0.
 * @param pressureStdDev Standard deviation of pressure, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function attenuationCoefficientU(
  frequency: N,
  temperature: N,
  relativeHumidity: N,
  pressure: N,
  frequencyStdDev: N,
  temperatureStdDev: N,
  relativeHumidityStdDev: N,
  pressureStdDev: N,
): U {
  return uncertain(
    "attenuation_coefficient",
    [frequency, temperature, relativeHumidity, pressure],
    [
      std(frequencyStdDev),
      std(temperatureStdDev),
      std(relativeHumidityStdDev),
      std(pressureStdDev),
    ],
    1,
    ["frequency", "temperature", "relativeHumidity", "pressure"],
  );
}
/**
 * Path difference over a barrier edge in a vertical plane, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction BARRIER_PATH_DIFFERENCE_U
 * @param source Source point as a range of x and y in m.
 * @param edge Edge point as a range of x and y in m.
 * @param receiver Receiver point as a range of x and y in m.
 * @param sourceStdDev Standard deviation of source, in its unit; an empty cell counts as 0.
 * @param edgeStdDev Standard deviation of edge, in its unit; an empty cell counts as 0.
 * @param receiverStdDev Standard deviation of receiver, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function barrierPathDifferenceU(
  source: R,
  edge: R,
  receiver: R,
  sourceStdDev: R,
  edgeStdDev: R,
  receiverStdDev: R,
): U {
  return uncertain(
    "barrier_path_difference",
    [...list(source), ...list(edge), ...list(receiver)],
    [...stdList(sourceStdDev), ...stdList(edgeStdDev), ...stdList(receiverStdDev)],
    1,
    ["source[1]", "source[2]", "edge[1]", "edge[2]", "receiver[1]", "receiver[2]"],
  );
}
/**
 * Fresnel number of a barrier path, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction FRESNEL_NUMBER_U
 * @param pathDifference Path difference in m, finite.
 * @param wavelength Wavelength in m, finite and greater than 0.
 * @param pathDifferenceStdDev Standard deviation of pathDifference, in its unit; an empty cell counts as 0.
 * @param wavelengthStdDev Standard deviation of wavelength, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function fresnelNumberU(
  pathDifference: N,
  wavelength: N,
  pathDifferenceStdDev: N,
  wavelengthStdDev: N,
): U {
  return uncertain(
    "fresnel_number",
    [pathDifference, wavelength],
    [std(pathDifferenceStdDev), std(wavelengthStdDev)],
    1,
    ["pathDifference", "wavelength"],
  );
}
/**
 * Barrier attenuation of a path, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction BARRIER_ATTENUATION_U
 * @param pathDifference Path difference in m, finite.
 * @param wavelength Wavelength in m, finite and greater than 0.
 * @param c2 Coefficient C2, finite.
 * @param c3 Coefficient C3, finite.
 * @param meteorologicalFactor Meteorological factor, finite.
 * @param pathDifferenceStdDev Standard deviation of pathDifference, in its unit; an empty cell counts as 0.
 * @param wavelengthStdDev Standard deviation of wavelength, in its unit; an empty cell counts as 0.
 * @param c2StdDev Standard deviation of c2, in its unit; an empty cell counts as 0.
 * @param c3StdDev Standard deviation of c3, in its unit; an empty cell counts as 0.
 * @param meteorologicalFactorStdDev Standard deviation of meteorologicalFactor, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function barrierAttenuationU(
  pathDifference: N,
  wavelength: N,
  c2: N,
  c3: N,
  meteorologicalFactor: N,
  pathDifferenceStdDev: N,
  wavelengthStdDev: N,
  c2StdDev: N,
  c3StdDev: N,
  meteorologicalFactorStdDev: N,
): U {
  return uncertain(
    "barrier_attenuation",
    [pathDifference, wavelength, c2, c3, meteorologicalFactor],
    [
      std(pathDifferenceStdDev),
      std(wavelengthStdDev),
      std(c2StdDev),
      std(c3StdDev),
      std(meteorologicalFactorStdDev),
    ],
    1,
    ["pathDifference", "wavelength", "c2", "c3", "meteorologicalFactor"],
  );
}
/**
 * Barrier attenuation by the Kurze-Anderson formula, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction KURZE_ANDERSON_ATTENUATION_U
 * @param fresnelNumber Fresnel number, finite.
 * @param fresnelNumberStdDev Standard deviation of fresnelNumber, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function kurzeAndersonAttenuationU(fresnelNumber: N, fresnelNumberStdDev: N): U {
  return uncertain("kurze_anderson_attenuation", [fresnelNumber], [std(fresnelNumberStdDev)], 1, [
    "fresnelNumber",
  ]);
}
/**
 * Meteorological correction for a path, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction METEOROLOGICAL_CORRECTION_U
 * @param c0 Coefficient C0 in dB, finite and at least 0.
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @param c0StdDev Standard deviation of c0, in its unit; an empty cell counts as 0.
 * @param sourceHeightStdDev Standard deviation of sourceHeight, in its unit; an empty cell counts as 0.
 * @param receiverHeightStdDev Standard deviation of receiverHeight, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function meteorologicalCorrectionU(
  c0: N,
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
  c0StdDev: N,
  sourceHeightStdDev: N,
  receiverHeightStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "meteorological_correction",
    [c0, sourceHeight, receiverHeight, distance],
    [std(c0StdDev), std(sourceHeightStdDev), std(receiverHeightStdDev), std(distanceStdDev)],
    1,
    ["c0", "sourceHeight", "receiverHeight", "distance"],
  );
}
/**
 * Alternative ground attenuation, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction GROUND_ATTENUATION_ALTERNATIVE_U
 * @param meanHeight Mean height in m, finite and at least 0.
 * @param distance Distance in m, finite and greater than 0.
 * @param meanHeightStdDev Standard deviation of meanHeight, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function groundAttenuationAlternativeU(
  meanHeight: N,
  distance: N,
  meanHeightStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "ground_attenuation_alternative",
    [meanHeight, distance],
    [std(meanHeightStdDev), std(distanceStdDev)],
    1,
    ["meanHeight", "distance"],
  );
}
/**
 * Path length difference of the reflected and the direct ray, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction PATH_LENGTH_DIFFERENCE_U
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @param sourceHeightStdDev Standard deviation of sourceHeight, in its unit; an empty cell counts as 0.
 * @param receiverHeightStdDev Standard deviation of receiverHeight, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function pathLengthDifferenceU(
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
  sourceHeightStdDev: N,
  receiverHeightStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "path_length_difference",
    [sourceHeight, receiverHeight, distance],
    [std(sourceHeightStdDev), std(receiverHeightStdDev), std(distanceStdDev)],
    1,
    ["sourceHeight", "receiverHeight", "distance"],
  );
}
/**
 * Cosine of the angle of the specular ray, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction SPECULAR_COS_ANGLE_U
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @param sourceHeightStdDev Standard deviation of sourceHeight, in its unit; an empty cell counts as 0.
 * @param receiverHeightStdDev Standard deviation of receiverHeight, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function specularCosAngleU(
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
  sourceHeightStdDev: N,
  receiverHeightStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "specular_cos_angle",
    [sourceHeight, receiverHeight, distance],
    [std(sourceHeightStdDev), std(receiverHeightStdDev), std(distanceStdDev)],
    1,
    ["sourceHeight", "receiverHeight", "distance"],
  );
}
/**
 * Excess attenuation of the two-ray ground model, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction TWO_RAY_EXCESS_ATTENUATION_U
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param distance Horizontal distance in m, finite and greater than 0.
 * @param wavenumber Wavenumber in rad/m, finite and greater than 0.
 * @param reflection Reflection coefficient as a range of real and imaginary part.
 * @param sourceHeightStdDev Standard deviation of sourceHeight, in its unit; an empty cell counts as 0.
 * @param receiverHeightStdDev Standard deviation of receiverHeight, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @param wavenumberStdDev Standard deviation of wavenumber, in its unit; an empty cell counts as 0.
 * @param reflectionStdDev Standard deviation of reflection, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function twoRayExcessAttenuationU(
  sourceHeight: N,
  receiverHeight: N,
  distance: N,
  wavenumber: N,
  reflection: R,
  sourceHeightStdDev: N,
  receiverHeightStdDev: N,
  distanceStdDev: N,
  wavenumberStdDev: N,
  reflectionStdDev: R,
): U {
  return uncertain(
    "two_ray_excess_attenuation",
    [sourceHeight, receiverHeight, distance, wavenumber, ...list(reflection)],
    [
      std(sourceHeightStdDev),
      std(receiverHeightStdDev),
      std(distanceStdDev),
      std(wavenumberStdDev),
      ...stdList(reflectionStdDev),
    ],
    1,
    ["sourceHeight", "receiverHeight", "distance", "wavenumber", "reflection[1]", "reflection[2]"],
  );
}
/**
 * Normalised surface impedance of the Delany-Bazley model, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction DELANY_BAZLEY_IMPEDANCE_U
 * @param frequency Frequency in Hz, finite and greater than 0.
 * @param flowResistivity Flow resistivity in Pa s/m2, finite and greater than 0.
 * @param frequencyStdDev Standard deviation of frequency, in its unit; an empty cell counts as 0.
 * @param flowResistivityStdDev Standard deviation of flowResistivity, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function delanyBazleyImpedanceU(
  frequency: N,
  flowResistivity: N,
  frequencyStdDev: N,
  flowResistivityStdDev: N,
): U {
  return uncertain(
    "delany_bazley_impedance",
    [frequency, flowResistivity],
    [std(frequencyStdDev), std(flowResistivityStdDev)],
    2,
    ["frequency", "flowResistivity"],
  );
}
/**
 * Plane wave reflection coefficient of a surface, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction PLANE_WAVE_REFLECTION_COEFFICIENT_U
 * @param impedance Normalised impedance as a range of real and imaginary part.
 * @param cosAngle Cosine of the angle, from 0 to 1.
 * @param impedanceStdDev Standard deviation of impedance, in its unit; an empty cell counts as 0.
 * @param cosAngleStdDev Standard deviation of cosAngle, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function planeWaveReflectionCoefficientU(
  impedance: R,
  cosAngle: N,
  impedanceStdDev: R,
  cosAngleStdDev: N,
): U {
  return uncertain(
    "plane_wave_reflection_coefficient",
    [...list(impedance), cosAngle],
    [...stdList(impedanceStdDev), std(cosAngleStdDev)],
    2,
    ["impedance[1]", "impedance[2]", "cosAngle"],
  );
}
/**
 * Radius of curvature of a ray in a linear sound speed profile, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction RAY_RADIUS_OF_CURVATURE_U
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param launchAngle Launch angle in rad, finite.
 * @param soundSpeedStdDev Standard deviation of soundSpeed, in its unit; an empty cell counts as 0.
 * @param gradientStdDev Standard deviation of gradient, in its unit; an empty cell counts as 0.
 * @param launchAngleStdDev Standard deviation of launchAngle, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function rayRadiusOfCurvatureU(
  soundSpeed: N,
  gradient: N,
  launchAngle: N,
  soundSpeedStdDev: N,
  gradientStdDev: N,
  launchAngleStdDev: N,
): U {
  return uncertain(
    "ray_radius_of_curvature",
    [soundSpeed, gradient, launchAngle],
    [std(soundSpeedStdDev), std(gradientStdDev), std(launchAngleStdDev)],
    1,
    ["soundSpeed", "gradient", "launchAngle"],
  );
}
/**
 * Height of a ray at a distance, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction RAY_HEIGHT_U
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param launchAngle Launch angle in rad, finite.
 * @param distance Horizontal distance in m, finite.
 * @param soundSpeedStdDev Standard deviation of soundSpeed, in its unit; an empty cell counts as 0.
 * @param gradientStdDev Standard deviation of gradient, in its unit; an empty cell counts as 0.
 * @param launchAngleStdDev Standard deviation of launchAngle, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function rayHeightU(
  soundSpeed: N,
  gradient: N,
  launchAngle: N,
  distance: N,
  soundSpeedStdDev: N,
  gradientStdDev: N,
  launchAngleStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "ray_height",
    [soundSpeed, gradient, launchAngle, distance],
    [std(soundSpeedStdDev), std(gradientStdDev), std(launchAngleStdDev), std(distanceStdDev)],
    1,
    ["soundSpeed", "gradient", "launchAngle", "distance"],
  );
}
/**
 * Distance to the start of the shadow zone, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction SHADOW_ZONE_DISTANCE_U
 * @param sourceHeight Source height in m, finite and at least 0.
 * @param receiverHeight Receiver height in m, finite and at least 0.
 * @param soundSpeed Sound speed in m/s, finite and greater than 0.
 * @param gradient Sound speed gradient in 1/s, finite.
 * @param sourceHeightStdDev Standard deviation of sourceHeight, in its unit; an empty cell counts as 0.
 * @param receiverHeightStdDev Standard deviation of receiverHeight, in its unit; an empty cell counts as 0.
 * @param soundSpeedStdDev Standard deviation of soundSpeed, in its unit; an empty cell counts as 0.
 * @param gradientStdDev Standard deviation of gradient, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function shadowZoneDistanceU(
  sourceHeight: N,
  receiverHeight: N,
  soundSpeed: N,
  gradient: N,
  sourceHeightStdDev: N,
  receiverHeightStdDev: N,
  soundSpeedStdDev: N,
  gradientStdDev: N,
): U {
  return uncertain(
    "shadow_zone_distance",
    [sourceHeight, receiverHeight, soundSpeed, gradient],
    [
      std(sourceHeightStdDev),
      std(receiverHeightStdDev),
      std(soundSpeedStdDev),
      std(gradientStdDev),
    ],
    1,
    ["sourceHeight", "receiverHeight", "soundSpeed", "gradient"],
  );
}
/**
 * Level of a point source at a distance, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction POINT_SOURCE_LEVEL_U
 * @param soundPowerLevel Sound power level in dB, finite.
 * @param directivityFactor Directivity factor, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @param soundPowerLevelStdDev Standard deviation of soundPowerLevel, in its unit; an empty cell counts as 0.
 * @param directivityFactorStdDev Standard deviation of directivityFactor, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function pointSourceLevelU(
  soundPowerLevel: N,
  directivityFactor: N,
  distance: N,
  soundPowerLevelStdDev: N,
  directivityFactorStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "point_source_level",
    [soundPowerLevel, directivityFactor, distance],
    [std(soundPowerLevelStdDev), std(directivityFactorStdDev), std(distanceStdDev)],
    1,
    ["soundPowerLevel", "directivityFactor", "distance"],
  );
}
/**
 * Level change from spherical spreading between two distances, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction DIVERGENCE_BETWEEN_U
 * @param referenceDistance Reference distance in m, finite and greater than 0.
 * @param distance Distance in m, finite and greater than 0.
 * @param referenceDistanceStdDev Standard deviation of referenceDistance, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function divergenceBetweenU(
  referenceDistance: N,
  distance: N,
  referenceDistanceStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "divergence_between",
    [referenceDistance, distance],
    [std(referenceDistanceStdDev), std(distanceStdDev)],
    1,
    ["referenceDistance", "distance"],
  );
}
/**
 * Level of an infinite line source at a distance, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction LINE_SOURCE_LEVEL_U
 * @param soundPowerLevel Sound power level per length in dB, finite.
 * @param distance Distance in m, finite and greater than 0.
 * @param soundPowerLevelStdDev Standard deviation of soundPowerLevel, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function lineSourceLevelU(
  soundPowerLevel: N,
  distance: N,
  soundPowerLevelStdDev: N,
  distanceStdDev: N,
): U {
  return uncertain(
    "line_source_level",
    [soundPowerLevel, distance],
    [std(soundPowerLevelStdDev), std(distanceStdDev)],
    1,
    ["soundPowerLevel", "distance"],
  );
}
/**
 * Level of a finite line source at a distance, with standard deviations: one row of value, std_dev and note for each output.
 * @customfunction FINITE_LINE_SOURCE_LEVEL_U
 * @param soundPowerLevel Sound power level per length in dB, finite.
 * @param distance Distance in m, finite and greater than 0.
 * @param start Start of the line in m, finite.
 * @param end End of the line in m, finite and greater than start.
 * @param soundPowerLevelStdDev Standard deviation of soundPowerLevel, in its unit; an empty cell counts as 0.
 * @param distanceStdDev Standard deviation of distance, in its unit; an empty cell counts as 0.
 * @param startStdDev Standard deviation of start, in its unit; an empty cell counts as 0.
 * @param endStdDev Standard deviation of end, in its unit; an empty cell counts as 0.
 * @returns Rows of value, std_dev and note; the note is empty or a near_limit warning.
 */
export function finiteLineSourceLevelU(
  soundPowerLevel: N,
  distance: N,
  start: N,
  end: N,
  soundPowerLevelStdDev: N,
  distanceStdDev: N,
  startStdDev: N,
  endStdDev: N,
): U {
  return uncertain(
    "finite_line_source_level",
    [soundPowerLevel, distance, start, end],
    [std(soundPowerLevelStdDev), std(distanceStdDev), std(startStdDev), std(endStdDev)],
    1,
    ["soundPowerLevel", "distance", "start", "end"],
  );
}
