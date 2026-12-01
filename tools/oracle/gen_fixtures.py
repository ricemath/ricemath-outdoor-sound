"""Write the fixtures of ricemath-outdoor-sound and their MANIFEST.

Run from the repository root with the oracle Python (mpmath, numpy, scipy and the package
acoustics), about one minute:

    nice -n 10 <python> -I tools/oracle/gen_fixtures.py --date YYYY-MM-DD

Writes tests/fixtures/values.tsv, tests/fixtures/values_f32.tsv and tests/fixtures/MANIFEST.
Stops (exit 1) when routes O and S differ, when the float mirror of a stated method gives no
finite value where the oracle has one, or when an exact row of the mirror differs.
"""

import argparse
import hashlib
import importlib.util
import math
import pathlib
import platform
import types
from collections.abc import Callable
from dataclasses import dataclass, field

import mpmath as mp
import numpy as np
import scipy

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
FIX = ROOT / "tests" / "fixtures"
VERSION = "1.0"
DIGITS = 60
SOURCES = ["tools/oracle/formulas.py", "tools/oracle/mirror.py", "tools/oracle/gen_fixtures.py"]
COLUMNS = ["function", "variant", "args", "error", "o", "o_dec", "scale", "k", "x"]
NAN, INF = float("nan"), float("inf")
# T::PI * T::HALF of the type of the file being written (the rule of launch_angle).
TYPE_PI = {"half": math.pi / 2}


def _load(name: str) -> types.ModuleType:
    spec = importlib.util.spec_from_file_location(name, HERE / f"{name}.py")
    if spec is None or spec.loader is None:
        msg = f"cannot load {name}.py"
        raise SystemExit(msg)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


mp.mp.dps = DIGITS
F = _load("formulas")
M = _load("mirror")
S_TOL = mp.mpf(10) ** -35

Args = list[float]
Oracle = Callable[[str, list[mp.mpf]], mp.mpf]
Check = Callable[[str, Args], str | None]


# ---- input rules -----------------------------------------------------------------------------


def finite(v: float) -> bool:
    """Return True for a finite value."""
    return math.isfinite(v)


def positive(v: float) -> bool:
    """Return True for a finite value above 0."""
    return finite(v) and v > 0


def non_negative(v: float) -> bool:
    """Return True for a finite value at least 0."""
    return finite(v) and v >= 0


def percent(v: float) -> bool:
    """Return True for a finite value in [0, 100]."""
    return finite(v) and 0 <= v <= 100


def unit(v: float) -> bool:
    """Return True for a finite value in [0, 1]."""
    return finite(v) and 0 <= v <= 1


def angle(v: float) -> bool:
    """Return True for a finite angle with |v| < pi / 2 of the type."""
    return finite(v) and abs(v) < TYPE_PI["half"]


def first_bad(pairs: list[tuple[str, bool]]) -> str | None:
    """Return the name of the first argument whose rule fails."""
    return next((name for name, ok in pairs if not ok), None)


def rules(*named: tuple[str, Callable[[float], bool]]) -> Check:
    """Return the check of one argument per rule, in the order of the signature."""
    return lambda _v, a: first_bad([(n, rule(x)) for (n, rule), x in zip(named, a, strict=True)])


def _check_finite_line(_v: str, a: Args) -> str | None:
    return first_bad([("sound_power_level", finite(a[0])), ("distance", positive(a[1])),
                      ("start", finite(a[2])), ("end", finite(a[3]) and a[3] > a[2])])


def _check_plane(_v: str, a: Args) -> str | None:
    return first_bad([("impedance", non_negative(a[0]) and finite(a[1])),
                      ("cos_angle", unit(a[2]))])


def _check_two_ray(_v: str, a: Args) -> str | None:
    return first_bad([("source_height", non_negative(a[0])),
                      ("receiver_height", non_negative(a[1])), ("distance", positive(a[2])),
                      ("wavenumber", positive(a[3])),
                      ("reflection", finite(a[4]) and finite(a[5]))])


def _check_barrier_path(_v: str, a: Args) -> str | None:
    return first_bad([("source", finite(a[0]) and finite(a[1])),
                      ("edge", finite(a[2]) and finite(a[3])),
                      ("receiver", finite(a[4]) and finite(a[5]) and a[4] > a[0])])


def _check_receiver(_v: str, a: Args) -> str | None:
    return first_bad([("sound_power_level", finite(a[0])),
                      ("directivity_correction", finite(a[1])),
                      ("attenuations", all(finite(v) for v in a[2:]))])


