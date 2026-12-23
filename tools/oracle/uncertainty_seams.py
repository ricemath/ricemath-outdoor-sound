"""Seams of the plain functions, at 50 digits (mpmath only; no code of the crate is used).

Run: python3 -I tools/oracle/uncertainty_seams.py
For each seam it prints the step of the value and the slopes on both sides. The formulas are the
ones in src/; the points are typical caller inputs. The output is copied into
docs/uncertainty-scope.md.
"""

from collections.abc import Callable
from typing import Any

from mpmath import hypot, log10, mp, mpf, pi, sqrt, tanh

mp.dps = 50

Num = Any
Fn = Callable[[Num], Num]


def one_sided(f: Fn, x: Num, side: int) -> Num:
    """Slope of f at x from one side (a step of 1e-20)."""
    h = mpf(10) ** -20 * side
    return (f(x + h) - f(x)) / h


def report(name: str, f_left: Fn, f_right: Fn, x: Num) -> None:
    """Print the step and the two slopes of a seam at x."""
    step = f_right(x) - f_left(x)
    left = one_sided(f_left, x, -1)
    right = one_sided(f_right, x, 1)
    print(
        f"{name}: x={mp.nstr(x, 12)} step={mp.nstr(step, 5)} "
        f"slope_left={mp.nstr(left, 12)} slope_right={mp.nstr(right, 12)}",
    )


def zero(_x: Num) -> Num:
    """Return the clamp value 0."""
    return mpf(0)


def five(_x: Num) -> Num:
    """Return the clamp value 5 dB."""
    return mpf(5)


def ka(n: Num) -> Num:
    """Kurze-Anderson attenuation; N = 0 is the clamp to 5 dB (N < 0 is an error)."""
    if n == 0:
        return mpf(5)
    s = sqrt(2 * pi * n)
    return 5 + 20 * log10(s / tanh(s))


report("kurze_anderson_attenuation N=0", five, ka, mpf(0))

# meteorological_correction: distance = 10 (hs + hr), c0 = 2, hs = 2, hr = 1.5.
c0, hs, hr = mpf(2), mpf(2), mpf("1.5")
m = 10 * (hs + hr)
report("meteorological_correction d=10(hs+hr)", zero, lambda d: c0 * (1 - m / d), m)

# ground_attenuation_alternative: g = 0 at hm = 1.5 (solve for the distance), clamp at 0.
hm = mpf("1.5")


def g(d: Num) -> Num:
    """Ground term before the clamp."""
    return mpf("4.8") - (2 * hm / d) * (17 + 300 / d)


d0 = mp.findroot(g, (15, 30), solver="anderson")
report("ground_attenuation_alternative g=0", zero, g, d0)


# barrier_path_difference: sign flip at cr = 0 (the edge on the straight line source-receiver).
# source (0, 0), receiver (30, 1.5), edge (10, y): cr = 0 at y = 0.5. Value = -+ delta(y).
def delta(ey: Num) -> Num:
    """Path difference for the edge height ey."""
    sx, sy, ex, rx, ry = 0, 0, 10, 30, mpf("1.5")
    a = hypot(ex - sx, ey - sy)
    b = hypot(rx - ex, ry - ey)
    d = hypot(rx - sx, ry - sy)
    return a + b - d


def signed(ey: Num) -> Num:
    """Signed path difference; the sign follows cr."""
    cr = 15 - 30 * ey
    return -delta(ey) if cr >= 0 else delta(ey)


report("barrier_path_difference cr=0", signed, signed, mpf("0.5"))
