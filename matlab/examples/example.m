% Example calls of the outdoor sound functions.
% Copyright (c) 2026 Kevin J. Rice

vapour = ricemath.outdoorsound.molar_concentration_water_vapour(50, 293.15, 101325);
fprintf('water vapour at 50 percent humidity: %.12g\n', vapour);

level = ricemath.outdoorsound.point_source_level(100, 1, [10 20]);
fprintf('point source at 10 m and 20 m: %.12g dB, %.12g dB\n', level);

number = ricemath.outdoorsound.fresnel_number(0.5, 0.25);
screen = ricemath.outdoorsound.kurze_anderson_attenuation(number);
fprintf('barrier: N = %.12g, %.12g dB\n', number, screen);

ground = ricemath.outdoorsound.delany_bazley_impedance(500, 200000);
fprintf('ground impedance: %.12g + %.12g i\n', ground.re, ground.im);

[result, err] = ricemath.outdoorsound.molar_concentration_water_vapour(-1, 293.15, 101325);
fprintf('error: %s (result is empty: %d)\n', err.message, isempty(result));