def _check_a_weighted(_v: str, a: Args) -> str | None:
    n = len(a) // 2
    return first_bad([("band_levels", n > 0 and all(finite(v) for v in a[:n])),
                      ("a_corrections", all(finite(v) for v in a[n:]))])


# ---- the functions ---------------------------------------------------------------------------


@dataclass
class Spec:
    """One function of the plan: its oracle routes, input rule, scale kind and options."""

    o: Oracle
    s: Oracle | None
    check: Check
    scale: str = "mixed"
    xtol: float = 1e-6


def _one(fn: Callable[..., mp.mpf]) -> Oracle:
    return lambda _v, a: fn(*a)


def _cplx(fn: Callable[..., mp.mpc]) -> Oracle:
    return lambda v, a: F.part(fn(*a), v)


def _all(fn: Callable[[list[mp.mpf]], mp.mpf]) -> Oracle:
    return lambda _v, a: fn(a)


POS, NONNEG, FIN = positive, non_negative, finite


def build_specs() -> dict[str, Spec]:
    """Return the specs of every function of the plan, in the order of the modules."""
    sp: dict[str, Spec] = {
        "saturation_pressure_ratio": Spec(_one(F.saturation_o), _one(F.saturation_s),
                                          rules(("temperature", POS))),
        "molar_concentration_water_vapour": Spec(
            _one(F.molar_o), _one(F.molar_s),
            rules(("relative_humidity", percent), ("temperature", POS), ("pressure", POS))),
        "relaxation_frequency_oxygen": Spec(_one(F.oxygen_o), _one(F.oxygen_s), rules(
            ("molar_concentration", NONNEG), ("pressure", POS))),
        "relaxation_frequency_nitrogen": Spec(_one(F.nitrogen_o), _one(F.nitrogen_s), rules(
            ("molar_concentration", NONNEG), ("temperature", POS), ("pressure", POS))),
        "attenuation_coefficient": Spec(
            _one(F.attenuation_o), _one(F.attenuation_s),
            rules(("frequency", POS), ("temperature", POS), ("relative_humidity", percent),
                  ("pressure", POS))),
        "point_source_level": Spec(_one(F.point_o), _one(F.point_s), rules(
            ("sound_power_level", FIN), ("directivity_factor", POS), ("distance", POS))),
        "divergence_between": Spec(_one(F.divergence_o), _one(F.divergence_s), rules(
            ("reference_distance", POS), ("distance", POS))),
        "line_source_level": Spec(_one(F.line_o), _one(F.line_s), rules(
            ("sound_power_level", FIN), ("distance", POS))),
        "finite_line_source_level": Spec(_one(F.finite_line_o), _one(F.finite_line_s),
                                         _check_finite_line),
        "delany_bazley_impedance": Spec(_cplx(F.delany_bazley_o), _cplx(F.delany_bazley_s),
                                        rules(("frequency", POS), ("flow_resistivity", POS)),
                                        "complex"),
        "plane_wave_reflection_coefficient": Spec(_cplx(F.plane_o), _cplx(F.plane_s),
                                                  _check_plane, "complex"),
    }
    heights = rules(("source_height", NONNEG), ("receiver_height", NONNEG), ("distance", POS))
    sp["path_length_difference"] = Spec(_one(F.path_diff_o), _one(F.path_diff_s), heights)
    sp["specular_cos_angle"] = Spec(_one(F.cos_o), _one(F.cos_s), heights)
    sp["two_ray_excess_attenuation"] = Spec(_all(F.two_ray_o), _all(F.two_ray_s),
                                            _check_two_ray)
    sp["barrier_path_difference"] = Spec(_all(F.barrier_path_o), _all(F.barrier_path_s),
                                         _check_barrier_path)
    sp["fresnel_number"] = Spec(lambda _v, a: 2 * a[0] / a[1], lambda _v, a: a[0] / (a[1] / 2),
                                rules(("path_difference", FIN), ("wavelength", POS)))
    sp["barrier_attenuation"] = Spec(_one(F.barrier_dz_o), _one(F.barrier_dz_s), rules(
        ("path_difference", FIN), ("wavelength", POS), ("c2", POS), ("c3", POS),
        ("meteorological_factor", lambda v: finite(v) and 0 < v <= 1)))
    sp["kurze_anderson_attenuation"] = Spec(_one(F.kurze_o), _one(F.kurze_s),
                                            rules(("fresnel_number", NONNEG)))
    sp["ray_radius_of_curvature"] = Spec(_one(F.radius_o), _one(F.radius_s), rules(
        ("sound_speed", POS), ("gradient", FIN), ("launch_angle", angle)))
    sp["ray_height"] = Spec(_one(F.height_o), _one(F.height_s), rules(
        ("sound_speed", POS), ("gradient", FIN), ("launch_angle", angle), ("distance", NONNEG)))
    sp["shadow_zone_distance"] = Spec(_one(F.shadow_o), _one(F.shadow_s), rules(
        ("source_height", NONNEG), ("receiver_height", NONNEG), ("sound_speed", POS),
        ("gradient", FIN)))
    sp["receiver_level"] = Spec(_all(F.receiver_o), _all(F.receiver_s), _check_receiver)
    sp["meteorological_correction"] = Spec(_one(F.cmet_o), _one(F.cmet_s), rules(
        ("c0", NONNEG), ("source_height", NONNEG), ("receiver_height", NONNEG),
        ("distance", POS)))
    sp["a_weighted_level"] = Spec(_all(F.a_weighted_o), _all(F.a_weighted_s), _check_a_weighted)
    sp["ground_attenuation_alternative"] = Spec(_one(F.ground_alt_o), _one(F.ground_alt_s),
                                                rules(("mean_height", NONNEG), ("distance", POS)))
    return sp


