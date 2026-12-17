import { readFile } from "node:fs/promises";

/** One `R` line of the results file, for the f64 side. */
export interface ResultRow {
  /** Index into the function names of the wrapper. */
  fn: number;
  args: number[];
  /** Expected result values; empty for an error row. */
  expected: number[];
  status: number;
  /** Name of the failed input, or none. */
  field: string | undefined;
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
  const rows: ResultRow[] = [];
  for (const line of (await readFile(path, "utf8")).split("\n")) {
    if (!line.startsWith("R\t")) {
      continue;
    }
    const [, precision, fn, , args, expected, status, field] = line.split("\t");
    if (precision !== "f64") {
      continue;
    }
    if (
      fn === undefined ||
      args === undefined ||
      expected === undefined ||
      status === undefined ||
      field === undefined
    ) {
      throw new Error(`short R line: ${line}`);
    }
    rows.push({
      fn: Number(fn),
      args: values(args),
      expected: values(expected),
      status: Number(status),
      field: field === "-" ? undefined : field,
    });
  }
  return rows;
}

/** Counts the data rows of a fixture file: `#` lines and the header are skipped. */
export async function countFixtureRows(path: string): Promise<number> {
  const lines = (await readFile(path, "utf8"))
    .split("\n")
    .filter((line) => line !== "" && !line.startsWith("#"));
  return lines.slice(1).filter((line) => line.split("\t").length > 1).length;
}
