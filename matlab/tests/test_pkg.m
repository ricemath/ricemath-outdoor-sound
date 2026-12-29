function test_pkg()
%TEST_PKG  Build the Octave package, install it in a temporary prefix and call it.
%
%   Copyright (c) 2026 Kevin J. Rice

    disp('run with test(''test_pkg'')');
end

%!function list = tree_files(root)
%!  [status, output] = system(sprintf(['cd "%s" && find . -path ./target -prune -o ' ...
%!    '-path ./.git -prune -o -print | sort'], root));
%!  assert(status, 0);
%!  list = output;
%!endfunction

%!function restore(folder, prefix, arch, list_file, old_path)
%!  path(old_path);
%!  pkg('prefix', prefix, arch);
%!  list_folder = fileparts(list_file);
%!  if ~isempty(list_folder) && exist(list_folder, 'dir') == 0
%!    [ok, message] = mkdir(list_folder);
%!    assert(ok, message);
%!  end
%!  pkg('local_list', list_file);
%!  path(old_path);
%!  confirm_recursive_rmdir(false, 'local');
%!  % Return status so a busy temporary file does not fail the test.
%!  [ok, message] = rmdir(folder, 's');
%!  if ~ok
%!    warning('test_pkg:cleanup', '%s: %s', folder, message);
%!  end
%!endfunction

%!test
%! root = fileparts(fileparts(fileparts(which('test_pkg'))));
%! mex_file = which('ricemath_outdoorsound_mex');
%! assert(! isempty(mex_file));
%! before = tree_files(root);
%! folder = tempname();
%! [old_prefix, old_arch] = pkg('prefix');
%! old_list = pkg('local_list');
%! old_path = path();
%! addpath(fullfile(root, 'matlab', 'pkg'));
%! assert(mkdir(folder));
%! done = onCleanup(@() restore(folder, old_prefix, old_arch, old_list, old_path));
%! tarball = build_pkg(fullfile(folder, 'out'), mex_file);
%! assert(exist(tarball, 'file'), 2);
%! pkg('prefix', fullfile(folder, 'prefix'), fullfile(folder, 'arch'));
%! pkg('local_list', fullfile(folder, 'list'));
%! pkg('install', '-local', tarball);
%! pkg('load', 'ricemath-outdoorsound');
%! used = which('ricemath_outdoorsound_call');
%! assert(strncmp(used, folder, numel(folder)), used);
%! r = ricemath.outdoorsound.fresnel_number(0.5, 0.25);
%! assert(r, 4);
%! pkg('unload', 'ricemath-outdoorsound');
%! pkg('uninstall', '-local', 'ricemath-outdoorsound');
%! assert(tree_files(root), before);

%!test
%! % Given an out_dir in the tree, when build_pkg runs, then it refuses.
%! here = fileparts(which('test_pkg'));
%! old_path = path();
%! addpath(fullfile(here, '..', 'pkg'));
%! unwind_protect
%!   fail('build_pkg(here, ''x'')', 'outside the source tree');
%! unwind_protect_cleanup
%!   path(old_path);
%! end_unwind_protect
