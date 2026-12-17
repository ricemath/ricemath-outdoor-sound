function result = saturation_pressure_ratio(temperature)
%SATURATION_PRESSURE_RATIO  Saturation pressure ratio at temperature in kelvin.
%   RESULT = ricemath.outdoorsound.saturation_pressure_ratio(temperature)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     temperature: scalar or array; unit: kelvin.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('saturation_pressure_ratio', temperature);
end
