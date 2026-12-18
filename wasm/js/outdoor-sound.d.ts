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

/** Members of one precision object. */
export interface Functions {
  call(name: string, args: ArrayLike<number>): number | Complex;
  saturationPressureRatio(temperature: number): number;
  molarConcentrationWaterVapour(relativeHumidity: number, temperature: number, pressure: number): number;
  relaxationFrequencyOxygen(molarConcentration: number, pressure: number): number;
  relaxationFrequencyNitrogen(molarConcentration: number, temperature: number, pressure: number): number;
  attenuationCoefficient(frequency: number, temperature: number, relativeHumidity: number, pressure: number): number;
  barrierPathDifference(source: Point, edge: Point, receiver: Point): number;
  fresnelNumber(pathDifference: number, wavelength: number): number;
  barrierAttenuation(pathDifference: number, wavelength: number, c2: number, c3: number, meteorologicalFactor: number): number;
  kurzeAndersonAttenuation(fresnelNumber: number): number;
  receiverLevel(soundPowerLevel: number, directivityCorrection: number, attenuations: ArrayLike<number>): number;
  meteorologicalCorrection(c0: number, sourceHeight: number, receiverHeight: number, distance: number): number;
  aWeightedLevel(bandLevels: ArrayLike<number>, aCorrections: ArrayLike<number>): number;
  groundAttenuationAlternative(meanHeight: number, distance: number): number;
  pathLengthDifference(sourceHeight: number, receiverHeight: number, distance: number): number;
  specularCosAngle(sourceHeight: number, receiverHeight: number, distance: number): number;
  twoRayExcessAttenuation(sourceHeight: number, receiverHeight: number, distance: number, wavenumber: number, reflection: Complex): number;
  delanyBazleyImpedance(frequency: number, flowResistivity: number): Complex;
  planeWaveReflectionCoefficient(impedance: Complex, cosAngle: number): Complex;
  rayRadiusOfCurvature(soundSpeed: number, gradient: number, launchAngle: number): number;
  rayHeight(soundSpeed: number, gradient: number, launchAngle: number, distance: number): number;
  shadowZoneDistance(sourceHeight: number, receiverHeight: number, soundSpeed: number, gradient: number): number;
  pointSourceLevel(soundPowerLevel: number, directivityFactor: number, distance: number): number;
  divergenceBetween(referenceDistance: number, distance: number): number;
  lineSourceLevel(soundPowerLevel: number, distance: number): number;
  finiteLineSourceLevel(soundPowerLevel: number, distance: number, start: number, end: number): number;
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
