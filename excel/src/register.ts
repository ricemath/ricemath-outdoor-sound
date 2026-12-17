// Entry of the shared runtime: loads the wasm module and associates every custom function.
import { load } from "../../wasm/js/outdoor-sound.js";
import { ExcelErrorCode, setEngine, setErrorFactory } from "./engine.ts";
import * as f from "./functions.ts";

// The few parts of the Office globals that this file uses (no typings package).
declare const Office: { onReady(callback: () => Promise<void>): Promise<unknown> } | undefined;
declare const CustomFunctions: {
  associate(id: string, fn: (...args: never[]) => unknown): void;
  Error: new (code: string, message: string) => Error;
  ErrorCode: { invalidNumber: string; notAvailable: string; invalidValue: string };
};

/** The function of every id of `functions.json`. */
export const associations: Readonly<Record<string, (...args: never[]) => unknown>> = {
  SATURATION_PRESSURE_RATIO: f.saturationPressureRatio,
  MOLAR_CONCENTRATION_WATER_VAPOUR: f.molarConcentrationWaterVapour,
  RELAXATION_FREQUENCY_OXYGEN: f.relaxationFrequencyOxygen,
  RELAXATION_FREQUENCY_NITROGEN: f.relaxationFrequencyNitrogen,
  ATTENUATION_COEFFICIENT: f.attenuationCoefficient,
  BARRIER_PATH_DIFFERENCE: f.barrierPathDifference,
  FRESNEL_NUMBER: f.fresnelNumber,
  BARRIER_ATTENUATION: f.barrierAttenuation,
  KURZE_ANDERSON_ATTENUATION: f.kurzeAndersonAttenuation,
  RECEIVER_LEVEL: f.receiverLevel,
  METEOROLOGICAL_CORRECTION: f.meteorologicalCorrection,
  A_WEIGHTED_LEVEL: f.aWeightedLevel,
  GROUND_ATTENUATION_ALTERNATIVE: f.groundAttenuationAlternative,
  PATH_LENGTH_DIFFERENCE: f.pathLengthDifference,
  SPECULAR_COS_ANGLE: f.specularCosAngle,
  TWO_RAY_EXCESS_ATTENUATION: f.twoRayExcessAttenuation,
  DELANY_BAZLEY_IMPEDANCE: f.delanyBazleyImpedance,
  PLANE_WAVE_REFLECTION_COEFFICIENT: f.planeWaveReflectionCoefficient,
  RAY_RADIUS_OF_CURVATURE: f.rayRadiusOfCurvature,
  RAY_HEIGHT: f.rayHeight,
  SHADOW_ZONE_DISTANCE: f.shadowZoneDistance,
  POINT_SOURCE_LEVEL: f.pointSourceLevel,
  DIVERGENCE_BETWEEN: f.divergenceBetween,
  LINE_SOURCE_LEVEL: f.lineSourceLevel,
  FINITE_LINE_SOURCE_LEVEL: f.finiteLineSourceLevel,
};

async function start(): Promise<void> {
  const response = await fetch(new URL("ricemath_outdoor_sound_wasm.wasm", import.meta.url));
  if (!response.ok) {
    throw new Error(`cannot fetch the wasm module: HTTP ${String(response.status)}`);
  }
  setEngine(await load(await response.arrayBuffer()));
  const codes = {
    [ExcelErrorCode.NUM]: CustomFunctions.ErrorCode.invalidNumber,
    [ExcelErrorCode.NA]: CustomFunctions.ErrorCode.notAvailable,
    [ExcelErrorCode.VALUE]: CustomFunctions.ErrorCode.invalidValue,
  };
  setErrorFactory((code, message) => new CustomFunctions.Error(codes[code], message));
  for (const [id, fn] of Object.entries(associations)) {
    CustomFunctions.associate(id, fn);
  }
}

// `Office` exists only where office.js is loaded; Node tests import the map alone.
if (typeof Office !== "undefined") {
  void Office.onReady(start);
}
