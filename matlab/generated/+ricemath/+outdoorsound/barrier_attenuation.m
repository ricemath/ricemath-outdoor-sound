function result = barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
%BARRIER_ATTENUATION  Barrier attenuation with caller coefficients in decibels.
%   RESULT = ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     path_difference: scalar or array; unit: metres.
%     wavelength: scalar or array; unit: metres.
%     c2: scalar or array; unit: see docs/c-api.md.
%     c3: scalar or array; unit: see docs/c-api.md.
%     meteorological_factor: scalar or array; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('barrier_attenuation', path_difference, wavelength, c2, c3, meteorological_factor);
end
