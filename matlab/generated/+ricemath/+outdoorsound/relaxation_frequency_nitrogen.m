function result = relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)
%RELAXATION_FREQUENCY_NITROGEN  Nitrogen relaxation frequency in hertz.
%   RESULT = ricemath.outdoorsound.relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     molar_concentration: scalar or array; unit: see docs/c-api.md.
%     temperature: scalar or array; unit: kelvin.
%     pressure: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('relaxation_frequency_nitrogen', molar_concentration, temperature, pressure);
end
