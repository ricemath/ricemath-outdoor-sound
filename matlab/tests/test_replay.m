function test_replay()
%TEST_REPLAY  Replay of every fixture row through the wrappers, against the Rust results.
%   The file named by RICEMATH_OUTDOOR_SOUND_RESULTS holds R lines and one END line.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_replay'')');
end

%!function text = hex_of(x)
%!  text = lower(dec2hex(typecast(double(x(:)'), 'uint64'), 16));
%!  text = strjoin(cellstr(text)', ';');
%!endfunction

%!function x = number_of(hex)
%!  x = double(typecast(bitshift(uint64(hex2dec(hex(1:8))), 32) + uint64(hex2dec(hex(9:16))), 'double'));
%!endfunction

%!function list = values_of(text)
%!  list = [];
%!  if ! strcmp(text, '-')
%!    parts = strsplit(text, ';');
%!    list = zeros(1, numel(parts));
%!    for k = 1:numel(parts)
%!      list(k) = number_of(parts{k});
%!    end
%!  end
%!endfunction

%!function path = results_path()
%!  path = getenv('RICEMATH_OUTDOOR_SOUND_RESULTS');
%!  if isempty(path)
%!    error('test_replay:unset', 'RICEMATH_OUTDOOR_SOUND_RESULTS is not set: no fixture results to replay');
%!  end
%!endfunction

%!function [r, err] = run_row(number, a, precision)
%!  % Arguments of one row, packed by the kinds of the generated table.
%!  if strcmp(precision, 'f32')
%!    a = single(a);
%!  end
%!  switch number
%!    case 5
%!      [r, err] = ricemath.outdoorsound.barrier_path_difference(a(1:2), a(3:4), a(5:6));
%!    case 9
%!      [r, err] = ricemath.outdoorsound.receiver_level(a(1), a(2), a(3:end));
%!    case 11
%!      n = double(a(1));
%!      [r, err] = ricemath.outdoorsound.a_weighted_level(a(2:1 + n), a(2 + n:end));
%!    case 15
%!      [r, err] = ricemath.outdoorsound.two_ray_excess_attenuation(a(1), a(2), a(3), a(4), a(5:6));
%!    case 17
%!      [r, err] = ricemath.outdoorsound.plane_wave_reflection_coefficient(a(1:2), a(3));
%!    otherwise
%!      names = ricemath_outdoorsound_mex('functions');
%!      f = str2func(['ricemath.outdoorsound.' names{number + 1}]);
%!      c = num2cell(a);
%!      [r, err] = f(c{:});
%!  end
%!endfunction

%!function [differences, count, seen, expected_end] = replay(path)
%!  lines = strsplit(strtrim(fileread(path)), "\n");
%!  expected_end = sscanf(lines{end}, 'END %d');
%!  lines = lines(1:end - 1);
%!  differences = {};
%!  count = 0;
%!  seen = zeros(2, 25);
%!  for k = 1:numel(lines)
%!    c = strsplit(lines{k}, "\t");
%!    assert(numel(c), 8);
%!    assert(c{1}, 'R');
%!    number = str2double(c{3});
%!    status = str2double(c{7});
%!    seen(1 + strcmp(c{2}, 'f32'), number + 1) += 1;
%!    [r, err] = run_row(number, values_of(c{5}), c{2});
%!    if isempty(err)
%!      got_status = 0; got_field = '-';
%!    else
%!      got_status = err.status; got_field = '-';
%!      if isfield(err, 'field'), got_field = err.field; end
%!    end
%!    got_bits = '-';
%!    if status == 0
%!      if isstruct(r), got_bits = hex_of([r.re r.im]); else got_bits = hex_of(r); end
%!    end
%!    count += 1;
%!    if got_status != status || ! strcmp(got_bits, c{6}) || ! strcmp(got_field, c{8})
%!      differences{end + 1} = sprintf('line %d, function %d (%s)', k, number, c{4});
%!    end
%!  end
%!endfunction

%!test
%! % Given the fixture results file, every R line has the same status, bits and detail field.
%! tic;
%! [differences, count, seen, expected_end] = replay(results_path());
%! printf('replayed %d lines, %d differences, %.1f s\n', count, numel(differences), toc);
%! for k = 1:min(10, numel(differences))
%!   printf('  %s\n', differences{k});
%! end
%! assert(numel(differences), 0);
%! assert(count, expected_end);
%! % The five withdrawn functions (numbers 0, 2, 3, 4, 10) have no fixture rows; every other function has.
%! kept = setdiff(0:24, [0 2 3 4 10]);
%! assert(all(all(seen(:, kept + 1) > 0)));
%! assert(all(all(seen(:, [0 2 3 4 10] + 1) == 0)));

%!test
%! % Given RICEMATH_OUTDOOR_SOUND_RESULTS unset, the replay fails with a message naming it.
%! saved = getenv('RICEMATH_OUTDOOR_SOUND_RESULTS');
%! unwind_protect
%!   unsetenv('RICEMATH_OUTDOOR_SOUND_RESULTS');
%!   try
%!     results_path();
%!     assert(false);
%!   catch e
%!     assert(! isempty(strfind(e.message, 'RICEMATH_OUTDOOR_SOUND_RESULTS')));
%!   end
%! unwind_protect_cleanup
%!   setenv('RICEMATH_OUTDOOR_SOUND_RESULTS', saved);
%! end_unwind_protect

%!test
%! % A '-' field is none, not a hex number.
%! assert(isempty(values_of('-')));
%! assert(values_of('3ff0000000000000'), 1);
