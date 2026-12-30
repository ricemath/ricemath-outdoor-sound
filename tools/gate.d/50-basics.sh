# Gate steps of OUTSOUND-REPOSITORY-BASICS: the small rules, the parts list and the pkg-config file.
step "basics: files, one version, workflows, links, words, package (self-test, then the check)"
python3 -I tools/check_basics.py --self-test
python3 -I tools/check_basics.py

step "C library: parts list and pkg-config file of the C archive"
require_tool cc
require_tool pkg-config
basics_dir="$(mktemp -d)"
python3 -I tools/make_sbom.py ricemath-outdoor-sound-capi "$basics_dir/capi.cdx.json"
test -s "$basics_dir/capi.cdx.json"
mkdir -p "$basics_dir/pkg/include" "$basics_dir/pkg/lib"
cp capi/include/*.h "$basics_dir/pkg/include/"
cp target/release/libricemath_outdoor_sound_capi.so "$basics_dir/pkg/lib/"
python3 -I tools/c_pkg_config.py "$basics_dir/pkg" ricemath_outdoor_sound_capi
PKG_CONFIG_PATH="$basics_dir/pkg/lib/pkgconfig" pkg-config --exists ricemath_outdoor_sound_capi
# shellcheck disable=SC2046
PKG_CONFIG_PATH="$basics_dir/pkg/lib/pkgconfig" cc -std=c99 -Wall -Wextra -Werror -pedantic \
  capi/examples/example.c -o "$basics_dir/example-pkg" \
  $(PKG_CONFIG_PATH="$basics_dir/pkg/lib/pkgconfig" pkg-config --cflags --libs ricemath_outdoor_sound_capi)
LD_LIBRARY_PATH="$basics_dir/pkg/lib" "$basics_dir/example-pkg" > "$basics_dir/example-pkg.txt"
diff -u target/capi/example-expected.txt "$basics_dir/example-pkg.txt"
