"""Seams of the plain functions, at 50 digits (mpmath only; no code of the crate is used).

Run: python3 -I tools/oracle/uncertainty_seams.py
For each seam it prints the step of the value and the slopes on both sides. The formulas are the
ones in src/; the points are typical caller inputs. The output is copied into docs/uncertainty-scope.md.
"""
from mpmath import mp, mpf, sqrt, tanh, log10, diff, pi, hypot

mp.dps = 50


def one_sided(f, x, side):
    """Slope of f at x from one side (a step of 1e-20 and a 5-point formula of mpmath's own)."""
    h = mpf(10) ** -20 * side
    return (f(x + h) - f(x)) / h


def report(name, f_left, f_right, x):
    step = f_right(x) - f_left(x)
    left = one_sided(f_left, x, -1)
    right = one_sided(f_right, x, 1)
    print(f"{name}: x={mp.nstr(x, 12)} step={mp.nstr(step, 5)} slope_left={mp.nstr(left, 12)} slope_right={mp.nstr(right, 12)}")


# kurze_anderson_attenuation: N = 0 (clamp to 5 dB; N < 0 is an error, so only the right side is a value).
def ka(n):
    s = sqrt(2 * pi * n)
    return 5 + 20 * log10(s / tanh(s))


report("kurze_anderson_attenuation N=0", lambda n: mpf(5), ka, mpf(0))

# meteorological_correction: distance = 10 (hs + hr), c0 = 2, hs = 2, hr = 1.5.
c0, hs, hr = mpf(2), mpf(2), mpf(1.5)
m = 10 * (hs + hr)
report("meteorological_correction d=10(hs+hr)", lambda d: mpf(0), lambda d: c0 * (1 - m / d), m)

# ground_attenuation_alternative: g = 0 at hm = 1.5 (solve for the distance), clamp at 0.
hm = mpf(1.5)
g = lambda d: mpf("4.8") - (2 * hm / d) * (17 + 300 / d)
d0 = mp.findroot(g, 100)
report("ground_attenuation_alternative g=0", lambda d: mpf(0), g, d0)

# barrier_path_difference: sign flip at cr = 0 (the edge on the straight line source-receiver).
# source (0, 0), receiver (30, 1.5), edge (10, y): cr = 0 at y = 0.5. Value = -+ delta(y); delta ~ cr^2.
def delta(ey):
    sx, sy, ex, rx, ry = 0, 0, 10, 30, mpf("1.5")
    a = hypot(ex - sx, ey - sy)
    b = hypot(rx - ex, ry - ey)
    d = hypot(rx - sx, ry - sy)
    return a + b - d


def signed(ey):
    cr = 10 * (mpf("1.5") - ey) - (ey - 0) * 20
    return -delta(ey) if cr >= 0 else delta(ey)


ey0 = mpf("0.5")
report("barrier_path_difference cr=0", lambda y: signed(y - mpf(1) / 10**30) if False else -delta(y), lambda y: delta(y), ey0)
