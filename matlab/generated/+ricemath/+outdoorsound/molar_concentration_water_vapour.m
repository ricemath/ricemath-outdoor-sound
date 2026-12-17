function result = molar_concentration_water_vapour(relative_humidity, temperature, pressure)
%MOLAR_CONCENTRATION_WATER_VAPOUR  Water vapour molar concentration in percent.
%   RESULT = ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     relative_humidity: scalar or array; unit: see docs/c-api.md.
%     temperature: scalar or array; unit: kelvin.
%     pressure: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('molar_concentration_water_vapour', relative_humidity, temperature, pressure);
end
