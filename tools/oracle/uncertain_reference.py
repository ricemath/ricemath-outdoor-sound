"""Reference partial derivatives and standard deviations for the `_u` functions (parts 1 and 2).

mpmath at 50 digits. The formulas are written from the equations in spec/ and the module
documents, not from the Rust derivatives. Output: tests/data/uncertain_reference.tsv, one row per
test point: function, values, standard deviations, gradient, std_dev (independent inputs).
Run: python3 -I tools/oracle/uncertain_reference.py
"""

from pathlib import Path
from typing import Any

import mpmath
from mpmath import atan2, cos, diff, exp, hypot, log, mp, mpc, mpf, sin, sqrt, tanh

Num = Any

mp.dps = 50
PR, T0, T01 = mpf(101325), mpf("293.15"), mpf("273.16")


def psat(t: Num) -> Num:
    """Return the saturation pressure ratio."""
    return 10 ** (mpf("4.6151") - mpf("6.8346") * (T01 / t) ** mpf("1.261"))


def molar(rh: Num, t: Num, p: Num) -> Num:
    """Return the water vapour molar concentration."""
    return rh * psat(t) / (p / PR)


def fro(h: Num, p: Num) -> Num:
    """Return the oxygen relaxation frequency."""
    return (p / PR) * (24 + mpf("4.04e4") * h * (mpf("0.02") + h) / (mpf("0.391") + h))


def frn(h: Num, t: Num, p: Num) -> Num:
    """Return the nitrogen relaxation frequency."""
    tau = t / T0
    return (p / PR) / sqrt(tau) * (9 + 280 * h * exp(-mpf("4.17") * (tau ** (-mpf(1) / 3) - 1)))


def alpha(f: Num, t: Num, rh: Num, p: Num) -> Num:
    """Return the atmospheric attenuation coefficient."""
    h = molar(rh, t, p)
    a, b = fro(h, p), frn(h, t, p)
    tau = t / T0
    return (
        mpf("8.686")
        * f**2
        * (
            mpf("1.84e-11") * (PR / p) * sqrt(tau)
            + tau ** mpf("-2.5")
            * (
                mpf("0.01275") * exp(mpf("-2239.1") / t) / (a + f**2 / a)
                + mpf("0.1068") * exp(mpf("-3352.0") / t) / (b + f**2 / b)
            )
        )
    )


def kurze(n: Num) -> Num:
    """Return the Kurze-Anderson attenuation."""
    s = sqrt(2 * mp.pi * n)
    return 5 + 20 * log(s / tanh(s), 10)


def pld(hs: Num, hr: Num, d: Num) -> Num:
    """Return the reflected path length difference."""
    return hypot(d, hs + hr) - hypot(d, hs - hr)


def two_ray(*args: Num) -> Num:
    """Return the two-ray excess attenuation in decibels."""
    hs, hr, d, k, qr, qi = args
    r1, r2 = hypot(d, hs - hr), hypot(d, hs + hr)
    w = (r1 / r2) * mpc(qr, qi) * exp(-1j * k * (r2 - r1))
    return -10 * log(abs(1 + w) ** 2, 10)


def delany_re(f: Num, sigma: Num) -> Num:
    """Return the real part of the Delany-Bazley impedance."""
    return 1 + mpf("9.08") * (1000 * f / sigma) ** mpf("-0.75")


def delany_im(f: Num, sigma: Num) -> Num:
    """Return the imaginary part of the Delany-Bazley impedance."""
    return -mpf("11.9") * (1000 * f / sigma) ** mpf("-0.73")


def plane(zr: Num, zi: Num, a: Num) -> Num:
    """Return the plane wave reflection coefficient."""
    z = mpc(zr, zi) * a
    return (z - 1) / (z + 1)


def ray_h(c0: Num, g: Num, th: Num, x: Num) -> Num:
    """Return the height of a circular ray."""
    s, c = sin(th), cos(th)
    a = g * c / c0
    t = a * x - s
    return x * (2 * s - a * x) / (c + sqrt((1 - t) * (1 + t)))


