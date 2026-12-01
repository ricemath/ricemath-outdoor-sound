"""Oracle of ricemath-outdoor-sound: route O, route S and route X of every function.

Route O and route S are mpmath at the precision that gen_fixtures.py sets (60 digits) before it
loads this module; a calculation with a cancellation raises the precision locally
(mp.workdps). Route O is the closed form of each relation; route S is a second, independent
mpmath calculation (another algebraic route, a quadrature, the superposition of two complex
waves, a circle construction). Route X calls the Python package acoustics (BSD-3-Clause) where
it has the function (ISO 9613-1 absorption, Delany-Bazley impedance, plane-wave reflection),
and numpy float64 of the textbook form elsewhere. No route calls the code under test.

Each function takes the arguments of one fixture row as a list in the order of the Rust
signature (a complex argument is spread as re;im, a point as x;y, a slice is spread out) and
the variant text ('re' or 'im' for a complex result).
"""

import importlib
import math
import types
from collections.abc import Callable

import mpmath as mp
import numpy as np


class NoValueError(Exception):
    """The inputs are valid, but the function has no finite value (Error::NoValue)."""


def no_value(reason: str) -> NoValueError:
    """Return the NoValueError with this reason."""
    return NoValueError(reason)


# ---- constants of ISO 9613-1 (the equations; mpmath values) ----------------------------------

P_REF = mp.mpf(101325)
T_REF = mp.mpf("293.15")
T_TRIPLE = mp.mpf("273.16")
HIGH = 150


def part(z: mp.mpc, variant: str) -> mp.mpf:
    """Return the real or the imaginary part of z as the variant names it."""
    return z.real if variant == "re" else z.imag


def _db(power_ratio: mp.mpf) -> mp.mpf:
    if power_ratio <= 0:
        msg = "logarithm of a value that is not positive"
        raise no_value(msg)
    return 10 * mp.log10(power_ratio)


def _db_ln(power_ratio: mp.mpf) -> mp.mpf:
    if power_ratio <= 0:
        msg = "logarithm of a value that is not positive"
        raise no_value(msg)
    return 10 * mp.ln(power_ratio) / mp.ln(10)


# ---- absorption (ISO 9613-1) -----------------------------------------------------------------


def saturation_o(t: mp.mpf) -> mp.mpf:
    """Return psat / pr = 10^C, C = -6.8346 (T01 / T)^1.261 + 4.6151 (route O)."""
    c = mp.mpf("-6.8346") * mp.power(T_TRIPLE / t, mp.mpf("1.261")) + mp.mpf("4.6151")
    return mp.power(10, c)


def saturation_s(t: mp.mpf) -> mp.mpf:
    """Return exp(ln 10 C) with the power as exp(1.261 ln(T01 / T)) (route S)."""
    c = mp.mpf("4.6151") - mp.mpf("6.8346") * mp.exp(mp.mpf("1.261") * mp.ln(T_TRIPLE / t))
    return mp.exp(c * mp.ln(10))


