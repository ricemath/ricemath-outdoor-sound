# Math::RiceMath::OutdoorSound

This Perl module calculates outdoor sound propagation through the C library.
It provides air absorption, ground reflection, barriers, rays, and sound levels.

Get a prebuilt C archive from [Releases](https://github.com/ricemath/ricemath-outdoor-sound/releases).
Extract the archive for your platform.
Set `RICEMATH_OUTDOOR_SOUND_LIB` to the full path of its shared library.
The file ends in `.so` on Linux, `.dylib` on macOS, or `.dll` on Windows.
Install the package: `cpanm Math::RiceMath::OutdoorSound@0.1.2`. If the registry does not have this version, build it from the source: see the
[Perl guide](https://github.com/ricemath/ricemath-outdoor-sound/blob/HEAD/docs/perl.md#install).

```perl
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(fresnel_number);
printf "Fresnel number: %.6f\n", fresnel_number(0.5, 0.34);
```

The loader also checks Alien::RiceMath, installed share directories, and system paths.
Alien::RiceMath and FFI::CheckLib are optional.
See the [Perl guide](https://github.com/ricemath/ricemath-outdoor-sound/blob/HEAD/docs/perl.md).
This distribution uses the MIT license.
