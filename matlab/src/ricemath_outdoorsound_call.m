function varargout = ricemath_outdoorsound_call(name, varargin)
%RICEMATH_OUTDOORSOUND_CALL  Call the MEX gateway of the C library by function name.
%   RESULT = ricemath_outdoorsound_call(NAME, ARG1, ...) runs the function NAME of the
%   generated table for real arrays. The wrappers of ricemath.outdoorsound call it.
%
%   Copyright (c) 2026 Kevin J. Rice

    [varargout{1:max(nargout, 1)}] = ricemath_outdoorsound_mex(name, varargin{:});
end
