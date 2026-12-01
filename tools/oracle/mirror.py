"""Float mirror of the methods of ricemath-outdoor-sound, in numpy float64 and float32.

Each function repeats the method that the crate (seed functions) or the stub module doc (row
functions) states, operation by operation, in the type of the fixture file. The generator
measures the error of the mirror against the oracle and sets the tolerance factor k of each
row from it. The mirror is not code under test and no fixture value comes from it.
"""

import math
from collections.abc import Callable

import numpy as np

P_REF, T_REF, T_TRIPLE = 101325.0, 293.15, 273.16
LOG10_4 = math.log10(4.0)

Scalar = np.floating
Method = Callable[[type, str, list[Scalar]], Scalar]


# ---- absorption ------------------------------------------------------------------------------


def saturation(d: type, t: Scalar) -> Scalar:
    """Return psat / pr by the method of the crate."""
    return d(10) ** (d(4.6151) - d(6.8346) * np.power(d(T_TRIPLE) / t, d(1.261)))


def molar(d: type, rh: Scalar, t: Scalar, p: Scalar) -> Scalar:
    """Return h in percent by the method of the crate."""
    return (rh * saturation(d, t)) * (d(P_REF) / p)


def oxygen(d: type, h: Scalar, p: Scalar) -> Scalar:
    """Return frO by the method of the crate."""
    q = d(40400) * h * ((d(0.02) + h) / (d(0.391) + h))
    return (p / d(P_REF)) * (d(24) + q)


def nitrogen(d: type, h: Scalar, t: Scalar, p: Scalar) -> Scalar:
    """Return frN by the method of the crate."""
    tau = t / d(T_REF)
    e = np.exp(d(-4.17) * (np.power(tau, d(-1.0 / 3.0)) - d(1)))
    return (p / d(P_REF)) * (d(9) + d(280) * h * e) / np.sqrt(tau)


def _debye(d: type, x: Scalar, fr: Scalar, f: Scalar) -> Scalar:
    r = f / fr
    if r >= d(1):
        u = d(1) / r
        return (x * fr) / (d(1) + u * u)
    return (x * f * r) / (d(1) + r * r)


def attenuation(d: type, f: Scalar, t: Scalar, rh: Scalar, p: Scalar) -> Scalar:
    """Return alpha in dB/m by the method of the crate."""
    h = molar(d, rh, t, p)
    fro, frn = oxygen(d, h, p), nitrogen(d, h, t, p)
    tau = t / d(T_REF)
    classical = d(1.84e-11) * (d(P_REF) / p) * np.sqrt(tau)
    xo = d(0.01275) * np.exp(d(-2239.1) / t)
    xn = d(0.1068) * np.exp(d(-3352.0) / t)
    relax = np.power(tau, d(-2.5)) * (_debye(d, xo, fro, f) + _debye(d, xn, frn, f))
    return d(8.686) * (f * (f * classical) + relax)


# ---- spreading -------------------------------------------------------------------------------


def _four_pi(d: type) -> Scalar:
    return d(math.pi) * d(4)


def _point(d: type, _v: str, a: list[Scalar]) -> Scalar:
    lw, q, r = a
    return (lw + d(10) * np.log10(q / _four_pi(d))) - d(20) * np.log10(r)


def _divergence(d: type, _v: str, a: list[Scalar]) -> Scalar:
    d0, d1 = a
    ratio = d1 / d0
    if np.isfinite(ratio) and ratio >= np.finfo(d).tiny:
        return d(20) * np.log10(ratio)
    return d(20) * (np.log10(d1) - np.log10(d0))


def _line(d: type, _v: str, a: list[Scalar]) -> Scalar:
    lw, dist = a
    return lw - d(10) * (np.log10(dist) + d(LOG10_4))


def _finite_line(d: type, _v: str, a: list[Scalar]) -> Scalar:
    lw, dist, s, e = a
    dth = np.arctan2(e - s, dist + s * (e / dist))
    return (lw + d(10) * np.log10(dth / _four_pi(d))) - d(10) * np.log10(dist)


# ---- reflection ------------------------------------------------------------------------------


def _delany_bazley(d: type, v: str, a: list[Scalar]) -> Scalar:
    x = d(1000) * (a[0] / a[1])
    if v == "re":
        return d(1) + d(9.08) * np.power(x, d(-0.75))
    return -(d(11.9) * np.power(x, d(-0.73)))


def _plane(d: type, v: str, a: list[Scalar]) -> Scalar:
    zr, zi, c = a
    ra, b = zr * c, zi * c
    p, cc = ra - d(1), ra + d(1)
    if abs(cc) >= abs(b):
        r = b / cc
        t = cc + b * r
        re, im = (p + b * r) / t, (b - p * r) / t
    else:
        r = cc / b
        t = cc * r + b
        re, im = (p * r + b) / t, (b * r - p) / t
    return re if v == "re" else im


# ---- ground ----------------------------------------------------------------------------------


def _radii(hs: Scalar, hr: Scalar, dist: Scalar) -> tuple[Scalar, Scalar]:
    return np.hypot(dist, hs - hr), np.hypot(dist, hs + hr)


def _delta(d: type, hs: Scalar, hr: Scalar, dist: Scalar) -> Scalar:
    r1, r2 = _radii(hs, hr, dist)
    return d(4) * hs * (hr / (r1 + r2))


def _path_diff(d: type, _v: str, a: list[Scalar]) -> Scalar:
    return _delta(d, a[0], a[1], a[2])


def _cos(_d: type, _v: str, a: list[Scalar]) -> Scalar:
    s = a[0] + a[1]
    return s / np.hypot(a[2], s)


