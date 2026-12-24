function [result, err] = relaxation_frequency_oxygen(molar_concentration, pressure)
%RELAXATION_FREQUENCY_OXYGEN  Oxygen relaxation frequency in hertz.
%   RESULT = ricemath.outdoorsound.relaxation_frequency_oxygen(molar_concentration, pressure)
%   [RESULT, ERR] = ricemath.outdoorsound.relaxation_frequency_oxygen(molar_concentration, pressure)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     molar_concentration: scalar or array; unit: see docs/c-api.md.
%     pressure: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: array of the input shape.
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('relaxation_frequency_oxygen', molar_concentration, pressure);
    else
        result = ricemath_outdoorsound_call('relaxation_frequency_oxygen', molar_concentration, pressure);
    end
end