def shadow(hs: Num, hr: Num, c0: Num, g: Num) -> Num:
    """Return the shadow zone distance."""
    hh = c0 / -g
    return sqrt(hs) * sqrt(2 * hh - hs) + sqrt(hr) * sqrt(2 * hh - hr)


FOUR_PI = 4 * mp.pi


def finite_line(lw: Num, d: Num, a: Num, b: Num) -> Num:
    """Return the level of a finite line source."""
    angle = atan2(b - a, d + a * b / d)
    return lw + 10 * log(angle / FOUR_PI, 10) - 10 * log(d, 10)


def path_diff(sx: Num, sy: Num, ex: Num, ey: Num, rx: Num, ry: Num) -> Num:
    """Return the signed excess path over the edge; the sign is + when cr < 0."""
    ux, uy, vx, vy = ex - sx, ey - sy, rx - ex, ry - ey
    cr = ux * vy - uy * vx
    z = hypot(ux, uy) + hypot(vx, vy) - hypot(rx - sx, ry - sy)
    return z if cr < 0 else -z


FUNCS = {
    "barrier_path_difference": (
        path_diff,
        [[0, 0, 10, 0.45, 30, 1.5], [0, 0, 10, 0.55, 30, 1.5], [0.2, 0.1, 12, 0.9, 31, 1.2]],
        [[0.001] * 6] * 3,
    ),
    "saturation_pressure_ratio": (psat, [[293.15], [263.15], [313.15]], [[0.5], [1.0], [2.0]]),
    "molar_concentration_water_vapour": (
        molar,
        [[50, 293.15, 101325], [10, 270, 90000], [95, 305, 105000]],
        [[2, 0.5, 300]] * 3,
    ),
    "relaxation_frequency_oxygen": (
        fro,
        [[1, 101325], [0.2, 95000], [3, 105000]],
        [[0.1, 200]] * 3,
    ),
    "relaxation_frequency_nitrogen": (
        frn,
        [[1, 293.15, 101325], [0.2, 270, 95000], [3, 310, 105000]],
        [[0.1, 0.5, 200]] * 3,
    ),
    "attenuation_coefficient": (
        alpha,
        [[4000, 283.15, 70, 101325], [125, 293.15, 20, 101325], [16000, 263.15, 90, 95000]],
        [[20, 0.5, 2, 200]] * 3,
    ),
    "fresnel_number": (
        lambda pd, wl: 2 * pd / wl,
        [[1, 0.5], [-0.3, 0.1], [5, 2]],
        [[0.05, 0.01]] * 3,
    ),
    "barrier_attenuation": (
        lambda pd, wl, c2, c3, mf: 10 * log(3 + (c2 / wl) * c3 * pd * mf, 10),
        [[1, 0.5, 20, 1, 0.9], [0.2, 0.1, 40, 0.8, 0.5], [3, 1, 20, 1, 1]],
        [[0.05, 0.01, 1, 0.1, 0.02]] * 3,
    ),
    "kurze_anderson_attenuation": (
        kurze,
        [[1e-4], [0.3], [2.0], [30.0]],
        [[1e-5], [0.05], [0.1], [1.0]],
    ),
    "meteorological_correction": (
        lambda c0, hs, hr, d: c0 * (1 - 10 * (hs + hr) / d),
        [[2, 2, 1.5, 100], [3, 1, 1, 500]],
        [[0.2, 0.1, 0.1, 1]] * 2,
    ),
    "ground_attenuation_alternative": (
        lambda h, d: 4.8 - (2 * h / d) * (17 + 300 / d),
        [[1.5, 100], [0.5, 200]],
        [[0.1, 1]] * 2,
    ),
    "path_length_difference": (
        pld,
        [[2, 2, 50], [0.5, 1.5, 10], [10, 4, 200]],
        [[0.1, 0.1, 0.5]] * 3,
    ),
    "specular_cos_angle": (
        lambda hs, hr, d: (hs + hr) / hypot(d, hs + hr),
        [[2, 1, 50], [0.5, 1.5, 10], [0, 4, 200]],
        [[0.1, 0.1, 0.5]] * 3,
    ),
    "two_ray_excess_attenuation": (
        two_ray,
        [[2, 1, 50, 3, 0.5, -0.2], [0.5, 1.5, 10, 8, -0.3, 0.4], [0, 4, 200, 1, 0.9, 0.0]],
        [[0.1, 0.1, 0.5, 0.0, 0.05, 0.05]] * 3,
    ),
    "delany_bazley_impedance.re": (
        delany_re,
        [[1000, 1e6], [250, 3e4], [4000, 2e5]],
        [[10, 1e4]] * 3,
    ),
    "delany_bazley_impedance.im": (
        delany_im,
        [[1000, 1e6], [250, 3e4], [4000, 2e5]],
        [[10, 1e4]] * 3,
    ),
    "plane_wave_reflection_coefficient.re": (
        lambda zr, zi, a: plane(zr, zi, a).real,
        [[10, -12, 0.6], [2, -1, 0.9], [0.5, 3, 0.2]],
        [[0.5, 0.5, 0.01]] * 3,
    ),
    "plane_wave_reflection_coefficient.im": (
        lambda zr, zi, a: plane(zr, zi, a).imag,
        [[10, -12, 0.6], [2, -1, 0.9], [0.5, 3, 0.2]],
        [[0.5, 0.5, 0.01]] * 3,
    ),
    "ray_radius_of_curvature": (
        lambda c0, g, th: c0 / (abs(g) * cos(th)),
        [[340, 0.1, 0.2], [343, -0.05, -0.5], [331, 0.3, 1.2]],
        [[2, 0.01, 0.01]] * 3,
    ),
    "ray_height": (
        ray_h,
        [[340, -0.05, 0.1, 500], [343, 0.02, -0.2, 200], [340, 0.0, 0.3, 100]],
        [[2, 0.005, 0.01, 1]] * 3,
    ),
    "shadow_zone_distance": (
        shadow,
        [[2, 1.5, 340, -0.1], [0.5, 4, 343, -0.05], [10, 3, 340, -0.2]],
        [[0.1, 0.1, 2, 0.01]] * 3,
    ),
    "point_source_level": (
        lambda lw, q, d: lw + 10 * log(q / FOUR_PI, 10) - 20 * log(d, 10),
        [[100, 2, 50], [90, 1, 10], [110, 4, 200]],
        [[1, 0.1, 0.5]] * 3,
    ),
    "divergence_between": (
        lambda r, d: 20 * log(d / r, 10),
        [[10, 100], [1, 7], [50, 20]],
        [[0.1, 1]] * 3,
    ),
    "line_source_level": (
        lambda lw, d: lw - 10 * log(4 * d, 10),
        [[100, 50], [90, 10], [110, 200]],
        [[1, 0.5]] * 3,
    ),
    "finite_line_source_level": (
        finite_line,
        [[100, 50, -20, 30], [90, 10, 1, 5], [110, 200, -100, -40]],
        [[1, 0.5, 0.1, 0.1]] * 3,
    ),
}


def main() -> None:
    """Generate the reference rows from independent high precision derivatives."""
    rows = []
    for name, (f, pts, sds) in FUNCS.items():
        n = len(pts[0])
        for p, s in zip(pts, sds, strict=True):
            pm = tuple(mpf(str(x)) for x in p)
            g = [diff(f, pm, tuple(1 if j == i else 0 for j in range(n))) for i in range(n)]
            sd = sqrt(sum((gi * mpf(str(si))) ** 2 for gi, si in zip(g, s, strict=True)))
            rows.append(
                "\t".join(
                    [
                        name,
                        ",".join(str(x) for x in p),
                        ",".join(str(x) for x in s),
                        ",".join(mp.nstr(x, 30) for x in g),
                        mp.nstr(sd, 30),
                    ]
                )
            )
    out = Path(__file__).resolve().parents[2] / "tests/data/uncertain_reference.tsv"
    with out.open("w", encoding="utf-8") as fh:
        fh.write(
            "# generator: tools/oracle/uncertain_reference.py; "
            f"mpmath {mpmath.__version__} at 50 digits\n"
        )
        fh.write("# function\tvalues\tstd_devs\tgradient\tstd_dev\n")
        fh.write("\n".join(rows) + "\n")


main()
