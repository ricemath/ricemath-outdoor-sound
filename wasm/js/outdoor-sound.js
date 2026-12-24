// JavaScript wrapper of the outdoor sound WebAssembly module.
// The wrapper computes nothing: every number comes from the module.

const PREFIX = 'rm_outdoorsound_wasm_';

/** Status kinds of the C library and the module call error. */
export const STATUS = Object.freeze({
  OK: 0,
  INVALID_INPUT: 1,
  NO_VALUE: 2,
  NULL_POINTER: 3,
  PANIC: 4,
  UNKNOWN: 5,
  BAD_CALL: 100,
});

/** Error of a failed call. */
export class OutdoorSoundError extends Error {
  /**
   * @param {number} status full status code
   * @param {string} code status kind name
   * @param {string} input detail field name
   * @param {string} reason detail reason text
   */
  constructor(status, code, input, reason) {
    super(`${code}${input ? ` (${input})` : ''}: ${reason}`);
    this.name = 'OutdoorSoundError';
    this.status = status;
    this.code = code;
    this.input = input;
    this.reason = reason;
  }
}

// Argument markers: a name is one value; 'name...' is a list of the rest;
// 'name[]' is a list written with its length before it (for two lists).
// Each row is [member, function name, argument names].
/** @type {[string, string, string[]][]} */
const TABLE = [
  ['saturationPressureRatio', 'saturation_pressure_ratio', ['temperature']],
  ['molarConcentrationWaterVapour', 'molar_concentration_water_vapour', ['relativeHumidity', 'temperature', 'pressure']],
  ['relaxationFrequencyOxygen', 'relaxation_frequency_oxygen', ['molarConcentration', 'pressure']],
  ['relaxationFrequencyNitrogen', 'relaxation_frequency_nitrogen', ['molarConcentration', 'temperature', 'pressure']],
  ['attenuationCoefficient', 'attenuation_coefficient', ['frequency', 'temperature', 'relativeHumidity', 'pressure']],
  ['barrierPathDifference', 'barrier_path_difference', ['source', 'edge', 'receiver']],
  ['fresnelNumber', 'fresnel_number', ['pathDifference', 'wavelength']],
  ['barrierAttenuation', 'barrier_attenuation', ['pathDifference', 'wavelength', 'c2', 'c3', 'meteorologicalFactor']],
  ['kurzeAndersonAttenuation', 'kurze_anderson_attenuation', ['fresnelNumber']],
  ['receiverLevel', 'receiver_level', ['soundPowerLevel', 'directivityCorrection', 'attenuations...']],
  ['meteorologicalCorrection', 'meteorological_correction', ['c0', 'sourceHeight', 'receiverHeight', 'distance']],
  ['aWeightedLevel', 'a_weighted_level', ['bandLevels[]', 'aCorrections...']],
  ['groundAttenuationAlternative', 'ground_attenuation_alternative', ['meanHeight', 'distance']],
  ['pathLengthDifference', 'path_length_difference', ['sourceHeight', 'receiverHeight', 'distance']],
  ['specularCosAngle', 'specular_cos_angle', ['sourceHeight', 'receiverHeight', 'distance']],
  ['twoRayExcessAttenuation', 'two_ray_excess_attenuation', ['sourceHeight', 'receiverHeight', 'distance', 'wavenumber', 'reflection']],
  ['delanyBazleyImpedance', 'delany_bazley_impedance', ['frequency', 'flowResistivity']],
  ['planeWaveReflectionCoefficient', 'plane_wave_reflection_coefficient', ['impedance', 'cosAngle']],
  ['rayRadiusOfCurvature', 'ray_radius_of_curvature', ['soundSpeed', 'gradient', 'launchAngle']],
  ['rayHeight', 'ray_height', ['soundSpeed', 'gradient', 'launchAngle', 'distance']],
  ['shadowZoneDistance', 'shadow_zone_distance', ['sourceHeight', 'receiverHeight', 'soundSpeed', 'gradient']],
  ['pointSourceLevel', 'point_source_level', ['soundPowerLevel', 'directivityFactor', 'distance']],
  ['divergenceBetween', 'divergence_between', ['referenceDistance', 'distance']],
  ['lineSourceLevel', 'line_source_level', ['soundPowerLevel', 'distance']],
  ['finiteLineSourceLevel', 'finite_line_source_level', ['soundPowerLevel', 'distance', 'start', 'end']],
];

