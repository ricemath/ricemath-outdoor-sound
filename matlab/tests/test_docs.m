function test_docs()
%TEST_DOCS  Keep docs/matlab.md equal to the example script and to the function list.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_docs'')');
end

%!function root = tree_root()
%!  root = fileparts(fileparts(fileparts(which('test_docs'))));
%!endfunction

%!function body = block_after(text, lead, language)
%!  at = strfind(text, lead);
%!  assert(! isempty(at), ['marker not found: ' lead]);
%!  rest = text(at(1):end);
%!  % dotall: a fenced block has more than one line, and '.' does not cross lines.
%!  tok = regexp(rest, ['```' language '\n(.*?)```'], 'tokens', 'once', 'dotall');
%!  assert(! isempty(tok), ['no ' language ' block']);
%!  body = tok{1};
%!endfunction

%!function compare_lines(want, got)
%!  want = strsplit(want, "\n");
%!  got = strsplit(got, "\n");
%!  for k = 1:max(numel(want), numel(got))
%!    a = '<none>';
%!    b = '<none>';
%!    if k <= numel(want), a = want{k}; end
%!    if k <= numel(got), b = got{k}; end
%!    if ! strcmp(a, b)
%!      error('line %d differs: document "%s", script "%s"', k, a, b);
%!    end
%!  end
%!endfunction

%!test
%! % The text block after the marker is the output of the example.
%! doc = fileread(fullfile(tree_root(), 'docs', 'matlab.md'));
%! script = fullfile(tree_root(), 'matlab', 'examples', 'example.m');
%! got = evalc(sprintf('source(''%s'')', script));
%! marker = '<!-- expected output of matlab/examples/example.m -->';
%! compare_lines(block_after(doc, marker, 'text'), got);

%!test
%! % The matlab block of the Example part equals the script.
%! doc = fileread(fullfile(tree_root(), 'docs', 'matlab.md'));
%! script = fileread(fullfile(tree_root(), 'matlab', 'examples', 'example.m'));
%! compare_lines(block_after(doc, "\n## Quick start\n", 'matlab'), script);

%!test
%! % A changed output line fails and the message names the line.
%! try
%!   compare_lines("a\nb\n", "a\nc\n");
%!   error('no failure');
%! catch e
%!   assert(! isempty(strfind(e.message, 'line 2 differs: document "b"')));
%! end

%!test
%! % The document names every function of gen_mex.py --list.
%! doc = fileread(fullfile(tree_root(), 'docs', 'matlab.md'));
%! tool = fullfile(tree_root(), 'tools', 'matlab', 'gen_mex.py');
%! [status, output] = system(sprintf('PYTHONDONTWRITEBYTECODE=1 python3 -I "%s" --list', tool));
%! assert(status, 0);
%! names = strsplit(strtrim(output), "\n");
%! assert(numel(names) > 1);
%! for k = 1:numel(names)
%!   assert(! isempty(strfind(doc, ["\n### `" names{k} "`\n"])), names{k});
%! end
