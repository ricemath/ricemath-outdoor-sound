function [result, err] = delany_bazley_impedance(frequency, flow_resistivity)
%DELANY_BAZLEY_IMPEDANCE  Delany-Bazley normalised impedance.
%   RESULT = ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)
%   [RESULT, ERR] = ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)
%   The two-output form does not throw for a C status: RESULT is [] and ERR a struct
%   with status, kind_name, message and the set detail fields; ERR is [] on success.
%
%   Inputs (real arrays, broadcast; the shape of the first array is kept;
%   single input calls the single precision export and gives single):
%     frequency: scalar or array; unit: hertz.
%     flow_resistivity: scalar or array; unit: see docs/c-api.md.
%   A scalar struct with fields value and std_dev may replace any number; the result
%   is then a struct with value, std_dev and gradient (see docs/matlab.md).
%   Output: struct with the C fields re and im (arrays of the input shape).
%   Errors: ricemath:outdoorsound:<kind name>, with the C detail text.
%
%   Copyright (c) 2026 Kevin J. Rice

    if nargout > 1
        [result, err] = ricemath_outdoorsound_call('delany_bazley_impedance', frequency, flow_resistivity);
    else
        result = ricemath_outdoorsound_call('delany_bazley_impedance', frequency, flow_resistivity);
    end
end
