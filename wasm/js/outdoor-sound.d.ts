/** Status kinds of the C library and the module call error. */
export const STATUS: Readonly<{
  OK: 0;
  INVALID_INPUT: 1;
  NO_VALUE: 2;
  NULL_POINTER: 3;
  PANIC: 4;
  UNKNOWN: 5;
  BAD_CALL: 100;
}>;

/** Result object of a complex function. */
export interface Complex {
  readonly re: number;
  readonly im: number;
}

/** Point argument. */
export interface Point {
  x: number;
  y: number;
}

/** Error of a failed call. */
export class OutdoorSoundError extends Error {
  constructor(status: number, code: string, input: string, reason: string);
  status: number;
  code: string;
  input: string;
  reason: string;
}

/** A number with a standard deviation. */
export interface Measured {
  value: number;
  stdDev: number;
}

/** A plain number or a measured number. */
export type Input = number | Measured;

/** Complex argument with plain or measured parts. */
export interface MeasuredComplex {
  re: Input;
  im: Input;
}

/** Point argument with plain or measured coordinates. */
export interface MeasuredPoint {
  x: Input;
  y: Input;
}

/** Last argument of an uncertain call: a correlation matrix (rows or one flat list) over the flat inputs. */
export interface UncertainOptions {
  correlation?: ArrayLike<number> | ArrayLike<ArrayLike<number>>;
}

/** Result of an uncertain call with one output. */
export interface UncertainResult {
  readonly value: number;
  readonly stdDev: number;
  readonly gradient: readonly number[];
  readonly warnings: readonly string[];
  readonly unavailable: Readonly<Record<string, string>>;
}

/** Result of an uncertain call with a complex output. */
export interface UncertainComplex {
  readonly re: UncertainResult;
  readonly im: UncertainResult;
  readonly warnings: readonly string[];
  readonly unavailable: Readonly<Record<string, string>>;
}

