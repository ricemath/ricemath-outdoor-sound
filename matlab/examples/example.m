% Example calls of the outdoor sound functions.
% Copyright (c) 2026 Kevin J. Rice

loss = ricemath.outdoorsound.attenuation_coefficient(1000, 293.15, 50, 101325);
fprintf('air absorption at 1 kHz: %.12g dB per metre\n', loss);

level = ricemath.outdoorsound.point_source_level(100, 1, [10 20]);
fprintf('point source at 10 m and 20 m: %.12g dB, %.12g dB\n', level(1), level(2));

number = ricemath.outdoorsound.fresnel_number(0.5, 0.25);
screen = ricemath.outdoorsound.kurze_anderson_attenuation(number);
fprintf('barrier: N = %.12g, %.12g dB\n', number, screen);

ground = ricemath.outdoorsound.delany_bazley_impedance(500, 200000);
fprintf('ground impedance: %.12g + %.12g i\n', ground.re, ground.im);

[result, err] = ricemath.outdoorsound.saturation_pressure_ratio(-1);
fprintf('error: %s (result is empty: %d)\n', err.message, isempty(result));
