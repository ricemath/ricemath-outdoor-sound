# Changelog

## Unreleased

- Repository seeded (gate, rules, licences, lint standard v1 from the first commit).
- Shared API: the sealed `Float` trait (f32, f64, libm), `Error` with the input checks, and the type
  `Complex`.
- `absorption`: the saturation vapour pressure ratio, the molar concentration of water vapour, the
  relaxation frequencies of oxygen and nitrogen and the attenuation coefficient of ISO 9613-1. Unit
  tests and the replay of every fixture row (f64 and f32).
- Stub modules and specs for the other 20 functions; fixtures for all 25 functions with an mpmath oracle,
  an independent mpmath route and values of the Python package acoustics or numpy; fixture, spec and
  lint checks in the gate.
