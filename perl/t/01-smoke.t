package main;

use 5.020;
use strict;
use warnings;
use Carp       qw(croak);
use English    qw(-no_match_vars);
use File::Path qw(make_path);
use File::Spec;
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
use Test2::V0;
use lib "$Bin/lib";
use NativeLibrary                qw(library_available skip_reason);
use version                      ();
use Math::RiceMath::OutdoorSound qw(fresnel_number divergence_between ray_height);

# Given the release version, when checked, then it uses strict CPAN syntax.
ok version::is_strict($Math::RiceMath::OutdoorSound::VERSION), 'strict version';
is $Math::RiceMath::OutdoorSound::VERSION, 'v0.1.2', 'release version';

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
    my $releases = 'https://github.com/ricemath/ricemath-outdoor-sound/releases';
    like "$error", qr/\Q$releases\E/xms, 'release download named';
}

sub discovery_order {
    my $temporary   = tempdir( CLEANUP => 1 );
    my ($name)      = Math::RiceMath::OutdoorSound::library_names($^O);
    my @directories = map {"$temporary/$_"} qw(override alien share checked system);
    $directories[2] .= '/auto/share/dist/Math-RiceMath-OutdoorSound';
    make_path(@directories);
    my @paths = map { File::Spec->catfile( $_, $name ) } @directories;
    for my $path (@paths) {
        open my $file, '>', $path or croak "Cannot create $path: $OS_ERROR";
        close $file or croak "Cannot close $path: $OS_ERROR";
    }
    my $alien = mock 'Alien::RiceMath' => ( add => [ dynamic_libs => sub { return $paths[1]; } ] );
    my $check = mock 'FFI::CheckLib'   => ( add => [ find_lib     => sub { return $paths[3]; } ] );
    local $INC{'Alien/RiceMath.pm'}        = __FILE__;
    local $INC{'FFI/CheckLib.pm'}          = __FILE__;
    local @INC                             = ( "$temporary/share", @INC );
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = $paths[0];
    local $ENV{LD_LIBRARY_PATH}            = $directories[4];
    local $ENV{DYLD_LIBRARY_PATH}          = $directories[4];
    local $ENV{PATH}                       = $directories[4];
    is Math::RiceMath::OutdoorSound::library_path(), $paths[0], 'override precedes Alien';
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = q{};
    is Math::RiceMath::OutdoorSound::library_path(), $paths[1], 'Alien precedes share';
    $alien->override( dynamic_libs => sub { return; } );
    is Math::RiceMath::OutdoorSound::library_path(), $paths[2], 'share precedes CheckLib';
    local @INC = grep { ref || $_ ne "$temporary/share" } @INC;
    is Math::RiceMath::OutdoorSound::library_path(), $paths[3], 'CheckLib precedes system';
    $check->override( find_lib => sub { return "$temporary/missing"; } );
    is Math::RiceMath::OutdoorSound::library_path(), $paths[4], 'core system path scan';
    $alien->override( dynamic_libs => sub { croak 'optional Alien failure'; } );
    $check->override( find_lib     => sub { croak 'optional CheckLib failure'; } );
    is Math::RiceMath::OutdoorSound::library_path(), $paths[4], 'optional failures fall through';
    return;
}

# Given several sources, when resolved, then the first existing file wins.
discovery_order();

# Given no library file, when a call is made, then one sentence names file, variable and archive.
{
    my $missing = File::Spec->catfile( tempdir( CLEANUP => 1 ), 'no-library' );
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = $missing;
    my ($name) = Math::RiceMath::OutdoorSound::library_names($^O);
    my $error = dies { fresnel_number( 1, 2 ); };
    isa_ok $error, 'Math::RiceMath::OutdoorSound::Error::LibraryNotFound';
    like "$error", qr/\Q$name\E/xms,                  'missing file named';
    like "$error", qr/RICEMATH_OUTDOOR_SOUND_LIB/xms, 'variable named';
    my $releases = 'https://github.com/ricemath/ricemath-outdoor-sound/releases';
    like "$error",   qr/\Q$releases\E/xms, 'archive place named';
    unlike "$error", qr/\n/xms,            'one line';
}

# Given no installed library, when a CPAN tester runs, then only live calls skip.
SKIP: {
    skip NativeLibrary::skip_reason(), 3 if !NativeLibrary::library_available();
    is fresnel_number( 1, 2 ),       1, 'Fresnel number through FFI';
    is divergence_between( 10, 10 ), 0, 'equal distances through FFI';
    is ray_height( 340, 0, 0, 10 ),  0, 'straight ray through FFI';
}

done_testing;

1;