def molar_o(rh: mp.mpf, t: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return h = hr (psat / pr) / (pa / pr) in percent (route O)."""
    return rh * saturation_o(t) / (pa / P_REF)


def molar_s(rh: mp.mpf, t: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return h = (hr / 100) psat / pa times 100 (route S)."""
    return 100 * ((rh / 100) * (saturation_s(t) * P_REF)) / pa


def oxygen_o(h: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return frO = (pa / pr) (24 + 4.04e4 h (0.02 + h) / (0.391 + h)) (route O)."""
    return (pa / P_REF) * (24 + mp.mpf("4.04e4") * h * (mp.mpf("0.02") + h)
                           / (mp.mpf("0.391") + h))


def oxygen_s(h: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return frO with the quotient written as h (1 - 0.371 / (0.391 + h)) (route S)."""
    q = h * (1 - mp.mpf("0.371") / (mp.mpf("0.391") + h))
    return pa * (24 + mp.mpf(40400) * q) / P_REF


def nitrogen_o(h: mp.mpf, t: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return frN = (pa/pr) tau^(-1/2) (9 + 280 h exp(-4.170 (tau^(-1/3) - 1))) (route O)."""
    tau = t / T_REF
    inner = 9 + 280 * h * mp.exp(mp.mpf("-4.170") * (mp.power(tau, -mp.mpf(1) / 3) - 1))
    return (pa / P_REF) * mp.power(tau, -mp.mpf(1) / 2) * inner


def nitrogen_s(h: mp.mpf, t: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return frN with the powers as exponentials of logarithms (route S)."""
    lt = mp.ln(t) - mp.ln(T_REF)
    inner = 9 + 280 * h * mp.exp(mp.mpf("4.17") - mp.mpf("4.17") * mp.exp(-lt / 3))
    return pa * inner * mp.exp(-lt / 2) / P_REF


def attenuation_o(f: mp.mpf, t: mp.mpf, rh: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return alpha in dB/m by the textbook form of ISO 9613-1 (route O)."""
    h = molar_o(rh, t, pa)
    fro, frn = oxygen_o(h, pa), nitrogen_o(h, t, pa)
    tau = t / T_REF
    xo = mp.mpf("0.01275") * mp.exp(mp.mpf("-2239.1") / t)
    xn = mp.mpf("0.1068") * mp.exp(mp.mpf("-3352.0") / t)
    classical = mp.mpf("1.84e-11") * (P_REF / pa) * mp.sqrt(tau)
    relax = mp.power(tau, -mp.mpf(5) / 2) * (xo / (fro + f * f / fro) + xn / (frn + f * f / frn))
    return mp.mpf("8.686") * f * f * (classical + relax)


def attenuation_s(f: mp.mpf, t: mp.mpf, rh: mp.mpf, pa: mp.mpf) -> mp.mpf:
    """Return alpha as the sum of three terms, each a product of f^2 and a Debye form (route S)."""
    h = molar_s(rh, t, pa)
    fro, frn = oxygen_s(h, pa), nitrogen_s(h, t, pa)
    tau5 = mp.exp(-mp.mpf(5) / 2 * (mp.ln(t) - mp.ln(T_REF)))
    terms = [mp.mpf("1.84e-11") * P_REF * mp.sqrt(t / T_REF) / pa * f**2]
    for x, fr in [(mp.mpf("0.01275") * mp.exp(-mp.mpf("2239.1") / t), fro),
                  (mp.mpf("0.1068") * mp.exp(-mp.mpf(3352) / t), frn)]:
        terms.append(tau5 * x * fr * f**2 / (fr**2 + f**2))
    return mp.mpf("8.686") * mp.fsum(terms)


# ---- spreading -------------------------------------------------------------------------------


def point_o(lw: mp.mpf, q: mp.mpf, r: mp.mpf) -> mp.mpf:
    """Return Lw + 10 log10(Q / (4 pi r^2)) (route O)."""
    return lw + _db(q / (4 * mp.pi * r * r))


def point_s(lw: mp.mpf, q: mp.mpf, r: mp.mpf) -> mp.mpf:
    """Return Lw + 10 (ln Q - ln 4 pi - 2 ln r) / ln 10 (route S)."""
    return lw + 10 * (mp.ln(q) - mp.ln(4 * mp.pi) - 2 * mp.ln(r)) / mp.ln(10)


def divergence_o(d0: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return 20 log10(d / d0) (route O)."""
    return 20 * mp.log10(d / d0)


def divergence_s(d0: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return 20 (ln d - ln d0) / ln 10 (route S)."""
    return 20 * (mp.ln(d) - mp.ln(d0)) / mp.ln(10)


def line_o(lw: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return Lw' - 10 log10(4 d) (route O; incoherent infinite line)."""
    return lw - 10 * mp.log10(4 * d)


def line_s(lw: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return Lw' + 10 log10(I / (4 pi d)), I = quad of 1 / (1 + t^2) over the line (route S)."""
    integral = mp.quad(lambda t: 1 / (1 + t * t), [-mp.inf, 0, mp.inf])
    return lw + _db(integral / (4 * mp.pi * d))


def finite_line_o(lw: mp.mpf, d: mp.mpf, s: mp.mpf, e: mp.mpf) -> mp.mpf:
    """Return Lw' + 10 log10((atan(e/d) - atan(s/d)) / (4 pi d)) (route O)."""
    with mp.workdps(HIGH):
        dth = mp.atan(e / d) - mp.atan(s / d)
        return +(lw + _db(dth / (4 * mp.pi * d)))


def finite_line_s(lw: mp.mpf, d: mp.mpf, s: mp.mpf, e: mp.mpf) -> mp.mpf:
    """Return Lw' + 10 log10(quad of d / (d^2 + x^2) from s to e / (4 pi d)) (route S)."""
    with mp.workdps(HIGH):
        pts = [s, *([0] if s < 0 < e else []), e]
        pts = [mp.mpf(p) / d for p in pts]
        dth = mp.quad(lambda t: 1 / (1 + t * t), pts)
        return +(lw + _db_ln(dth / (4 * mp.pi * d)))


# ---- reflection ------------------------------------------------------------------------------


def delany_bazley_o(f: mp.mpf, sigma: mp.mpf) -> mp.mpc:
    """Return Z = 1 + 9.08 X^-0.75 - i 11.9 X^-0.73, X = 1000 f / sigma (route O)."""
    x = 1000 * f / sigma
    return mp.mpc(1 + mp.mpf("9.08") * mp.power(x, mp.mpf("-0.75")),
                  -mp.mpf("11.9") * mp.power(x, mp.mpf("-0.73")))


def delany_bazley_s(f: mp.mpf, sigma: mp.mpf) -> mp.mpc:
    """Return Z with the powers as exp(-p ln X) (route S)."""
    lx = mp.ln(f) + 3 * mp.ln(10) - mp.ln(sigma)
    return 1 + mp.mpf("9.08") * mp.exp(-mp.mpf("0.75") * lx) - mp.mpc(0, mp.mpf("11.9")) * mp.exp(
        -mp.mpf("0.73") * lx)


def plane_o(zr: mp.mpf, zi: mp.mpf, c: mp.mpf) -> mp.mpc:
    """Return R = (Z c - 1) / (Z c + 1) (route O)."""
    z = mp.mpc(zr, zi) * c
    return (z - 1) / (z + 1)


def plane_s(zr: mp.mpf, zi: mp.mpf, c: mp.mpf) -> mp.mpc:
    """Return R = 1 - 2 / (Z c + 1) (route S)."""
    with mp.workdps(HIGH):
        return +(1 - 2 / (mp.mpc(zr * c, zi * c) + 1))


# ---- ground (two rays) -----------------------------------------------------------------------


def _radii(hs: mp.mpf, hr: mp.mpf, d: mp.mpf) -> tuple[mp.mpf, mp.mpf]:
    return mp.sqrt(d * d + (hs - hr) ** 2), mp.sqrt(d * d + (hs + hr) ** 2)


def path_diff_o(hs: mp.mpf, hr: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return r2 - r1 (route O, at a raised precision)."""
    with mp.workdps(HIGH):
        r1, r2 = _radii(hs, hr, d)
        return +(r2 - r1)


def path_diff_s(hs: mp.mpf, hr: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return 4 hs hr / (r1 + r2) (route S)."""
    r1, r2 = _radii(hs, hr, d)
    return 4 * hs * hr / (r1 + r2)


def cos_o(hs: mp.mpf, hr: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return (hs + hr) / r2 (route O)."""
    return (hs + hr) / _radii(hs, hr, d)[1]


def cos_s(hs: mp.mpf, hr: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return 1 / sqrt(1 + (d / (hs + hr))^2), 0 for hs + hr = 0 (route S)."""
    if hs + hr == 0:
        return mp.mpf(0)
    return 1 / mp.sqrt(1 + (d / (hs + hr)) ** 2)


def two_ray_o(a: list[mp.mpf]) -> mp.mpf:
    """Return -10 log10 |1 + Q (r1 / r2) exp(-i k (r2 - r1))|^2 (route O); a = hs, hr, d, k, Q."""
    hs, hr, d, k, qr, qi = a
    with mp.workdps(HIGH):
        r1, r2 = _radii(hs, hr, d)
        w = mp.mpc(qr, qi) * (r1 / r2) * mp.expj(-k * (r2 - r1))
        return +(-_db(abs(1 + w) ** 2))


def two_ray_s(a: list[mp.mpf]) -> mp.mpf:
    """Return the level of the sum of two spherical waves over the direct wave (route S)."""
    hs, hr, d, k, qr, qi = a
    with mp.workdps(HIGH):
        r1, r2 = _radii(hs, hr, d)
        p = mp.expj(-k * r1) / r1 + mp.mpc(qr, qi) * mp.expj(-k * r2) / r2
        return +(-_db_ln((abs(p) * r1) ** 2))


# ---- barrier ---------------------------------------------------------------------------------


def _cross(s: list[mp.mpf], e: list[mp.mpf], r: list[mp.mpf]) -> mp.mpf:
    return (e[0] - s[0]) * (r[1] - e[1]) - (e[1] - s[1]) * (r[0] - e[0])


def barrier_path_o(p: list[mp.mpf]) -> mp.mpf:
    """Return +-(|SE| + |ER| - |SR|), + when the edge is above the line SR (route O)."""
    sx, sy, ex, ey, rx, ry = p
    with mp.workdps(HIGH):
        a = mp.hypot(ex - sx, ey - sy)
        b = mp.hypot(rx - ex, ry - ey)
        d = mp.hypot(rx - sx, ry - sy)
        delta = a + b - d
        sign = 1 if _cross([sx, sy], [ex, ey], [rx, ry]) < 0 else -1
        return +(sign * delta)


def barrier_path_s(p: list[mp.mpf]) -> mp.mpf:
    """Return the path difference by the form 2 (u x v)^2 / ((ab + u.v)(a + b + d)) (route S)."""
    sx, sy, ex, ey, rx, ry = p
    ux, uy, vx, vy = ex - sx, ey - sy, rx - ex, ry - ey
    a, b, d = mp.hypot(ux, uy), mp.hypot(vx, vy), mp.hypot(rx - sx, ry - sy)
    cr, dt = ux * vy - uy * vx, ux * vx + uy * vy
    delta = 2 * cr * cr / ((a * b + dt) * (a + b + d)) if dt > 0 else 2 * (a * b - dt) / (a + b + d)
    return delta if cr < 0 else -delta


def barrier_dz_o(z: mp.mpf, lam: mp.mpf, c2: mp.mpf, c3: mp.mpf, km: mp.mpf) -> mp.mpf:
    """Return 10 log10(3 + (C2 / lambda) C3 z Kmet) (route O)."""
    return _db(3 + (c2 / lam) * c3 * z * km)


def barrier_dz_s(z: mp.mpf, lam: mp.mpf, c2: mp.mpf, c3: mp.mpf, km: mp.mpf) -> mp.mpf:
    """Return 10 ln(3 + C2 C3 z Kmet / lambda) / ln 10 (route S)."""
    return _db_ln(3 + c2 * c3 * z * km / lam)


def kurze_o(n: mp.mpf) -> mp.mpf:
    """Return 5 + 20 log10(s / tanh s), s = sqrt(2 pi N); 5 at N = 0 (route O)."""
    if n == 0:
        return mp.mpf(5)
    s = mp.sqrt(2 * mp.pi * n)
    return 5 + 20 * mp.log10(s / mp.tanh(s))


def kurze_s(n: mp.mpf) -> mp.mpf:
    """Return 5 + 10 log10(2 pi N) - 20 log10((1 - e^-2s) / (1 + e^-2s)) (route S)."""
    if n == 0:
        return mp.mpf(5)
    s = mp.sqrt(2 * mp.pi * n)
    th = -mp.expm1(-2 * s) / (1 + mp.exp(-2 * s))
    return 5 + 10 * mp.ln(2 * mp.pi * n) / mp.ln(10) - 20 * mp.ln(th) / mp.ln(10)


# ---- refraction (linear sound speed profile c(z) = c0 + g z) --------------------------------


def radius_o(c0: mp.mpf, g: mp.mpf, th: mp.mpf) -> mp.mpf:
    """Return c0 / (|g| cos theta) (route O)."""
    if g == 0:
        msg = "straight ray"
        raise no_value(msg)
    return c0 / (abs(g) * mp.cos(th))


def radius_s(c0: mp.mpf, g: mp.mpf, th: mp.mpf) -> mp.mpf:
    """Return (c0 / |g|) sqrt(1 + tan^2 theta) (route S)."""
    if g == 0:
        msg = "straight ray"
        raise no_value(msg)
    return c0 / abs(g) * mp.sqrt(1 + mp.tan(th) ** 2)


def height_o(c0: mp.mpf, g: mp.mpf, th: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return the height of the circular ray by its centre and radius (route O)."""
    if g == 0:
        return x * mp.tan(th)
    with mp.workdps(HIGH):
        r = c0 / (abs(g) * mp.cos(th))
        s = 1 if g > 0 else -1
        xc, zc = s * r * mp.sin(th), -c0 / g
        q = r * r - (x - xc) ** 2
        if q < 0:
            msg = "the ray does not reach this distance"
            raise no_value(msg)
        return +(zc + s * mp.sqrt(q))


def height_s(c0: mp.mpf, g: mp.mpf, th: mp.mpf, x: mp.mpf) -> mp.mpf:
    """Return x (2 sin - a x) / (cos + sqrt(1 - (a x - sin)^2)), a = g cos / c0 (route S)."""
    a = g * mp.cos(th) / c0
    t = a * x - mp.sin(th)
    if abs(t) > 1:
        msg = "the ray does not reach this distance"
        raise no_value(msg)
    return x * (2 * mp.sin(th) - a * x) / (mp.cos(th) + mp.sqrt(1 - t * t))


def _shadow_check(hs: mp.mpf, hr: mp.mpf, c0: mp.mpf, g: mp.mpf) -> mp.mpf:
    if g >= 0:
        msg = "no shadow zone: the sound speed does not decrease with height"
        raise no_value(msg)
    hh = c0 / (-g)
    if hs >= hh or hr >= hh:
        msg = "a height is at or above the height where the sound speed is 0"
        raise no_value(msg)
    return hh


def shadow_o(hs: mp.mpf, hr: mp.mpf, c0: mp.mpf, g: mp.mpf) -> mp.mpf:
    """Return sqrt(hs (2H - hs)) + sqrt(hr (2H - hr)), H = c0 / |g| (route O)."""
    hh = _shadow_check(hs, hr, c0, g)
    return mp.sqrt(hs * (2 * hh - hs)) + mp.sqrt(hr * (2 * hh - hr))


def shadow_s(hs: mp.mpf, hr: mp.mpf, c0: mp.mpf, g: mp.mpf) -> mp.mpf:
    """Return the chord distances on the circle of radius H that touches the ground (route S)."""
    hh = _shadow_check(hs, hr, c0, g)
    with mp.workdps(HIGH):
        return +(mp.sqrt(hh**2 - (hh - hs) ** 2) + mp.sqrt(hh**2 - (hh - hr) ** 2))


# ---- budget (ISO 9613-2 combination equations) ----------------------------------------------


def receiver_o(a: list[mp.mpf]) -> mp.mpf:
    """Return Lw + Dc - sum of the attenuations (route O)."""
    return a[0] + a[1] - mp.fsum(a[2:])


def receiver_s(a: list[mp.mpf]) -> mp.mpf:
    """Return the sum of Lw, Dc and the negated attenuations in reverse order (route S)."""
    acc = mp.mpf(0)
    for v in reversed(a[2:]):
        acc -= v
    return acc + a[1] + a[0]


def cmet_o(c0: mp.mpf, hs: mp.mpf, hr: mp.mpf, dp: mp.mpf) -> mp.mpf:
    """Return 0 for dp <= 10 (hs + hr), else C0 (1 - 10 (hs + hr) / dp) (route O)."""
    if dp <= 10 * (hs + hr):
        return mp.mpf(0)
    return c0 * (1 - 10 * (hs + hr) / dp)


def cmet_s(c0: mp.mpf, hs: mp.mpf, hr: mp.mpf, dp: mp.mpf) -> mp.mpf:
    """Return max(0, C0 (dp - 10 (hs + hr)) / dp) (route S)."""
    return max(mp.mpf(0), c0 * (dp - 10 * hs - 10 * hr) / dp)


def a_weighted_o(a: list[mp.mpf]) -> mp.mpf:
    """Return 10 log10(sum of 10^((L + A) / 10)) (route O)."""
    n = len(a) // 2
    return _db(mp.fsum(mp.power(10, (x + y) / 10) for x, y in zip(a[:n], a[n:], strict=True)))


def a_weighted_s(a: list[mp.mpf]) -> mp.mpf:
    """Return 10 ln(sum of exp((L + A) ln 10 / 10)) / ln 10 (route S)."""
    n = len(a) // 2
    k = mp.ln(10) / 10
    return _db_ln(mp.fsum(mp.exp(k * a[i]) * mp.exp(k * a[n + i]) for i in range(n)))


def ground_alt_o(hm: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return max(0, 4.8 - (2 hm / d) (17 + 300 / d)) (route O)."""
    return max(mp.mpf(0), mp.mpf("4.8") - (2 * hm / d) * (17 + 300 / d))


def ground_alt_s(hm: mp.mpf, d: mp.mpf) -> mp.mpf:
    """Return max(0, (4.8 d^2 - 34 hm d - 600 hm) / d^2) (route S)."""
    return max(mp.mpf(0), (mp.mpf("4.8") * d * d - 34 * hm * d - 600 * hm) / (d * d))


# ---- route X ---------------------------------------------------------------------------------


def package(name: str) -> types.ModuleType:
    """Import a module of the package acoustics 0.2.6.

    The package imports the name sph_harm from scipy.special, which scipy 1.18 no longer
    has; the shim below sets that name (to sph_harm_y) before the import. No function of
    acoustics that this oracle calls uses it.
    """
    special = importlib.import_module("scipy.special")
    if not hasattr(special, "sph_harm"):
        special.sph_harm = special.sph_harm_y
    return importlib.import_module(name)


def x_value(fname: str, variant: str, args: list[float]) -> float | None:
    """Return the route X value of one row, or None where route X has no value."""
    fn = ROUTE_X.get(fname)
    if fn is None:
        return None
    with np.errstate(all="ignore"):
        return fn(variant, args)


def _iso(fname: str) -> Callable[[str, list[float]], float | None]:
    def run(_variant: str, a: list[float]) -> float | None:
        iso = package("acoustics.standards.iso_9613_1_1993")
        if fname == "saturation_pressure_ratio":
            return float(iso.saturation_pressure(a[0])) / 101.325
        if fname == "molar_concentration_water_vapour":
            ps = iso.saturation_pressure(a[1])
            return float(iso.molar_concentration_water_vapour(a[0], ps, a[2] / 1000))
        if fname == "relaxation_frequency_oxygen":
            return float(iso.relaxation_frequency_oxygen(a[1] / 1000, a[0]))
        if fname == "relaxation_frequency_nitrogen":
            return float(iso.relaxation_frequency_nitrogen(a[2] / 1000, a[1], a[0]))
        f, t, rh, pk = a[0], a[1], a[2], a[3] / 1000
        h = iso.molar_concentration_water_vapour(rh, iso.saturation_pressure(t), pk)
        fo = iso.relaxation_frequency_oxygen(pk, h)
        fn = iso.relaxation_frequency_nitrogen(pk, t, h)
        return float(iso.attenuation_coefficient(pk, t, 101.325, 293.15, fn, fo, f))

    return run


def _x_reflection(fname: str) -> Callable[[str, list[float]], float | None]:
    def run(variant: str, a: list[float]) -> float | None:
        rf = package("acoustics.reflection")
        if fname == "delany_bazley_impedance":
            z = complex(np.asarray(rf.impedance_delany_and_bazley(np.array([a[0]]), a[1]))[0])
        else:
            angle = math.acos(min(1.0, a[2]))
            z = complex(np.asarray(rf.reflection_factor_plane_wave(
                np.array([complex(a[0], a[1])]), angle)).ravel()[0])
        return z.real if variant == "re" else z.imag

    return run


def _np_two_ray(_v: str, v: np.ndarray) -> np.floating:
    hs, hr, d, k, qr, qi = v
    r1 = np.sqrt(d * d + (hs - hr) ** 2)
    r2 = np.sqrt(d * d + (hs + hr) ** 2)
    w = complex(qr, qi) * r1 / r2 * np.exp(-1j * k * (r2 - r1))
    return -10 * np.log10(abs(1 + w) ** 2)


def _np_barrier(_v: str, v: np.ndarray) -> np.floating:
    sx, sy, ex, ey, rx, ry = v
    delta = np.hypot(ex - sx, ey - sy) + np.hypot(rx - ex, ry - ey) - np.hypot(rx - sx, ry - sy)
    cr = (ex - sx) * (ry - ey) - (ey - sy) * (rx - ex)
    return delta if cr < 0 else -delta


def _np_height(_v: str, v: np.ndarray) -> np.floating:
    c0, g, th, x = v
    if g == 0:
        return x * np.tan(th)
    r = c0 / (abs(g) * np.cos(th))
    s = 1.0 if g > 0 else -1.0
    return -c0 / g + s * np.sqrt(r * r - (x - s * r * np.sin(th)) ** 2)


def _np_a_weighted(_v: str, v: np.ndarray) -> np.floating:
    n = len(v) // 2
    return 10 * np.log10(np.sum(10 ** ((v[:n] + v[n:]) / 10)))


def _np_kurze(_v: str, v: np.ndarray) -> np.floating:
    if v[0] == 0:
        return np.float64(5)
    s = np.sqrt(2 * np.pi * v[0])
    return 5 + 20 * np.log10(s / np.tanh(s))


def _np_shadow(_v: str, v: np.ndarray) -> np.floating:
    hs, hr, c0, g = v
    hh = c0 / -g
    return np.sqrt(hs * (2 * hh - hs)) + np.sqrt(hr * (2 * hh - hr))


def _np_cmet(_v: str, v: np.ndarray) -> np.floating:
    c0, hs, hr, dp = v
    return np.float64(0) if dp <= 10 * (hs + hr) else c0 * (1 - 10 * (hs + hr) / dp)


NUMPY_FORMS: dict[str, Callable[[str, np.ndarray], np.floating]] = {
    "point_source_level": lambda _w, v: v[0] + 10 * np.log10(v[1] / (4 * np.pi * v[2] ** 2)),
    "divergence_between": lambda _w, v: 20 * np.log10(v[1] / v[0]),
    "line_source_level": lambda _w, v: v[0] - 10 * np.log10(4 * v[1]),
    "finite_line_source_level": lambda _w, v: v[0] + 10 * np.log10(
        (np.arctan(v[3] / v[1]) - np.arctan(v[2] / v[1])) / (4 * np.pi * v[1])),
    "path_length_difference": lambda _w, v: np.sqrt(v[2] ** 2 + (v[0] + v[1]) ** 2)
    - np.sqrt(v[2] ** 2 + (v[0] - v[1]) ** 2),
    "specular_cos_angle": lambda _w, v: (v[0] + v[1]) / np.sqrt(v[2] ** 2 + (v[0] + v[1]) ** 2),
    "two_ray_excess_attenuation": _np_two_ray,
    "barrier_path_difference": _np_barrier,
    "fresnel_number": lambda _w, v: 2 * v[0] / v[1],
    "barrier_attenuation": lambda _w, v: 10 * np.log10(3 + v[2] / v[1] * v[3] * v[0] * v[4]),
    "kurze_anderson_attenuation": _np_kurze,
    "ray_radius_of_curvature": lambda _w, v: v[0] / (abs(v[1]) * np.cos(v[2])),
    "ray_height": _np_height,
    "shadow_zone_distance": _np_shadow,
    "receiver_level": lambda _w, v: v[0] + v[1] - np.sum(v[2:]),
    "meteorological_correction": _np_cmet,
    "a_weighted_level": _np_a_weighted,
    "ground_attenuation_alternative": lambda _w, v: max(
        0.0, 4.8 - (2 * v[0] / v[1]) * (17 + 300 / v[1])),
}


def _x_numpy(fname: str) -> Callable[[str, list[float]], float | None]:
    def run(variant: str, a: list[float]) -> float | None:
        v = np.array(a, dtype=np.float64)
        with np.errstate(all="ignore"):
            result = NUMPY_FORMS[fname](variant, v)
        return float(result)

    return run


ISO_FUNCTIONS = ["saturation_pressure_ratio", "molar_concentration_water_vapour",
                 "relaxation_frequency_oxygen", "relaxation_frequency_nitrogen",
                 "attenuation_coefficient"]

ROUTE_X: dict[str, Callable[[str, list[float]], float | None]] = {
    **{name: _x_numpy(name) for name in NUMPY_FORMS},
    **{name: _iso(name) for name in ISO_FUNCTIONS},
    "delany_bazley_impedance": _x_reflection("delany_bazley_impedance"),
    "plane_wave_reflection_coefficient": _x_reflection("plane_wave_reflection_coefficient"),
}
