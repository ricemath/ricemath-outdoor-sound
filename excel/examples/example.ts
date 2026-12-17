//! Prints the cells of a small worksheet as an Excel user sees them.
import { readFileSync } from "node:fs";
import { load } from "../../wasm/js/outdoor-sound.js";
import { call, setEngine } from "../src/engine.ts";
import {
  attenuationCoefficient,
  fresnelNumber,
  kurzeAndersonAttenuation,
  pointSourceLevel,
  saturationPressureRatio,
} from "../src/functions.ts";

const path = process.argv[2];
if (path === undefined) {
  throw new Error("usage: example.ts <path of the .wasm file>");
}
const module = await load(readFileSync(path));
setEngine(module);

/** Shows a number with 12 significant digits. */
const show = (value: number): string => String(Number(value.toPrecision(12)));

/** One cell: the formula and its value, or the error that Excel shows. */
function cell(formula: string, evaluate: () => number): void {
  try {
    console.log(`${formula} = ${show(evaluate())}`);
  } catch (error) {
    const text = error instanceof Error ? error.message : String(error);
    const code = text.split(" ")[0] ?? "";
    console.log(`${formula} = ${code}  (hover: ${text.slice(code.length + 1)})`);
  }
}

cell("=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15)", () => saturationPressureRatio(293.15));
cell("=OUTDOORSOUND.ATTENUATION_COEFFICIENT(1000, 293.15, 50, 101.325)", () =>
  attenuationCoefficient(1000, 293.15, 50, 101.325),
);
cell("=OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.343)", () => fresnelNumber(0.5, 0.343));
cell("=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(1)", () => kurzeAndersonAttenuation(1));
cell("=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)", () => pointSourceLevel(100, 1, 10));
cell("=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-1)", () => saturationPressureRatio(-1));
cell("=OUTDOORSOUND.UNKNOWN_CALL()", () => call(() => module.f64.call("unknown", [])[0] ?? 0));
