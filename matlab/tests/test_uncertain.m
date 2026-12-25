function test_uncertain()
%TEST_UNCERTAIN  Octave tests of scalar-struct inputs: reference replay, errors, warnings.
%   Reads tests/data/uncertain_reference.tsv; no other file and no log.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_uncertain'')');
end

%!function args = args_of(name, v, s, exact)
%!  % Original argument order; a pair argument is a cell of two parts.
%!  parts = cell(1, numel(v));
%!  for k = 1:numel(v)
%!    if exact
%!      parts{k} = v(k);
%!    else
%!      parts{k} = struct('value', v(k), 'std_dev', s(k));
%!    end
%!  end
%!  args = parts;
%!  if strcmp(name, 'two_ray_excess_attenuation')
%!    args = [parts(1:4), {parts(5:6)}];
%!  elseif strcmp(name, 'plane_wave_reflection_coefficient')
%!    args = [{parts(1:2)}, parts(3)];
%!  elseif strcmp(name, 'barrier_path_difference')
%!    args = {parts(1:2), parts(3:4), parts(5:6)};
%!  end
%!endfunction

%!function args = plain_of(name, v)
%!  args = num2cell(v);
%!  if strcmp(name, 'two_ray_excess_attenuation')
%!    args = [args(1:4), {v(5:6)}];
%!  elseif strcmp(name, 'plane_wave_reflection_coefficient')
%!    args = [{v(1:2)}, args(3)];
%!  elseif strcmp(name, 'barrier_path_difference')
%!    args = {v(1:2), v(3:4), v(5:6)};
%!  end
%!endfunction

%!function r = near(a, b)
%!  r = abs(a - b) <= 1e-9 * max(abs(b), 1e-300) + 1e-300;
%!endfunction

%!test
%! % Given the reference file, when each row runs with structs, then it agrees (MATLAB matches the reference).
%! root = fileparts(fileparts(fileparts(which('ricemath_outdoorsound_call'))));
%! lines = strsplit(fileread(fullfile(root, 'tests', 'data', 'uncertain_reference.tsv')), "\n");
%! gone = strsplit(fileread(fullfile(root, 'docs', 'withdrawn.txt')), "\n");
%! gone = cellfun(@(l) strtok(l, "\t"), gone, 'UniformOutput', false);
%! rows = 0;
%! for k = 1:numel(lines)
%!   if isempty(lines{k}) || lines{k}(1) == '#'
%!     continue;
%!   end
%!   c = strsplit(lines{k}, "\t");
%!   v = str2double(strsplit(c{2}, ','));
%!   s = str2double(strsplit(c{3}, ','));
%!   g = str2double(strsplit(c{4}, ','));
%!   parts = strsplit(c{1}, '.');
%!   name = parts{1};
%!   if any(strcmp(name, gone))
%!     continue;  % withdrawn: docs/WITHDRAWN.md
%!   end
%!   f = str2func(['ricemath.outdoorsound.' name]);
%!   r = f(args_of(name, v, s, false){:});
%!   plain = f(plain_of(name, v){:});
%!   if numel(parts) == 2
%!     r = r.(parts{2});
%!     plain = plain.(parts{2});
%!   end
%!   assert(typecast(r.value, 'uint64'), typecast(plain, 'uint64'));
%!   assert(near(r.std_dev, str2double(c{5})), c{1});
%!   assert(all(near(r.gradient, g)), c{1});
%!   rows = rows + 1;
%! end
%! assert(rows > 20);

%!test
%! % Given only exact inputs, when structs with std_dev 0 are used, then the deviation is 0.
%! r = ricemath.outdoorsound.fresnel_number(struct('value', 1, 'std_dev', 0), 0.5);
%! assert(r.std_dev, 0);
%! assert(r.value, ricemath.outdoorsound.fresnel_number(1, 0.5));

%!test
%! % Given a struct array, a bad std_dev or an invalid nominal input, then an error names the reason.
%! f = @ricemath.outdoorsound.fresnel_number;
%! bad = {-1, Inf, NaN};
%! for k = 1:3
%!   try
%!     f(struct('value', 1, 'std_dev', bad{k}), 0.5);
%!     error('no error');
%!   catch e
%!     assert(e.identifier, 'ricemath:outdoorsound:bad_std_dev');
%!     assert(! isempty(strfind(e.message, 'std_dev')));
%!   end
%! end
%! try
%!   f(repmat(struct('value', 1, 'std_dev', 1), 1, 2), 0.5);
%!   error('no error');
%! catch e
%!   assert(! isempty(strfind(e.message, 'struct array')));
%! end
%! try
%!   f(struct('value', 1, 'std_dev', 1), -0.5);
%!   error('no error');
%! catch e
%!   assert(e.identifier, 'ricemath:outdoorsound:invalid_input');
%! end

%!test
%! % Given a nominal input whose interval leaves its range, then the result comes with near_limit.
%! lastwarn('');
%! r = ricemath.outdoorsound.kurze_anderson_attenuation(struct('value', 1e-5, 'std_dev', 1e-5));
%! [msg, id] = lastwarn();
%! assert(id, 'ricemath:outdoorsound:near_limit');
%! assert(! isempty(strfind(msg, 'fresnel_number')));
%! assert(isfinite(r.value));

%!test
%! % Given a function with array inputs, when a struct is given, then it is not accepted.
%! try
%!   ricemath.outdoorsound.receiver_level(struct('value', 1, 'std_dev', 1), 1);
%!   error('no error');
%! catch e
%!   assert(isempty(strfind(e.message, 'no error')));
%! end
