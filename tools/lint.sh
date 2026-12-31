#!/bin/sh
# Lint of the languages other than Rust and Python: tools/lint.sh [--all | --list | LANGUAGE ...]
# With no argument it takes the languages whose folder has a change that no shared branch has. It builds nothing.
# A missing tool is an error. The gate runs it with --all.
set -u
cd "$(dirname "$0")/.." || exit 1
for place in "$HOME/.local/bin" "$HOME/.local/opt/gnatcheck/gate-bin" "$HOME/.local/rlang/bin" "$HOME/perl5/bin" "$HOME/.local/go/bin" "$HOME/go/bin"; do
    PATH="$PATH:$place"
done
export PATH LC_ALL=C.UTF-8
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"
JS=${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}/node_modules
PATH="$JS/.bin:$PATH"
export PATH
OUT=$(mktemp -d) || exit 1
trap 'rm -rf "$OUT"' EXIT
COBOL_FORM=-free
LANGUAGES="capi wasm go ada r java csharp fortran cobol perl matlab excel excel-xll kotlin php swift vb"

# The files with a change: commits that only this branch and its own task branch have, and the working tree.
changed() {
    git log --format= --name-only HEAD --not --exclude='origin/task/*' --remotes=origin
    git diff --name-only HEAD
    git ls-files --others --exclude-standard
}

files() { # files FOLDER PATTERN...: tracked and new files below the folder
    folder=$1; shift
    for pattern in "$@"; do git ls-files --cached --others --exclude-standard -- "$folder/$pattern"; done | sort -u
}

lint_capi() {
    C_INC="-I capi/include"
    C_FILES=$(files capi '*.c')
    W="-Wall -Wextra -Wpedantic -Werror"
    for f in $C_FILES; do
        gcc -std=c99 $W -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $C_INC -c "$f" -o /dev/null || return 1
    done
    for h in $(files capi 'include/*.h'); do
        cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include -x c -c "$h" -o "$OUT/header-c.o" || return 1
        c++ -x c++ -std=c++11 -Wall -Wextra -Werror -pedantic -I capi/include -c "$h" -o "$OUT/header-cpp.o" || return 1
        echo "#include \"$h\"" | gcc -std=c11 $W -fsyntax-only -I . -x c - || return 1
        echo "#include \"$h\"" | g++ -std=c++11 $W -fsyntax-only -I . -x c++ - || return 1
    done
    clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet $C_FILES -- -std=c99 $C_INC || return 1
    cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c99 --quiet $C_INC $C_FILES
}

type_check() { # each TypeScript project below the folder
    for p in $(files "$1" 'tsconfig*.json' '*/tsconfig*.json'); do tsc --noEmit -p "$p" || return 1; done
}

lint_wasm() {
    for f in $(files wasm '*.js' '*.mjs'); do node --check "$f" || return 1; done
    type_check wasm || return 1
    # The original strict JS configuration also checks the declaration files.
    if [ -f tools/lint/tsconfig.lint.json ]; then tsc -p tools/lint/tsconfig.lint.json || return 1; fi
    for f in $(files tools '*.js' '*.mjs'); do node --check "$f" || return 1; done
}

lint_go() {
    for tool in gofumpt goimports; do
        out=$("$tool" -l go) || return 1
        [ -z "$out" ] || { echo "$tool -l lists: $out"; return 1; }
    done
    (cd go && go vet ./... && staticcheck ./... && golangci-lint run ./...)
}

