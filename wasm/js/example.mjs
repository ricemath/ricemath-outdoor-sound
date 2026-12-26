import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './outdoor-sound.js';

const m = await load(readFileSync(process.argv[2]));
const { f64 } = m;
console.log(`molarConcentrationWaterVapour(50, 293.15, 101.325) = ${f64.molarConcentrationWaterVapour(50, 293.15, 101.325)}`);
console.log(`kurzeAndersonAttenuation(1) = ${f64.kurzeAndersonAttenuation(1)}`);
console.log(`pointSourceLevel(100, 1, 10) = ${f64.pointSourceLevel(100, 1, 10)}`);
const z = f64.delanyBazleyImpedance(1000, 20000);
console.log(`delanyBazleyImpedance(1000, 20000) = ${z.re} ${z.im}`);
try {
  f64.saturationPressureRatio(293.15);
} catch (e) {
  if (!(e instanceof OutdoorSoundError)) throw e;
  console.log(`error status=${e.status} code=${e.code} input=${e.input} reason=${e.reason}`);
}
