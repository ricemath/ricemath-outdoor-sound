function tarball = build_pkg(out_dir, mex_file)
%BUILD_PKG  Write the Octave package tarball of the outdoor sound functions.
%   TARBALL = build_pkg(OUT_DIR, MEX_FILE) stages the package under OUT_DIR and
%   writes OUT_DIR/ricemath-outdoorsound-<version>.tar.gz. MEX_FILE is the built
%   gateway. OUT_DIR must be outside the source tree.
%
%   Copyright (c) 2026 Kevin J. Rice

    here = fileparts(mfilename('fullpath'));
    matlab_dir = fileparts(here);
    root = fileparts(matlab_dir);
    out_dir = make_absolute_filename(out_dir);
    if strncmp([out_dir filesep], [root filesep], numel(root) + 1)
        error('build_pkg:tree', 'out_dir must be outside the source tree');
    end
    text = fileread(fullfile(here, 'DESCRIPTION'));
    tok = regexp(text, 'Version: (\S+)', 'tokens', 'once');
    name = 'ricemath-outdoorsound';
    stage = fullfile(out_dir, 'stage');
    top = fullfile(stage, name);
    inst = fullfile(top, 'inst');
    make_folder(out_dir);
    make_folder(stage);
    make_folder(top);
    make_folder(inst);

    copy_into(fullfile(matlab_dir, 'src', '*.m'), inst);
    copy_into(fullfile(matlab_dir, 'generated', '+ricemath'), fullfile(inst, '+ricemath'));
    copy_into(mex_file, inst);
    copy_into(fullfile(here, 'DESCRIPTION'), top);
    copy_into(fullfile(root, 'LICENSE-MIT'), top);
    % Octave pkg requires the licence under the name COPYING.
    copy_into(fullfile(root, 'LICENSE-MIT'), fullfile(top, 'COPYING'));
    write_index(fullfile(top, 'INDEX'), root);

    plain = fullfile(out_dir, [name '-' tok{1} '.tar']);
    tar(plain, name, stage);
    gzip(plain);
    delete(plain);
    tarball = [plain '.gz'];
end

function make_folder(path)
    [ok, message] = mkdir(path);
    if ~ok
        error('build_pkg:mkdir', '%s: %s', path, message);
    end
end

function copy_into(from, to)
    [ok, message] = copyfile(from, to);
    if ~ok
        error('build_pkg:copy', '%s: %s', from, message);
    end
end

function write_index(path, root)
    script = fullfile(root, 'tools', 'matlab', 'gen_mex.py');
    % -I and no bytecode: this call must not write a file into the source tree.
    [status, output] = system(sprintf('PYTHONDONTWRITEBYTECODE=1 python3 -I "%s" --list', script));
    if status ~= 0
        error('build_pkg:list', 'gen_mex.py --list failed: %s', output);
    end
    names = strsplit(strtrim(output), sprintf('\n'));
    fid = fopen(path, 'w');
    fprintf(fid, 'ricemath-outdoorsound >> Outdoor sound propagation\n');
    fprintf(fid, 'Outdoor sound\n');
    fprintf(fid, ' ricemath.outdoorsound.%s\n', names{:});
    fclose(fid);
end
