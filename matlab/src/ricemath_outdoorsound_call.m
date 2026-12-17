function varargout = ricemath_outdoorsound_call(name, varargin)
%RICEMATH_OUTDOORSOUND_CALL  Call the MEX gateway of the C library by function name.
%   RESULT = ricemath_outdoorsound_call(NAME, ARG1, ...) runs NAME from the generated
%   table. A C status throws ricemath:outdoorsound:<kind name>. The message uses the
%   words of the Rust Display text. Each number in it is the shortest %.17g text that
%   reads back the same value.
%
%   [RESULT, ERR] = ricemath_outdoorsound_call(...) does not throw for a C status.
%   RESULT is [] and ERR is a struct with status, kind_name, message and the set
%   detail fields, or [] on success.
%
%   Copyright (c) 2026 Kevin J. Rice

    [result, err] = ricemath_outdoorsound_mex(name, varargin{:});
    if isstruct(err)
        err.message = display_message(err);
        if nargout < 2
            error(['ricemath:outdoorsound:' err.kind_name], '%s', err.message);
        end
    end
    varargout{1} = result;
    if nargout > 1
        varargout{2} = err;
    end
end

function text = display_message(err)
% Words of the Rust Display for InvalidInput and NoValue.
    reason = shortest_numbers(err.message);
    named = isfield(err, 'field') && ~isempty(err.field);
    if strcmp(err.kind_name, 'invalid_input') && named
        text = ['invalid input ' err.field ': ' reason];
    elseif strcmp(err.kind_name, 'no_value')
        text = ['no value: ' reason];
    elseif named
        text = [reason ' (argument ' err.field ')'];
    else
        text = reason;
    end
end

function text = shortest_numbers(text)
% Each number becomes the shortest %.17g text that reads back the same value.
    pattern = '[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?';
    [tokens, extents] = regexp(text, pattern, 'match', 'tokenExtents');
    for k = numel(tokens):-1:1
        value = sscanf(tokens{k}, '%f');
        if numel(value) ~= 1
            continue;
        end
        short = shortest_number(value);
        span = extents{k};
        text = [text(1:span(1) - 1) short text(span(2) + 1:end)];
    end
end

function text = shortest_number(value)
    if isnan(value)
        text = 'NaN';
        return;
    end
    if isinf(value)
        if value < 0
            text = '-Inf';
        else
            text = 'Inf';
        end
        return;
    end
    if value == 0
        text = '0';
        return;
    end
    bits = typecast(value, 'uint64');
    for digits = 1:17
        text = sprintf('%.*g', digits, value);
        back = sscanf(text, '%f');
        if numel(back) == 1 && typecast(back, 'uint64') == bits
            return;
        end
    end
end