# ---- the grids -------------------------------------------------------------------------------

BAD_POS = [0.0, -1.0, NAN, INF]
BAD_NONNEG = [-1.0, NAN, INF]
BAD_FIN = [NAN, INF]
BAD_PERCENT = [-1.0, 101.0, NAN]
TEMPS = [1.0, 100.0, 200.0, 233.15, 253.15, 273.15, 273.16, 293.15, 313.15, 323.15, 373.15,
         500.0, 1000.0]
AIR = [(293.15, 50.0, 101325.0), (283.15, 80.0, 101325.0), (253.15, 20.0, 101325.0),
       (313.15, 10.0, 101325.0), (293.15, 0.0, 101325.0), (293.15, 100.0, 50000.0),
       (323.15, 100.0, 200000.0)]
FREQS = [1e-3, 10.0, 50.0, 63.0, 125.0, 250.0, 500.0, 1000.0, 2000.0, 4000.0, 8000.0, 12500.0,
         1e5, 1e7]
GEOM = [(1.5, 1.5, 10.0), (1.5, 1.5, 1e4), (1e-3, 2.0, 1e8), (5.0, 1.2, 50.0), (0.0, 4.0, 100.0),
        (10.0, 10.0, 1e-3), (2.0, 0.5, 0.5)]
RAY_GEOM = [(1.5, 1.5, 10.0), (1.5, 1.5, 1e4), (5.0, 1.2, 50.0), (0.5, 2.0, 200.0),
            (1e-3, 2.0, 1e6)]
QS = [(-1.0, 0.0), (0.65, 0.34), (1.0, 0.0), (0.9, -0.3)]
BARRIER = [[0.0, 0.0, 5.0, 1.0, 10.0, 0.0], [0.0, 1.0, 10.0, 3.0, 30.0, 1.5],
           [0.0, 0.0, 5.0, -1.0, 10.0, 0.0], [0.0, 0.0, 5.0, 1e-6, 10.0, 0.0],
           [0.0, 0.0, 1e4, 1e-3, 2e4, 0.0], [-3.0, 0.5, 0.0, 2.0, 50.0, 1.5],
           [0.0, 0.0, 20.0, 0.0, 10.0, 0.0], [0.0, 0.0, 5.0, 0.0, 10.0, 0.0],
           [0.0, 2.0, 40.0, 4.5, 41.0, 1.5]]


def _bad(base: Args, values: dict[int, list[float]]) -> list[Args]:
    out = []
    for i, vals in values.items():
        for v in vals:
            a = list(base)
            a[i] = v
            out.append(a)
    return out


def _plain(rows: list[Args]) -> list[tuple[str, Args]]:
    return [("-", a) for a in rows]


