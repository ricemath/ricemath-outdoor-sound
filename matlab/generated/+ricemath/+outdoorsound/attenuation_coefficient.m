function result = attenuation_coefficient(frequency, temperature, relative_humidity, pressure)
%ATTENUATION_COEFFICIENT  Atmospheric attenuation coefficient in dB/m.
%   RESULT = ricemath.outdoorsound.attenuation_coefficient(frequency, temperature, relative_humidity, pressure)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     frequency: scalar or array; unit: hertz.
%     temperature: scalar or array; unit: kelvin.
%     relative_humidity: scalar or array; unit: see docs/c-api.md.
%     pressure: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('attenuation_coefficient', frequency, temperature, relative_humidity, pressure);
end