/** Members of one precision object. */
export interface Functions {
  call(name: string, args: ArrayLike<number>): number | Complex;
  propagate(name: string, values: ArrayLike<number>, stdDevs: ArrayLike<number>, correlation?: ArrayLike<number> | ArrayLike<ArrayLike<number>>): UncertainResult | UncertainComplex;
  saturationPressureRatio(temperature: number): number;
  saturationPressureRatio(temperature: Input, options?: UncertainOptions): UncertainResult;
  molarConcentrationWaterVapour(relativeHumidity: number, temperature: number, pressure: number): number;
  molarConcentrationWaterVapour(relativeHumidity: Input, temperature: Input, pressure: Input, options?: UncertainOptions): UncertainResult;
  relaxationFrequencyOxygen(molarConcentration: number, pressure: number): number;
  relaxationFrequencyOxygen(molarConcentration: Input, pressure: Input, options?: UncertainOptions): UncertainResult;
  relaxationFrequencyNitrogen(molarConcentration: number, temperature: number, pressure: number): number;
  relaxationFrequencyNitrogen(molarConcentration: Input, temperature: Input, pressure: Input, options?: UncertainOptions): UncertainResult;
  attenuationCoefficient(frequency: number, temperature: number, relativeHumidity: number, pressure: number): number;
  attenuationCoefficient(frequency: Input, temperature: Input, relativeHumidity: Input, pressure: Input, options?: UncertainOptions): UncertainResult;
  barrierPathDifference(source: Point, edge: Point, receiver: Point): number;
  barrierPathDifference(source: MeasuredPoint, edge: MeasuredPoint, receiver: MeasuredPoint, options?: UncertainOptions): UncertainResult;
  fresnelNumber(pathDifference: number, wavelength: number): number;
  fresnelNumber(pathDifference: Input, wavelength: Input, options?: UncertainOptions): UncertainResult;
  barrierAttenuation(pathDifference: number, wavelength: number, c2: number, c3: number, meteorologicalFactor: number): number;
  barrierAttenuation(pathDifference: Input, wavelength: Input, c2: Input, c3: Input, meteorologicalFactor: Input, options?: UncertainOptions): UncertainResult;
  kurzeAndersonAttenuation(fresnelNumber: number): number;
  kurzeAndersonAttenuation(fresnelNumber: Input, options?: UncertainOptions): UncertainResult;
  receiverLevel(soundPowerLevel: number, directivityCorrection: number, attenuations: ArrayLike<number>): number;
  meteorologicalCorrection(c0: number, sourceHeight: number, receiverHeight: number, distance: number): number;
  meteorologicalCorrection(c0: Input, sourceHeight: Input, receiverHeight: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  aWeightedLevel(bandLevels: ArrayLike<number>, aCorrections: ArrayLike<number>): number;
  groundAttenuationAlternative(meanHeight: number, distance: number): number;
  groundAttenuationAlternative(meanHeight: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  pathLengthDifference(sourceHeight: number, receiverHeight: number, distance: number): number;
  pathLengthDifference(sourceHeight: Input, receiverHeight: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  specularCosAngle(sourceHeight: number, receiverHeight: number, distance: number): number;
  specularCosAngle(sourceHeight: Input, receiverHeight: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  twoRayExcessAttenuation(sourceHeight: number, receiverHeight: number, distance: number, wavenumber: number, reflection: Complex): number;
  twoRayExcessAttenuation(sourceHeight: Input, receiverHeight: Input, distance: Input, wavenumber: Input, reflection: MeasuredComplex, options?: UncertainOptions): UncertainResult;
  delanyBazleyImpedance(frequency: number, flowResistivity: number): Complex;
  delanyBazleyImpedance(frequency: Input, flowResistivity: Input, options?: UncertainOptions): UncertainComplex;
  planeWaveReflectionCoefficient(impedance: Complex, cosAngle: number): Complex;
  planeWaveReflectionCoefficient(impedance: MeasuredComplex, cosAngle: Input, options?: UncertainOptions): UncertainComplex;
  rayRadiusOfCurvature(soundSpeed: number, gradient: number, launchAngle: number): number;
  rayRadiusOfCurvature(soundSpeed: Input, gradient: Input, launchAngle: Input, options?: UncertainOptions): UncertainResult;
  rayHeight(soundSpeed: number, gradient: number, launchAngle: number, distance: number): number;
  rayHeight(soundSpeed: Input, gradient: Input, launchAngle: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  shadowZoneDistance(sourceHeight: number, receiverHeight: number, soundSpeed: number, gradient: number): number;
  shadowZoneDistance(sourceHeight: Input, receiverHeight: Input, soundSpeed: Input, gradient: Input, options?: UncertainOptions): UncertainResult;
  pointSourceLevel(soundPowerLevel: number, directivityFactor: number, distance: number): number;
  pointSourceLevel(soundPowerLevel: Input, directivityFactor: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  divergenceBetween(referenceDistance: number, distance: number): number;
  divergenceBetween(referenceDistance: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  lineSourceLevel(soundPowerLevel: number, distance: number): number;
  lineSourceLevel(soundPowerLevel: Input, distance: Input, options?: UncertainOptions): UncertainResult;
  finiteLineSourceLevel(soundPowerLevel: number, distance: number, start: number, end: number): number;
  finiteLineSourceLevel(soundPowerLevel: Input, distance: Input, start: Input, end: Input, options?: UncertainOptions): UncertainResult;
}

/** A loaded module. */
export interface OutdoorSound {
  readonly version: string;
  readonly exports: Record<string, unknown>;
  readonly functionNames: readonly string[];
  readonly f64: Functions;
  readonly f32: Functions;
}

/** Load the module from bytes or a compiled module; with no argument, load the packaged .wasm file. */
export function load(source?: ArrayBuffer | ArrayBufferView | WebAssembly.Module): Promise<OutdoorSound>;