def absorption_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the absorption module."""
    r = {"saturation_pressure_ratio": _plain([[t] for t in [*TEMPS, *BAD_POS]])}
    mol = [[rh, t, p] for rh in [0.0, 10.0, 50.0, 100.0] for t in [253.15, 293.15, 323.15]
           for p in [5e4, 101325.0, 2e5]]
    mol += _bad([50.0, 293.15, 101325.0], {0: BAD_PERCENT, 1: BAD_POS, 2: BAD_POS})
    r["molar_concentration_water_vapour"] = _plain(mol)
    ox = [[h, p] for h in [0.0, 1e-6, 0.01, 0.391, 1.0, 2.3, 5.0, 100.0]
          for p in [5e4, 101325.0, 2e5]]
    r["relaxation_frequency_oxygen"] = _plain(ox + _bad([1.0, 101325.0],
                                                        {0: BAD_NONNEG, 1: BAD_POS}))
    ni = [[h, t, p] for h in [0.0, 0.01, 1.0, 2.3, 5.0] for t in [233.15, 293.15, 323.15]
          for p in [101325.0, 5e4]]
    ni += _bad([1.0, 293.15, 101325.0], {0: BAD_NONNEG, 1: BAD_POS, 2: BAD_POS})
    r["relaxation_frequency_nitrogen"] = _plain(ni)
    at = [[f, *air] for air in AIR for f in FREQS]
    at += [[1e20, 293.15, 50.0, 101325.0], [1e15, 293.15, 50.0, 101325.0],
           [1e-20, 293.15, 50.0, 101325.0]]
    at += _bad([1000.0, 293.15, 50.0, 101325.0],
               {0: BAD_POS, 1: BAD_POS, 2: BAD_PERCENT, 3: BAD_POS})
    r["attenuation_coefficient"] = _plain(at)
    return r


def spreading_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the spreading module."""
    pt = [[lw, q, d] for lw in [0.0, 94.0, 120.5] for q in [1.0, 2.0, 8.0]
          for d in [1e-3, 1.0, 7.5, 100.0, 1e4, 1e20, 1e30]]
    pt += _bad([94.0, 1.0, 10.0], {0: BAD_FIN, 1: BAD_POS, 2: BAD_POS})
    dv = [[1.0, 2.0], [1.0, 10.0], [10.0, 1.0], [1.0, 1.0], [1.0, 1.0 + 2.0**-20],
          [1e-30, 1e30], [1e30, 1e-30], [3.0, 300.0], [7.5, 7.5 * (1 + 2.0**-18)]]
    dv += _bad([1.0, 10.0], {0: BAD_POS, 1: BAD_POS})
    ln = [[lw, d] for lw in [0.0, 80.0, 100.5] for d in [1e-3, 1.0, 25.0, 1e4, 1e30]]
    ln += _bad([80.0, 10.0], {0: BAD_FIN, 1: BAD_POS})
    fl = [[lw, *g] for lw in [0.0, 80.0] for g in [
        (10.0, -100.0, 100.0), (10.0, 0.0, 50.0), (1.0, 1e6, 1e6 + 10.0), (100.0, -1.0, 1.0),
        (1.0, -1e20, 1e20), (5.0, 3.0, 4.0), (1e-3, -1.0, 1.0), (1e3, 2e3, 5e3),
        (1.0, -10.0, -5.0)]]
    fl += _bad([80.0, 10.0, -5.0, 5.0], {0: BAD_FIN, 1: BAD_POS, 2: BAD_FIN})
    fl += [[80.0, 10.0, -5.0, e] for e in [-5.0, -6.0, NAN, INF]]
    return {"point_source_level": _plain(pt), "divergence_between": _plain(dv),
            "line_source_level": _plain(ln), "finite_line_source_level": _plain(fl)}


def _parts(rows: list[Args]) -> list[tuple[str, Args]]:
    return [(v, a) for a in rows for v in ["re", "im"]]


