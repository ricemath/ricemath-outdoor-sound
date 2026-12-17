import { call, engine } from './engine.ts';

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