def _two_ray(d: type, _v: str, a: list[Scalar]) -> Scalar:
    hs, hr, dist, k, qr, qi = a
    r1, r2 = _radii(hs, hr, dist)
    delta = d(4) * hs * (hr / (r1 + r2))
    rho = r1 / r2
    phi = k * delta
    c, s = np.cos(phi), np.sin(phi)
    wr = rho * (qr * c + qi * s)
    wi = rho * (qi * c - qr * s)
    u = d(2) * wr + (wr * wr + wi * wi)
    if u > d(-0.5):
        return -(d(10) / d(math.log(10))) * np.log1p(u)
    m = (d(1) + wr) * (d(1) + wr) + wi * wi
    return -d(10) * np.log10(m)


# ---- barrier ---------------------------------------------------------------------------------


def _barrier_path(d: type, _v: str, a: list[Scalar]) -> Scalar:
    sx, sy, ex, ey, rx, ry = a
    ux, uy, vx, vy = ex - sx, ey - sy, rx - ex, ry - ey
    aa, bb, dd = np.hypot(ux, uy), np.hypot(vx, vy), np.hypot(rx - sx, ry - sy)
    cr = ux * vy - uy * vx
    dt = ux * vx + uy * vy
    if dt > d(0):
        delta = (d(2) * cr) * (cr / (aa * bb + dt)) / (aa + bb + dd)
    else:
        delta = d(2) * (aa * bb - dt) / (aa + bb + dd)
    return delta if cr < d(0) else -delta


def _fresnel(d: type, _v: str, a: list[Scalar]) -> Scalar:
    return (d(2) * a[0]) / a[1]


def _dz(d: type, _v: str, a: list[Scalar]) -> Scalar:
    z, lam, c2, c3, km = a
    g = (c2 / lam) * c3 * z * km
    return d(10) * np.log10(d(3) + g)


def _kurze(d: type, _v: str, a: list[Scalar]) -> Scalar:
    n = a[0]
    if n == d(0):
        return d(5)
    s = np.sqrt((d(2) * d(math.pi)) * n)
    return d(5) + d(20) * np.log10(s / np.tanh(s))


# ---- refraction ------------------------------------------------------------------------------


def _radius(_d: type, _v: str, a: list[Scalar]) -> Scalar:
    c0, g, th = a
    return c0 / (abs(g) * np.cos(th))


def _height(d: type, _v: str, a: list[Scalar]) -> Scalar:
    c0, g, th, x = a
    s, c = np.sin(th), np.cos(th)
    aa = (g * c) / c0
    t = aa * x - s
    q = (d(1) - t) * (d(1) + t)
    return (x * (d(2) * s - aa * x)) / (c + np.sqrt(q))


def _shadow(d: type, _v: str, a: list[Scalar]) -> Scalar:
    hs, hr, c0, g = a
    hh = c0 / -g
    return np.sqrt(hs) * np.sqrt(d(2) * hh - hs) + np.sqrt(hr) * np.sqrt(d(2) * hh - hr)


# ---- budget ----------------------------------------------------------------------------------


def _receiver(d: type, _v: str, a: list[Scalar]) -> Scalar:
    s = d(0)
    for v in a[2:]:
        s = s + v
    return (a[0] + a[1]) - s


def _cmet(d: type, _v: str, a: list[Scalar]) -> Scalar:
    c0, hs, hr, dp = a
    m = d(10) * (hs + hr)
    if dp <= m:
        return d(0)
    return c0 * (d(1) - m / dp)


def _a_weighted(d: type, _v: str, a: list[Scalar]) -> Scalar:
    n = len(a) // 2
    v = [a[i] + a[n + i] for i in range(n)]
    m = max(v)
    s = d(0)
    for x in v:
        s = s + d(10) ** ((x - m) / d(10))
    return m + d(10) * np.log10(s)


def _ground_alt(d: type, _v: str, a: list[Scalar]) -> Scalar:
    hm, dist = a
    g = d(4.8) - (d(2) * hm / dist) * (d(17) + d(300) / dist)
    return max(d(0), g)


METHODS: dict[str, Method] = {
    "saturation_pressure_ratio": lambda d, _v, a: saturation(d, a[0]),
    "molar_concentration_water_vapour": lambda d, _v, a: molar(d, a[0], a[1], a[2]),
    "relaxation_frequency_oxygen": lambda d, _v, a: oxygen(d, a[0], a[1]),
    "relaxation_frequency_nitrogen": lambda d, _v, a: nitrogen(d, a[0], a[1], a[2]),
    "attenuation_coefficient": lambda d, _v, a: attenuation(d, a[0], a[1], a[2], a[3]),
    "point_source_level": _point,
    "divergence_between": _divergence,
    "line_source_level": _line,
    "finite_line_source_level": _finite_line,
    "delany_bazley_impedance": _delany_bazley,
    "plane_wave_reflection_coefficient": _plane,
    "path_length_difference": _path_diff,
    "specular_cos_angle": _cos,
    "two_ray_excess_attenuation": _two_ray,
    "barrier_path_difference": _barrier_path,
    "fresnel_number": _fresnel,
    "barrier_attenuation": _dz,
    "kurze_anderson_attenuation": _kurze,
    "ray_radius_of_curvature": _radius,
    "ray_height": _height,
    "shadow_zone_distance": _shadow,
    "receiver_level": _receiver,
    "meteorological_correction": _cmet,
    "a_weighted_level": _a_weighted,
    "ground_attenuation_alternative": _ground_alt,
}


def mirror(fname: str, d: type, variant: str, args: list[float]) -> float:
    """Return the mirror value of one row in the type d, as a float (inf or nan allowed)."""
    with np.errstate(all="ignore"):
        return float(METHODS[fname](d, variant, [d(v) for v in args]))