def reflection_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the reflection module (both parts of each complex result)."""
    db = [[f, s] for f in [10.0, 100.0, 1000.0, 1e4] for s in [1e4, 2e5, 2e6, 2e7]]
    db += [[1e6, 1e3], [1.0, 1e8]]
    db_bad = _bad([1000.0, 2e5], {0: BAD_POS, 1: BAD_POS})
    zs = [(1.0, 0.0), (2.0, 3.0), (16.27, -19.74), (3.7, -3.7), (1e6, -1e6), (0.0, 1.0),
          (0.5, 0.0), (1e-3, -2.0)]
    pl = [[zr, zi, c] for zr, zi in zs for c in [0.0, 0.01, 0.5, 0.95533, 1.0]]
    pl_bad = _bad([2.0, 3.0, 0.5], {0: [-1.0, NAN, INF], 1: BAD_FIN, 2: [-0.1, 1.1, NAN]})
    return {"delany_bazley_impedance": _parts(db) + _plain(db_bad),
            "plane_wave_reflection_coefficient": _parts(pl) + _plain(pl_bad)}


def ground_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the ground module."""
    geo = [list(g) for g in [*GEOM, (0.0, 0.0, 10.0)]]
    bad = _bad([1.5, 1.5, 10.0], {0: BAD_NONNEG, 1: BAD_NONNEG, 2: BAD_POS})
    tr = [[*g, k, *q] for g in RAY_GEOM for k in [0.18, 18.3, 183.0] for q in QS]
    tr += _bad([1.5, 1.5, 10.0, 18.3, 0.65, 0.34],
               {0: [-1.0, NAN], 1: [-1.0, INF], 2: [0.0, NAN], 3: [0.0, -1.0, NAN],
                4: [NAN], 5: [INF]})
    return {"path_length_difference": _plain(geo + bad), "specular_cos_angle": _plain(geo + bad),
            "two_ray_excess_attenuation": _plain(tr)}


def barrier_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the barrier module."""
    bp = BARRIER + _bad(BARRIER[0], {0: [NAN], 3: [INF], 5: [NAN], 4: [0.0, -1.0]})
    fr = [[0.5, 0.343], [-0.01, 0.343], [0.0, 1.0], [1e-6, 3.43], [100.0, 1e-3],
          [1e30, 1e-30]]
    fr += _bad([0.5, 0.343], {0: BAD_FIN, 1: BAD_POS})
    dz = [[z, lam, *c] for z in [0.01, 0.5, 2.0, 10.0] for lam in [0.343, 0.0343, 3.43]
          for c in [(20.0, 1.0, 1.0), (40.0, 1.0, 1.0), (20.0, 3.0, 0.8)]]
    dz += [[z, 0.343, 20.0, 1.0, 1.0] for z in [-0.01, -0.05, -0.06, 0.0]]
    dz += _bad([0.5, 0.343, 20.0, 1.0, 1.0],
               {0: BAD_FIN, 1: BAD_POS, 2: BAD_POS, 3: BAD_POS, 4: [0.0, 1.5, NAN]})
    ka = [[n] for n in [0.0, 1e-12, 1e-6, 0.01, 0.1, 1.0, 3.0, 10.0, 100.0, 1e4, 1e10]]
    ka += [[-0.1], [NAN], [INF]]
    return {"barrier_path_difference": _plain(bp), "fresnel_number": _plain(fr),
            "barrier_attenuation": _plain(dz), "kurze_anderson_attenuation": _plain(ka)}


def refraction_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the refraction module."""
    rad = [[343.0, g, th] for g in [-0.1, -0.01, 0.05, 1e-6, -2.0]
           for th in [0.0, 0.1, -0.2, 1.2, 1.5]]
    rad += [[343.0, 0.0, 0.1]]
    rad += _bad([343.0, -0.1, 0.1], {0: BAD_POS, 1: BAD_FIN, 2: [NAN, 1.6, -1.6, INF]})
    hg = [[343.0, g, th, x] for g in [0.1, -0.1, 0.01, 0.0, 1e-9, -1e-9]
          for th in [0.0, 0.05, -0.05, 0.5] for x in [10.0, 1000.0, 1e4]]
    hg += [[343.0, 0.1, 0.05, 0.0], [343.0, -0.1, 0.0, 3430.0], [343.0, 2.0, 1.0, 50.0]]
    hg += _bad([343.0, 0.1, 0.05, 10.0],
               {0: BAD_POS, 1: BAD_FIN, 2: [NAN, 2.0], 3: BAD_NONNEG})
    sh = [[hs, hr, 343.0, g] for hs, hr in [(1.5, 1.5), (10.0, 2.0), (0.0, 5.0), (100.0, 1.2)]
          for g in [-0.1, -0.01, -1e-6, -50.0, 0.0, 0.1]]
    sh += _bad([1.5, 1.5, 343.0, -0.1],
               {0: [-1.0, NAN], 1: [-1.0, INF], 2: BAD_POS, 3: BAD_FIN})
    return {"ray_radius_of_curvature": _plain(rad), "ray_height": _plain(hg),
            "shadow_zone_distance": _plain(sh)}


