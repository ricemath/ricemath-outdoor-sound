import type { OutdoorSound } from "../../wasm/js/outdoor-sound.js";

/** Error codes that Excel shows in a cell. */
export const ExcelErrorCode = {
  NUM: "#NUM!",
  NA: "#N/A",
  VALUE: "#VALUE!",
} as const;

export type ExcelErrorCode = (typeof ExcelErrorCode)[keyof typeof ExcelErrorCode];

/** Makes the error that a custom function throws. */
export type ErrorFactory = (code: ExcelErrorCode, message: string) => Error;

const STATUS_INVALID_INPUT = 1;
const STATUS_NO_VALUE = 2;

let current: OutdoorSound | undefined;

let makeError: ErrorFactory = (code, message) => new Error(`${code} ${message}`);

/** Sets the loaded wasm module that all functions use. */
export function setEngine(module: OutdoorSound): void {
  current = module;
}

/** Returns the loaded module; throws before `setEngine`. */
export function engine(): OutdoorSound {
  if (current === undefined) {
    throw new Error("engine not set: call setEngine first");
  }
  return current;
}

/** Sets the error factory (the add-in passes `CustomFunctions.Error`). */
export function setErrorFactory(factory: ErrorFactory): void {
  makeError = factory;
}

interface StatusError extends Error {
  status: number;
  input: string;
  reason: string;
}

function isStatusError(value: unknown): value is StatusError {
  return (
    value instanceof Error &&
    "status" in value &&
    typeof value.status === "number" &&
    "input" in value &&
    typeof value.input === "string" &&
    "reason" in value &&
    typeof value.reason === "string"
  );
}

/** Runs one wrapper call and maps an `OutdoorSoundError` to an Excel error. */
export function call<T>(fn: () => T): T {
  try {
    return fn();
  } catch (error) {
    if (!isStatusError(error)) {
      throw error;
    }
    // The low byte of the status is its kind; the higher bytes name the input.
    const kind = error.status & 0xff;
    if (kind === STATUS_INVALID_INPUT || kind === STATUS_NO_VALUE) {
      const named = error.input === "" ? error.reason : `${error.input}: ${error.reason}`;
      throw makeError(ExcelErrorCode.NUM, named);
    }
    throw makeError(ExcelErrorCode.VALUE, error.message);
  }
}
