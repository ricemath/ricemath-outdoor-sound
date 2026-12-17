function result = two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
%TWO_RAY_EXCESS_ATTENUATION  Two-ray excess attenuation in decibels; reflection is real part then imaginary part.
%   RESULT = ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     source_height: scalar or array; unit: metres.
%     receiver_height: scalar or array; unit: metres.
%     distance: scalar or array; unit: metres.
%     wavenumber: scalar or array; unit: see docs/c-api.md.
%     reflection: pair of two numbers, not broadcast; unit: see docs/c-api.md.
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    result = ricemath_outdoorsound_call('two_ray_excess_attenuation', source_height, receiver_height, distance, wavenumber, reflection);
end