lint_ada() {
    export ADA_BUILD_ROOT="$OUT/ada"
    mkdir -p "$ADA_BUILD_ROOT" || return 1
    nice -n 10 gnatformat --check --no-project ada/src/*.ads ada/src/*.adb ada/tests/*.ads ada/tests/*.adb ada/examples/*.ads ada/examples/*.adb || return 1
    nice -n 10 gnatcheck -P ada/ricemath_outdoor_sound.gpr -U \
        -o "$ADA_BUILD_ROOT/gnatcheck.out" -rules -from="$PWD/ada/gnatcheck.rules"
}

lint_r() {
    Rscript -e 'for (f in list.files("r", "[.]R$", recursive = TRUE, full.names = TRUE)) parse(f)' >/dev/null || return 1
    Rscript -e 'e <- new.env(); for (f in list.files("r/R", full.names = TRUE)) sys.source(f, e)
        x <- character(); codetools::checkUsageEnv(e, report = function(m) x <<- c(x, m), suppressLocalUnused = FALSE)
        x <- grep("no visible|C_", x, value = TRUE, invert = TRUE); cat(x, sep = ""); quit(status = length(x) > 0)'
}

lint_java() {
    javac --release 22 -proc:none -Xlint:all -Werror -d "$OUT/java" $(files java 'src/main/*.java') || return 1
    javac --release 22 -proc:none -Xlint:all -Werror -cp "$OUT/java" -d "$OUT/java-test" $(files java 'src/test/*.java')
}

lint_csharp() {
    DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 dotnet format whitespace csharp --folder --verify-no-changes
}

lint_fortran() { # a file waits until the modules that it uses exist
    todo=$(files fortran 'src/*.f90')
    while [ -n "$todo" ]; do
        wait=
        for f in $todo; do
            gfortran -std=f2018 -ffree-line-length-none -Wall -Wextra -Werror -fsyntax-only -J "$OUT" -I "$OUT" "$f" 2>"$OUT/diagnostics" || wait="$wait $f"
        done
        [ "$wait" != " $todo" ] && [ "$(echo $wait)" != "$(echo $todo)" ] || { cat "$OUT/diagnostics" >&2; return 1; }
        todo=$wait
    done
}

lint_cobol() {
    books=$(files cobol '*.cpy' | sed 's|/[^/]*$||; s|^|-I |' | sort -u)
    for f in $(files cobol '*.cbl' '*.cob'); do
        cobc -fsyntax-only -Wall $COBOL_FORM $books "$f" || return 1
    done
}

lint_perl() {
    perl_files=$(files perl '*.pm' '*.t' '*.pl' 'Makefile.PL')
    for f in $perl_files; do
        if [ "${f##*.}" = pm ]; then
            pod_output=$(podchecker -warnings -warnings "$f" 2>&1) || { echo "$pod_output"; return 1; }
            case "$pod_output" in *'*** ERROR'*|*'*** WARNING'*) echo "$pod_output"; return 1 ;; esac
        fi
    done
    perl -e '
  for my $file (@ARGV) {
    open my $input, "<", $file or die "$file: $!\n";
    while (<$input>) {
      next unless /##\s*no\s+critic\b/;
      /## no critic \([A-Za-z]\w*(?:::\w+)+(?:[ ,]+[A-Za-z]\w*(?:::\w+)+)*\) -- \S/
        or die "$file:$.: lint exception requires named policies and a reason\n";
    }
    close $input or die "$file: $!\n";
  }
' $perl_files || return 1
    perlcritic --profile perl/.perlcriticrc $perl_files || return 1
    for f in $perl_files; do
        perltidy --profile=perl/.perltidyrc -st "$f" >"$OUT/perltidy" || return 1
        diff -u "$f" "$OUT/perltidy" || return 1
    done
}

lint_matlab() {
    mh_lint --brief matlab || return 1
    [ ! -e matlab/miss_hit.cfg ] || mh_style --brief matlab
}

lint_excel() {
    tsc -p excel/tsconfig.json --noEmit || return 1
    [ -d "$JS/@types/node" ] || { echo "required package @types/node is not installed under $JS"; return 1; }
    tsc --noEmit --target ES2022 --module NodeNext --moduleResolution NodeNext --strict \
        --erasableSyntaxOnly --rewriteRelativeImportExtensions --verbatimModuleSyntax \
        --noUncheckedIndexedAccess --skipLibCheck \
        --types node --typeRoots "$JS/@types" excel/tests/*.test.ts || return 1
    [ -d "$JS/typescript-eslint" ] || { echo "required package typescript-eslint is not installed under $JS"; return 1; }
    eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests || return 1
    prettier --config excel/package.json --check excel || return 1
    if grep -rnE 'eslint-disable' excel --include='*.ts' --include='*.mjs' --exclude-dir=node_modules \
        | grep -vE 'eslint-disable-next-line [@A-Za-z0-9/_-]+ -- .+'; then
        echo "eslint-disable needs a rule and ' -- <reason>' (lines above)"; return 1
    fi
}

lint_excel_xll() {
    MINGW_INC=/usr/x86_64-w64-mingw32/include
    clang-tidy --config-file=excel-xll/.clang-tidy --quiet excel-xll/src/xll.c excel-xll/tests/harness.c -- -std=c11 --target=x86_64-w64-mingw32 -isystem "$MINGW_INC" -Icapi/include -Iexcel-xll/src || return 1
    cppcheck --platform=win64 --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c11 --quiet -D_WIN64 -Icapi/include -Iexcel-xll/src excel-xll/src/xll.c excel-xll/tests/harness.c
}

lint_kotlin() {
    javac --release 22 -Xlint:all -Werror -d "$OUT/java" $(files java 'src/main/*.java') || return 1
    kotlinc -Werror -jvm-target 22 -cp "$OUT/java" -d "$OUT/kotlin" $(files kotlin 'src/main/*.kt') || return 1
    kotlinc -Werror -jvm-target 22 -cp "$OUT/java:$OUT/kotlin" -d "$OUT/kotlin-test" $(files kotlin 'src/test/*.kt')
}

lint_php() {
    for f in $(files php '*.php'); do php -l "$f" >/dev/null || return 1; done
}

lint_swift() {
    for f in $(files swift '*.swift'); do swiftc -frontend -parse -warnings-as-errors "$f" || return 1; done
}

lint_vb() {
    DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 dotnet format whitespace vb --folder --verify-no-changes
}

# Selection and file discovery require git; do not hide a missing prerequisite in a pipeline.
if [ "${1-}" != --list ] && ! command -v git >/dev/null 2>&1; then
    echo "lint: required tool git is not installed" >&2
    exit 1
fi
case "${1-}" in
    --all | --list) selected=$LANGUAGES ;;
    "") selected=$(changed | cut -d/ -f1 | sort -u) ;;
    *) selected=$* ;;
esac
for language in $LANGUAGES; do
    [ -d "$language" ] && printf '%s\n' $selected | grep -qx "$language" || continue
    if [ "${1-}" = --list ]; then echo "$language"; continue; fi
    function_name=$(printf '%s' "$language" | tr - _)
    (lint_"$function_name") >"$OUT/$language.txt" 2>&1 || { cat "$OUT/$language.txt"; echo "lint: $language has findings"; touch "$OUT/red"; }
    echo "lint: $language is done"
done
test ! -e "$OUT/red"