// Functions with a complex result: field names of the result object.
const COMPLEX = new Set(['delany_bazley_impedance', 'plane_wave_reflection_coefficient']);

/** @param {unknown} v @returns {number[]} */
function flatten(v) {
  if (typeof v === 'number') return [v];
  if (typeof v === 'object' && v !== null) {
    if ('re' in v && 'im' in v) return [/** @type {any} */ (v).re, /** @type {any} */ (v).im];
    if ('x' in v && 'y' in v) return [/** @type {any} */ (v).x, /** @type {any} */ (v).y];
    if (typeof /** @type {any} */ (v)[Symbol.iterator] === 'function') return Array.from(/** @type {Iterable<number>} */ (v));
  }
  throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', '', 'argument is not a number or a list of numbers');
}

/** @param {unknown} v @returns {boolean} */
function isRiceUncertain(v) {
  if (typeof v !== 'object' || v === null) return false;
  const o = /** @type {any} */ (v);
  if (o.constructor?.name === 'Uncertain') return true;
  return !('stdDev' in o) && 'mean' in o && ('std' in o || 'sd' in o || 'sigma' in o || 'variance' in o);
}

/** @param {unknown} v @returns {boolean} */
function isMeasured(v) {
  return typeof v === 'object' && v !== null && 'value' in v && 'stdDev' in v;
}

/**
 * Slow path test, run only after the numeric check failed: does an argument hold a record?
 * @param {unknown[]} args @param {number} count
 */
function hasRecord(args, count) {
  const part = (/** @type {unknown} */ v) => {
    if (isRiceUncertain(v)) {
      throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', '', 'a RiceMath Uncertain object is not accepted: its correlations would be lost; pass { value, stdDev } records and a correlation matrix instead');
    }
    return isMeasured(v);
  };
  for (let i = 0; i < count; i += 1) {
    const v = /** @type {any} */ (args[i]);
    if (typeof v !== 'object' || v === null) continue;
    if (part(v)) return true;
    if (('re' in v && 'im' in v && (part(v.re) || part(v.im))) || ('x' in v && 'y' in v && (part(v.x) || part(v.y)))) return true;
  }
  return false;
}

/**
 * Split one argument into [value, stdDev, name] items.
 * @param {unknown} v @param {string} label @returns {[number, number, string][]}
 */
function measuredItems(v, label) {
  /** @type {(x: unknown, name: string) => [number, number, string]} */
  const one = (x, name) => {
    if (typeof x === 'number') return [x, 0, name];
    if (isRiceUncertain(x)) {
      throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', name, 'a RiceMath Uncertain object is not accepted: its correlations would be lost; pass { value, stdDev } records and a correlation matrix instead');
    }
    if (isMeasured(x)) {
      const r = /** @type {any} */ (x);
      if (typeof r.value !== 'number') throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', name, 'value must be a number');
      if (typeof r.stdDev !== 'number' || !Number.isFinite(r.stdDev) || r.stdDev < 0) {
        throw new OutdoorSoundError(6, 'bad_std_dev', name, 'stdDev is negative, infinite or NaN');
      }
      return [r.value, r.stdDev, name];
    }
    throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', name, 'argument is not a number or a { value, stdDev } record');
  };
  const o = /** @type {any} */ (v);
  if (typeof o === 'object' && o !== null && !isMeasured(o)) {
    if ('re' in o && 'im' in o) return [one(o.re, `${label}Re`), one(o.im, `${label}Im`)];
    if ('x' in o && 'y' in o) return [one(o.x, `${label}X`), one(o.y, `${label}Y`)];
  }
  return [one(o, label)];
}

