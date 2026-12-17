import { readFile } from "node:fs/promises";

/** One `R` line of the results file, for the f64 side; `expected` is empty for an error row. */
export interface ResultRow {
  fn: number;
  args: number[];
  expected: number[];
  status: number;
}

const view = new DataView(new ArrayBuffer(8));

/** Converts 16 hex digits of a binary64 value to a number. */
export function fromBits(hex: string): number {
  if (!/^[0-9a-f]{16}$/.test(hex)) {
    throw new Error(`not a 16 digit hex field: ${hex}`);
  }
  view.setBigUint64(0, BigInt(`0x${hex}`));
  return view.getFloat64(0);
}

/** Converts a number to 16 hex digits of its binary64 bits. */
export function toBits(value: number): string {
  view.setFloat64(0, value);
  return view.getBigUint64(0).toString(16).padStart(16, "0");
}

/** A `-` field is none; otherwise a list with `;` between the values. */
function values(field: string): number[] {
  return field === "-" ? [] : field.split(";").map(fromBits);
}

/** Reads the `R` lines with precision f64 of the native results file. */
export async function readResults(path: string): Promise<ResultRow[]> {
  const lines = (await readFile(path, "utf8")).split("\n");
  return lines
    .map((line) => line.split("\t"))
    .filter((f) => f[0] === "R" && f[1] === "f64")
    .map((f) => ({
      fn: Number(f[2]),
      args: values(f[4] ?? "-"),
      expected: values(f[5] ?? "-"),
      status: Number(f[6]),
    }));
}

/** Counts the data rows of a fixture file: `#` lines and the header are skipped. */
export async function countFixtureRows(path: string): Promise<number> {
  const lines = (await readFile(path, "utf8")).split("\n");
  return lines.filter((line) => line !== "" && !line.startsWith("#")).length - 1;
}
