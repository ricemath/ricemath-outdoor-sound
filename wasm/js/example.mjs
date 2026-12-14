// Run from the repository root with the built .wasm path as the first argument.
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './outdoor-sound.js';

const sound = await load(readFileSync(process.argv[2]));
console.log(`air: ${sound.f64.attenuationCoefficient(1000, 293.15, 50, 101325)} dB/m`);
console.log(`point source: ${sound.f64.pointSourceLevel(100, 2, 50)} dB`);
console.log(`ground path: ${sound.f64.pathLengthDifference(2, 1.5, 100)} m`);
console.log(`barrier: ${sound.f64.barrierAttenuation(0.5, 0.34, 20, 1, 1)} dB`);
console.log(`ray radius f32: ${sound.f32.rayRadiusOfCurvature(340, 0.1, 0)} m`);
try {
  sound.f64.attenuationCoefficient(1000, 293.15, 150, 101325);
  throw new Error('expected invalid humidity to fail');
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(`error: status=${error.status} code=${error.code} input=${error.input} reason=${error.reason}`);
}
