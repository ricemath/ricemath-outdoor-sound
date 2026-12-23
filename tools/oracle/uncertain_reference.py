#!/usr/bin/env python3
"""Reference partial derivatives and standard deviations for the `_u` functions (part 1).

mpmath at 50 digits. The formulas are written from the equations in spec/ and the module
documents, not from the Rust derivatives. Output: tests/data/uncertain_reference.tsv, one row per
test point: function, values, standard deviations, gradient, std_dev (independent inputs).
Run: python3 -I tools/oracle/uncertain_reference.py
"""
import os
from mpmath import mp, mpf, diff, sqrt, exp, log, tanh, hypot

mp.dps = 50
PR, T0, T01 = mpf(101325), mpf("293.15"), mpf("273.16")


def psat(t):
    return 10 ** (mpf("4.6151") - mpf("6.8346") * (T01 / t) ** mpf("1.261"))


def molar(rh, t, p):
    return rh * psat(t) / (p / PR)


def fro(h, p):
    return (p / PR) * (24 + mpf("4.04e4") * h * (mpf("0.02") + h) / (mpf("0.391") + h))


def frn(h, t, p):
    tau = t / T0
    return (p / PR) / sqrt(tau) * (9 + 280 * h * exp(-mpf("4.17") * (tau ** (-mpf(1) / 3) - 1)))


def alpha(f, t, rh, p):
    h = molar(rh, t, p)
    a, b = fro(h, p), frn(h, t, p)
    tau = t / T0
    return mpf("8.686") * f ** 2 * (
        mpf("1.84e-11") * (PR / p) * sqrt(tau)
        + tau ** mpf("-2.5") * (
            mpf("0.01275") * exp(mpf("-2239.1") / t) / (a + f ** 2 / a)
            + mpf("0.1068") * exp(mpf("-3352.0") / t) / (b + f ** 2 / b)
        )
    )


def kurze(n):
    s = sqrt(2 * mp.pi * n)
    return 5 + 20 * log(s / tanh(s), 10)


def pld(hs, hr, d):
    return hypot(d, hs + hr) - hypot(d, hs - hr)


FUNCS = {
    "saturation_pressure_ratio": (psat, [[293.15], [263.15], [313.15]], [[0.5], [1.0], [2.0]]),
    "molar_concentration_water_vapour": (molar, [[50, 293.15, 101325], [10, 270, 90000], [95, 305, 105000]], [[2, 0.5, 300]] * 3),
    "relaxation_frequency_oxygen": (fro, [[1, 101325], [0.2, 95000], [3, 105000]], [[0.1, 200]] * 3),
    "relaxation_frequency_nitrogen": (frn, [[1, 293.15, 101325], [0.2, 270, 95000], [3, 310, 105000]], [[0.1, 0.5, 200]] * 3),
    "attenuation_coefficient": (alpha, [[4000, 283.15, 70, 101325], [125, 293.15, 20, 101325], [16000, 263.15, 90, 95000]], [[20, 0.5, 2, 200]] * 3),
    "fresnel_number": (lambda pd, wl: 2 * pd / wl, [[1, 0.5], [-0.3, 0.1], [5, 2]], [[0.05, 0.01]] * 3),
    "barrier_attenuation": (lambda pd, wl, c2, c3, mf: 10 * log(3 + (c2 / wl) * c3 * pd * mf, 10),
                            [[1, 0.5, 20, 1, 0.9], [0.2, 0.1, 40, 0.8, 0.5], [3, 1, 20, 1, 1]], [[0.05, 0.01, 1, 0.1, 0.02]] * 3),
    "kurze_anderson_attenuation": (kurze, [[1e-4], [0.3], [2.0], [30.0]], [[1e-5], [0.05], [0.1], [1.0]]),
    "meteorological_correction": (lambda c0, hs, hr, d: c0 * (1 - 10 * (hs + hr) / d),
                                  [[2, 2, 1.5, 100], [3, 1, 1, 500]], [[0.2, 0.1, 0.1, 1]] * 2),
    "ground_attenuation_alternative": (lambda h, d: 4.8 - (2 * h / d) * (17 + 300 / d), [[1.5, 100], [0.5, 200]], [[0.1, 1]] * 2),
    "path_length_difference": (pld, [[2, 2, 50], [0.5, 1.5, 10], [10, 4, 200]], [[0.1, 0.1, 0.5]] * 3),
}


def main():
    rows = []
    for name, (f, pts, sds) in FUNCS.items():
        n = len(pts[0])
        for p, s in zip(pts, sds):
            pm = tuple(mpf(str(x)) for x in p)
            g = [diff(f, pm, tuple(1 if j == i else 0 for j in range(n))) for i in range(n)]
            sd = sqrt(sum((gi * mpf(str(si))) ** 2 for gi, si in zip(g, s)))
            rows.append("\t".join([name, ",".join(str(x) for x in p), ",".join(str(x) for x in s),
                                   ",".join(mp.nstr(x, 30) for x in g), mp.nstr(sd, 30)]))
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "tests", "data", "uncertain_reference.tsv")
    with open(out, "w") as fh:
        fh.write("# generator: tools/oracle/uncertain_reference.py; mpmath %s at 50 digits\n" % __import__("mpmath").__version__)
        fh.write("# function\tvalues\tstd_devs\tgradient\tstd_dev\n")
        fh.write("\n".join(rows) + "\n")


main()