/**
 * Load the module. With no argument, load the .wasm file packaged next to this file.
 * @param {ArrayBuffer | ArrayBufferView | WebAssembly.Module} [source]
 */
export async function load(source) {
  /** @type {WebAssembly.Module} */
  let module;
  if (source instanceof WebAssembly.Module) {
    module = source;
  } else if (source === undefined) {
    // No argument: load the .wasm file packaged next to this file.
    const url = new URL('./outdoor-sound.wasm', import.meta.url);
    if (/** @type {any} */ (globalThis).process?.versions?.node) {
      // @ts-ignore: Node modules have no type package here.
      const { readFile } = await import('node:fs/promises');
      // @ts-ignore: Node modules have no type package here.
      const { fileURLToPath } = await import('node:url');
      module = await WebAssembly.compile(await readFile(fileURLToPath(url)));
    } else {
      module = await WebAssembly.compile(await (await fetch(url)).arrayBuffer());
    }
  } else {
    module = await WebAssembly.compile(/** @type {BufferSource} */ (source));
  }
  const instance = await WebAssembly.instantiate(module, {});
  const ex = /** @type {Record<string, any>} */ (instance.exports);
  const fn = (/** @type {string} */ n) => ex[PREFIX + n];
  const memory = /** @type {WebAssembly.Memory} */ (ex.memory);

  const text = (/** @type {number} */ address) => {
    if (address === 0) return '';
    const bytes = new Uint8Array(memory.buffer);
    let end = address;
    while (bytes[end] !== 0) end += 1;
    return new TextDecoder().decode(bytes.subarray(address, end));
  };

  const count = fn('function_count')();
  /** @type {string[]} */
  const functionNames = [];
  for (let i = 0; i < count; i += 1) functionNames.push(text(fn('function_name')(i)));
  Object.freeze(functionNames);

  const fail = (/** @type {number} */ status) => {
    const view = new DataView(memory.buffer);
    const base = fn('error_ptr')();
    const bytes = new Uint8Array(memory.buffer);
    const field = (/** @type {number} */ off, /** @type {number} */ len) => {
      let end = base + off;
      while (end < base + off + len && bytes[end] !== 0) end += 1;
      return new TextDecoder().decode(bytes.subarray(base + off, end));
    };
    const code = view.getInt32(base, true) || status;
    return new OutdoorSoundError(status || code, text(fn('status_name')(status)), field(48, 32), field(80, 128));
  };

  const make = (/** @type {string} */ callName) => {
    const call = (/** @type {string} */ name, /** @type {ArrayLike<number>} */ args) => {
      const number = functionNames.indexOf(name);
      if (number < 0) {
        throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', 'name', `unknown function ${String(name)}`);
      }
      const list = Array.from(args);
      const address = fn('args')(list.length);
      if (address === 0) throw fail(STATUS.BAD_CALL);
      new Float64Array(memory.buffer, address, list.length).set(list);
      const status = fn(callName)(number);
      if (status !== 0) throw fail(status);
      const out = new Float64Array(memory.buffer, fn('result_ptr')(), fn('result_len')());
      const values = Array.from(out);
      if (COMPLEX.has(name)) return Object.freeze({ re: values[0], im: values[1] });
      return values[0];
    };
    /**
     * Propagate uncertainty. `inputs` are [value, stdDev, name] items in the flat input order;
     * `correlation` is null or a square matrix (rows or flat list) over those inputs.
     * @param {string} member @param {string} name
     * @param {[number, number, string][]} inputs @param {unknown} correlation
     */
    const propagate = (member, name, inputs, correlation) => {
      const number = functionNames.indexOf(name);
      const n = number < 0 ? 0 : fn('propagate_inputs')(number);
      if (n === 0) {
        throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', '', `${member} has no uncertainty form`);
      }
      const k = fn('propagate_outputs')(number);
      /** @type {number[]} */
      const list = [...inputs.map((i) => i[0]), ...inputs.map((i) => i[1])];
      if (correlation !== undefined && correlation !== null) {
        const flat = Array.from(/** @type {any} */ (correlation)).flatMap((/** @type {any} */ row) => (typeof row === 'number' ? [row] : Array.from(row)));
        list.push(.../** @type {number[]} */ (flat));
      }
      const address = fn('args')(list.length);
      if (address === 0) throw fail(STATUS.BAD_CALL);
      new Float64Array(memory.buffer, address, list.length).set(list);
      const status = fn(callName === 'call' ? 'propagate' : 'propagate_f32')(number);
      if (status !== 0) throw fail(status);
      const out = Array.from(new Float64Array(memory.buffer, fn('result_ptr')(), fn('result_len')()));
      /** @type {string[]} */
      const warnings = [];
      const rows = [];
      for (let r = 0; r < k; r += 1) {
        const base = r * (3 + n);
        const note = out[base + 2];
        const kind = note & 255;
        const where = (note >> 8) & 255;
        /** @type {string[]} */
        const own = [];
        if (kind === 1) {
          const text = `near_limit: ${inputs[where - 1]?.[2] ?? ''}`;
          own.push(text);
          if (!warnings.includes(text)) warnings.push(text);
        }
        rows.push(Object.freeze({ value: out[base], stdDev: out[base + 1], gradient: Object.freeze(out.slice(base + 3, base + 3 + n)), warnings: Object.freeze(own), unavailable: Object.freeze({}) }));
      }
      for (const w of warnings) console.warn(`outdoor-sound ${member}: ${w}`);
      if (k === 2) return Object.freeze({ re: rows[0], im: rows[1], warnings: Object.freeze(warnings), unavailable: Object.freeze({}) });
      return rows[0];
    };
    /** @type {Record<string, (...args: never[]) => unknown>} */
    const api = { call };
    // Not enumerable: it is a generic entry, not one outdoor-sound function, so lists of the members skip it.
    Object.defineProperty(api, 'propagate', {
      enumerable: false,
      value: (/** @type {string} */ name, /** @type {number[]} */ values, /** @type {number[]} */ stdDevs, /** @type {unknown} */ correlation) => propagate(name, name, values.map((v, i) => [v, stdDevs[i], `input${i + 1}`]), correlation),
    });
    for (const [member, name, argNames] of TABLE) {
      api[member] = (/** @type {unknown[]} */ ...args) => {
        // Numeric check first: records are inspected only when it fails.
        let plain = args.length === argNames.length;
        for (let i = 0; plain && i < args.length; i += 1) plain = typeof args[i] === 'number';
        if (!plain && hasRecord(args, argNames.length)) {
          /** @type {[number, number, string][]} */
          const inputs = [];
          argNames.forEach((a, i) => {
            if (/\[\]$|\.\.\.$/.test(a)) throw new OutdoorSoundError(STATUS.BAD_CALL, 'bad_call', a, `${member} has no uncertainty form`);
            inputs.push(...measuredItems(args[i], a));
          });
          const options = /** @type {any} */ (args[argNames.length]);
          return propagate(member, name, inputs, options?.correlation);
        }
        /** @type {number[]} */
        const flat = [];
        argNames.forEach((/** @type {string} */ a, /** @type {number} */ i) => {
          const v = flatten(args[i]);
          if (a.endsWith('[]')) flat.push(v.length);
          flat.push(...v);
        });
        return call(name, flat);
      };
    }
    return Object.freeze(api);
  };

  return Object.freeze({
    version: text(fn('version')()),
    exports: ex,
    functionNames,
    f64: make('call'),
    f32: make('call_f32'),
  });
}
