function [result, err] = molar_concentration_water_vapour(relative_humidity, temperature, pressure)
%MOLAR_CONCENTRATION_WATER_VAPOUR  Water vapour molar concentration in percent.
%   RESULT = ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)
%   [RESULT, ERR] = ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     relative_humidity: scalar or array; unit: see docs/c-api.md.
%     temperature: scalar or array; unit: kelvin.
%     pressure: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('molar_concentration_water_vapour', relative_humidity, temperature, pressure);
    else
        result = ricemath_outdoorsound_call('molar_concentration_water_vapour', relative_humidity, temperature, pressure);
    end
end