def budget_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of the budget module."""
    rl = [[100.0, 0.0, 51.0, 2.1, 4.8, 0.0], [94.5, 3.0, 40.0], [120.0, -2.0],
          [80.0, 0.0, 1e-9, -1e-9], [3000.0, 0.5, 2999.0, 0.25]]
    rl += [[NAN, 0.0, 1.0], [1.0, INF, 1.0], [1.0, 0.0, NAN]]
    cm = [[c0, *g] for c0 in [0.0, 1.0, 2.5] for g in [
        (1.0, 4.0, 10.0), (1.0, 4.0, 50.0), (1.0, 4.0, 51.0), (1.0, 4.0, 500.0),
        (5.0, 1.5, 1e4), (0.0, 0.0, 1.0)]]
    cm += _bad([2.0, 1.0, 4.0, 500.0], {0: [-1.0, NAN], 1: [-1.0], 2: [NAN], 3: BAD_POS})
    sets = [([63.0, 70.0, 75.0, 80.0, 78.0, 72.0, 65.0, 55.0],
             [-25.0, -15.0, -8.0, -3.0, 0.0, 1.0, 1.0, -1.0]),
            ([80.0], [0.0]), ([3500.0, 3490.0], [0.0, 0.0]), ([380.0, 380.0], [0.0, 0.0]),
            ([1e-9], [-1e-9]), ([40.0, 40.0, 40.0], [0.5, -0.5, 0.0])]
    aw = [s + a for s, a in sets] + [[], [NAN, 0.0], [1.0, INF]]
    ga = [[hm, d] for hm in [0.0, 1.0, 1.5, 5.0, 30.0] for d in [10.0, 50.0, 200.0, 1e3, 1e5]]
    ga += _bad([1.5, 200.0], {0: [-1.0, NAN], 1: BAD_POS})
    return {"receiver_level": _plain(rl), "meteorological_correction": _plain(cm),
            "a_weighted_level": _plain(aw), "ground_attenuation_alternative": _plain(ga)}


def value_rows() -> dict[str, list[tuple[str, Args]]]:
    """Return the rows of every function: (variant, args) in the order of the signature."""
    r: dict[str, list[tuple[str, Args]]] = {}
    for part in [absorption_rows, spreading_rows, reflection_rows, ground_rows, barrier_rows,
                 refraction_rows, budget_rows]:
        r.update(part())
    return r


# ---- the generator ---------------------------------------------------------------------------


@dataclass
class Typ:
    """A fixture type: numpy float64 or float32."""

    d: type
    eps: float = field(init=False)
    max: float = field(init=False)
    tiny: float = field(init=False)

    def __post_init__(self) -> None:
        """Set the constants of the type."""
        info = np.finfo(self.d)
        self.eps, self.max, self.tiny = float(info.eps), float(info.max), float(info.tiny)

    def r(self, v: float) -> float:
        """Return v rounded to the type, as an exact float64."""
        with np.errstate(over="ignore"):
            return float(self.d(v))

    @property
    def is_f32(self) -> bool:
        """Return True for float32."""
        return self.d is np.float32


@dataclass
class Row:
    """One fixture row."""

    function: str
    variant: str
    args: Args
    error: str = "-"
    o: mp.mpf | None = None
    scale: mp.mpf | None = None
    k: int | None = None
    x: float | None = None


def _derivative(fn: Callable[[mp.mpf], mp.mpf], at: mp.mpf) -> mp.mpf:
    try:
        return mp.diff(fn, at)
    except F.NoValueError:
        return mp.mpf(0)


@dataclass
class Gen:
    """The rows of one fixture file and the counts of its header."""

    typ: Typ
    rows: list[Row] = field(default_factory=list)
    s_diff: mp.mpf = field(default_factory=lambda: mp.mpf(0))
    s_rows: int = 0
    mirror_err: dict[str, float] = field(default_factory=dict)
    dropped: int = 0
    x_dropped: int = 0

    def scale(self, spec: Spec, o: mp.mpf, variant: str, am: list[mp.mpf]) -> mp.mpf:
        """Return the scale of a value row (the kinds of the file header)."""
        variants = ["re", "im"] if spec.scale == "complex" else [variant]
        values = [spec.o(v, am) for v in variants]
        sc = mp.sqrt(mp.fsum(v * v for v in values)) if spec.scale == "complex" else abs(o)
        for i, ai in enumerate(am):
            if ai == 0:
                continue
            ds = []
            for v in variants:

                def fi(t: mp.mpf, i: int = i, v: str = v) -> mp.mpf:
                    aa = list(am)
                    aa[i] = t
                    return spec.o(v, aa)

                ds.append(_derivative(fi, ai))
            sc += abs(ai) * mp.sqrt(mp.fsum(dv * dv for dv in ds))
        return sc

    def add_value(self, fname: str, spec: Spec, variant: str, ar: Args) -> None:
        """Compute and add one row at the rounded inputs ar (a value or an error)."""
        bad = spec.check(variant, ar)
        if bad is not None:
            self.rows.append(Row(fname, variant, ar, f"InvalidInput:{bad}"))
            return
        am = [mp.mpf(v) for v in ar]
        try:
            o = spec.o(variant, am)
        except F.NoValueError:
            self.rows.append(Row(fname, variant, ar, "NoValue"))
            return
        if not mp.isfinite(o) or abs(o) > self.typ.max:
            self.rows.append(Row(fname, variant, ar, "NoValue"))
            return
        if 0 < abs(o) < self.typ.tiny:
            self.dropped += 1
            return
        sc = self.scale(spec, o, variant, am)
        self.route_s(fname, spec, variant, am, (o, sc))
        self.measure_mirror(fname, variant, ar, o, sc)
        self.rows.append(Row(fname, variant, ar, o=o, scale=sc,
                             x=self.route_x(fname, spec, variant, ar, (o, sc))))

    def route_s(self, fname: str, spec: Spec, variant: str, am: list[mp.mpf],
                oracle: tuple[mp.mpf, mp.mpf]) -> None:
        """Stop when route S differs from route O."""
        if spec.s is None:
            return
        o, sc = oracle
        s = spec.s(variant, am)
        d = abs(o - s) / max(abs(o), abs(sc), mp.mpf(10) ** -300)
        if d > S_TOL:
            msg = f"{fname} {variant} {am}: routes O and S differ: {o} {s}"
            raise SystemExit(msg)
        self.s_diff = max(self.s_diff, d)
        self.s_rows += 1

    def measure_mirror(self, fname: str, variant: str, ar: Args, o: mp.mpf, sc: mp.mpf) -> None:
        """Record the error of the float mirror in units of eps * scale."""
        mv = M.mirror(fname, self.typ.d, variant, ar)
        if not math.isfinite(mv):
            msg = f"{fname} {variant} {ar}: the mirror gives {mv}, the oracle {o}"
            raise SystemExit(msg)
        unit_err = self.typ.eps * float(sc)
        diff = abs(float(mp.mpf(mv) - o))
        if unit_err > 0:
            e = diff / unit_err
        elif diff == 0:
            e = 0.0
        else:
            msg = f"{fname} {variant} {ar}: exact row, the mirror gives {mv}, the oracle {o}"
            raise SystemExit(msg)
        self.mirror_err[fname] = max(self.mirror_err.get(fname, 0.0), e)

    def route_x(self, fname: str, spec: Spec, variant: str, ar: Args,
                oracle: tuple[mp.mpf, mp.mpf]) -> float | None:
        """Return the route X value, or None (no route X, or dropped)."""
        if fname not in F.ROUTE_X:
            return None
        o, sc = oracle
        try:
            xv = F.x_value(fname, variant, ar)
        except (ValueError, ZeroDivisionError, OverflowError):
            xv = None
        if xv is not None and math.isfinite(xv) and abs(xv - float(o)) <= spec.xtol * max(
                float(sc), 1.0):
            return xv
        self.x_dropped += 1
        return None

    def run(self, specs: dict[str, Spec], rows: dict[str, list[tuple[str, Args]]]) -> None:
        """Compute every row, then set the tolerance factors."""
        TYPE_PI["half"] = self.typ.r(math.pi) / 2
        for fname, spec in specs.items():
            for variant, args in rows[fname]:
                self.add_value(fname, spec, variant, [self.typ.r(v) for v in args])
        for row in self.rows:
            if row.o is None:
                continue
            k = 16
            while k < 4 * self.mirror_err[row.function]:
                k *= 2
            row.k = k


def text(v: float | None) -> str:
    """Return the shortest round-trip text of a float, or '-' for None."""
    return "-" if v is None else repr(float(v))


def header(gen: Gen, n_rows: int, date: str) -> list[str]:
    """Return the header lines of a fixture file."""
    kind = "f32" if gen.typ.is_f32 else "f64"
    return [
        (f"# generator: tools/oracle/gen_fixtures.py {VERSION}; python {platform.python_version()};"
         f" mpmath {mp.__version__}; numpy {np.__version__}; scipy {scipy.__version__};"
         f" acoustics 0.2.6; date {date}"),
        f"# file: {kind} values of every function of the plan; {n_rows} rows",
        ("# eps = 2^-52 (f64 file) or 2^-23 (f32 file); every argument of the f32 file is an f32"
         " value and the oracle is computed at these values; an oracle value is the nearest"
         f" binary64 value; route O: mpmath {mp.__version__} at {DIGITS} digits (150 digits"
         " where a difference cancels)"),
        ("# columns: args are the numeric arguments in the order of the signature, ';' between"
         " them; a complex argument is re;im, a point is x;y, a slice is spread out"
         " (a_weighted_level: the band levels, then the corrections); variant: '-', or the part"
         " 're' or 'im' of a complex result"),
        ("# error: '-' (a value), NoValue (Error::NoValue) or InvalidInput:<name>; o: the oracle"
         " value ('-' for an error row); o_dec: 30 digits"),
        ("# route O check: |y - o| <= k * eps * scale. scale: |o| + sum of |a * do/da| over the"
         " numeric arguments a (the rounding of an input); for a complex result |z| + sum of"
         " |a| |dz/da|, the same for both parts"),
        ("# k: the smallest power of two >= 4 * (largest error of the float mirror of the stated"
         " method in this type, tools/oracle/mirror.py, in units of eps * scale) per function,"
         " at least 16"),
        ("# x (route X): the package acoustics 0.2.6 (standards.iso_9613_1_1993 with the pressure"
         " in kPa; reflection.impedance_delany_and_bazley; reflection.reflection_factor_plane_wave"
         " with the angle acos(cos_angle)) or numpy float64 of the textbook form; '-': none, or"
         " dropped (farther than 1e-6 * max(scale, 1) from o); check |y - x| <= k * eps * scale"
         " + |x - o|"),
        (f"# largest relative difference of routes O and S: {mp.nstr(gen.s_diff, 3)} over"
         f" {gen.s_rows} rows"),
        "# largest error of the float mirror per function (units of eps * scale): "
        + ", ".join(f"{n} {e:.1f}" for n, e in sorted(gen.mirror_err.items())),
        (f"# rows not written: value below the smallest normal value of the type: {gen.dropped};"
         f" x values dropped: {gen.x_dropped}"),
    ]


def write(typ: Typ, date: str) -> tuple[str, int]:
    """Write one fixture file and return its name and row count."""
    gen = Gen(typ)
    gen.run(build_specs(), value_rows())
    out = []
    for row in gen.rows:
        o = row.o
        args = ";".join(text(a) for a in row.args) if row.args else "-"
        out.append("\t".join([
            row.function, row.variant, args, row.error,
            "-" if o is None else repr(float(o)), "-" if o is None else mp.nstr(o, 30),
            "-" if o is None else repr(float(row.scale)), "-" if o is None else str(row.k),
            text(row.x)]))
    name = "values_f32.tsv" if typ.is_f32 else "values.tsv"
    lines = [*header(gen, len(out), date), "\t".join(COLUMNS), *out]
    (FIX / name).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{name}: {len(out)} rows; O-S {mp.nstr(gen.s_diff, 3)}; dropped {gen.dropped};"
          f" x dropped {gen.x_dropped}")
    return name, len(out)


def main() -> None:
    """Write both fixture files and the MANIFEST."""
    p = argparse.ArgumentParser()
    p.add_argument("--date", required=True)
    date = p.parse_args().date
    FIX.mkdir(parents=True, exist_ok=True)
    files = [write(Typ(np.float64), date), write(Typ(np.float32), date)]
    m = [("# sha256 of each fixture file and of the generator sources; rows = data rows (0 for a"
          " source file). Written by tools/oracle/gen_fixtures.py; checked by"
          " tools/check_fixtures.py.")]
    m += [f"{hashlib.sha256((FIX / n).read_bytes()).hexdigest()}  {c}  tests/fixtures/{n}"
          for n, c in files]
    m += [f"{hashlib.sha256((ROOT / s).read_bytes()).hexdigest()}  0  {s}" for s in SOURCES]
    (FIX / "MANIFEST").write_text("\n".join(m) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
