package NativeLibrary;
use 5.020;
use strict;
use warnings;
use Exporter qw(import);
use Math::RiceMath::OutdoorSound ();
our @EXPORT_OK = qw(library_available skip_reason);

# One reason for every test that calls the C library, so the skips read the same everywhere.
sub skip_reason {
    return 'C library not installed (set RICEMATH_OUTDOOR_SOUND_LIB to the shared library)';
}

# True when the loader finds the shared library; a call without it dies with a clear sentence.
sub library_available {
    my $path = eval { Math::RiceMath::OutdoorSound::library_path() };
    $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = $path if defined $path;
    return defined $path;
}

1;

=head1 NAME

NativeLibrary - shared native-library availability checks for tests

=head1 DESCRIPTION

This test helper reports whether the distribution loader can find the native
library and supplies the common reason used when native-dependent tests skip.

=cut
