package main;

use 5.020;
use strict;
use warnings;
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);
use Test2::V0;
use version                      ();
use Math::RiceMath::OutdoorSound qw(fresnel_number divergence_between ray_height);

# Given the release version, when checked, then it uses strict CPAN syntax.
ok version::is_strict($Math::RiceMath::OutdoorSound::VERSION), 'strict version';
is $Math::RiceMath::OutdoorSound::VERSION, 'v0.1.1', 'release version';

# Given each platform, when names are requested, then native suffixes are used.
is [ Math::RiceMath::OutdoorSound::library_names('MSWin32') ],
    [qw(ricemath_outdoor_sound_capi.dll libricemath_outdoor_sound_capi.dll)], 'Windows names';
is [ Math::RiceMath::OutdoorSound::library_names('darwin') ],
    ['libricemath_outdoor_sound_capi.dylib'], 'macOS name';
is [ Math::RiceMath::OutdoorSound::library_names('linux') ],
    ['libricemath_outdoor_sound_capi.so'], 'Linux name';

# Given a missing explicit override, when resolved, then it fails without fallback.
{
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = '/no-such-ricemath-library';
    my $error = dies { Math::RiceMath::OutdoorSound::library_path(); };
    isa_ok $error, 'Math::RiceMath::OutdoorSound::Error::LibraryNotFound';
    like "$error", qr/RICEMATH_OUTDOOR_SOUND_LIB/xms, 'override named';
    like "$error", qr{\Qhttps://github.com/ricemath/ricemath-outdoor-sound/releases\E}xms,
        'release download named';
}

# Given no installed library, when a CPAN tester runs, then only live calls skip.
SKIP: {
    my $path = eval { Math::RiceMath::OutdoorSound::library_path(); };
    skip "Native library unavailable: $@", 3 if !defined $path;
    is fresnel_number( 1, 2 ),       1, 'Fresnel number through FFI';
    is divergence_between( 10, 10 ), 0, 'equal distances through FFI';
    is ray_height( 340, 0, 0, 10 ),  0, 'straight ray through FFI';
}

done_testing;

1;
