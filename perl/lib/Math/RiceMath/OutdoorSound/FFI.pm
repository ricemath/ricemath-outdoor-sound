package Math::RiceMath::OutdoorSound::FFI;
## no critic (Modules::ProhibitMultiplePackages) -- Keep internal ABI records in the loader file.
package Math::RiceMath::OutdoorSound::FFI::Detail;
use 5.020;
use strict;
use warnings;
use FFI::Platypus::Record;
record_layout_1(
    qw(sint32 code uint32 set uint64 expected uint64 found uint64 index
        double expected_value double found_value),
    'string(32)'  => 'field',
    'string(128)' => 'reason'
);

## no critic (Modules::ProhibitMultiplePackages) -- Keep internal ABI records in the loader file.
package Math::RiceMath::OutdoorSound::FFI::Complex;
use FFI::Platypus::Record;
record_layout_1(qw(double re double im));

## no critic (Modules::ProhibitMultiplePackages) -- Keep internal ABI records in the loader file.
package Math::RiceMath::OutdoorSound::FFI::ComplexF32;
use FFI::Platypus::Record;
record_layout_1(qw(float re float im));

## no critic (Modules::ProhibitMultiplePackages) -- Resume the loader after its internal records.
package Math::RiceMath::OutdoorSound::FFI;
use File::Basename qw(dirname);
use File::Spec;
use FFI::Platypus;
use Math::RiceMath::OutdoorSound::Error;
my $root = dirname(
    dirname( dirname( dirname( dirname( dirname( File::Spec->rel2abs(__FILE__) ) ) ) ) ) );
my $ffi;

sub library {
    return $ffi if $ffi;
    my $suffix = $^O eq 'darwin' ? 'dylib' : 'so';
    my $fallback
        = File::Spec->rel2abs("$root/target/release/libricemath_outdoor_sound_capi.$suffix");
    my $path = $ENV{RICEMATH_OUTDOOR_SOUND_LIB} // $fallback;
    if ( !-f $path ) {
        Math::RiceMath::OutdoorSound::Error::LibraryNotFound->throw(
            kind_name => 'library_not_found',
            reason    => "RICEMATH_OUTDOOR_SOUND_LIB=$path; fallback=$fallback"
        );
    }
    my $loaded = FFI::Platypus->new( api => 2 );
    $loaded->lib($path);
    $ffi = $loaded;
    return $ffi;
}

sub argument_kind {
    my ($name) = @_;
    my %kinds
        = qw(source 2 edge 2 receiver 2 reflection 2 impedance 2 attenuations 1 band_levels 1 a_corrections 1);
    return $kinds{$name} // 0;
}

sub bind_function {
    my ( $c_name, $arguments, $single, $complex ) = @_;
    my $type = $single ? 'float' : 'double';
    my @types;
    for my $argument ( @{$arguments} ) {
        my $kind = argument_kind($argument);
        push @types, $kind ? "$type\[\]" : $type;
        push @types, 'size_t' if $kind == 1;
    }
    my $class  = 'Math::RiceMath::OutdoorSound::FFI::Complex' . ( $single ? 'F32' : q{} );
    my $output = $complex ? "record($class)*" : "$type*";
    return library()
        ->function( $c_name,
        [ @types, $output, 'record(Math::RiceMath::OutdoorSound::FFI::Detail)*' ], 'sint32' );
}

sub check {
    my ( $status, $detail ) = @_;
    return if !$status;
    my $kind
        = library()->function( 'rm_outdoorsound_error_kind', ['sint32'], 'sint32' )->call($status);
    my $kind_name
        = library()
        ->function( 'rm_outdoorsound_error_kind_name', ['sint32'], 'string' )
        ->call($status);
    my %fields = (
        status    => $status,
        kind      => $kind,
        kind_name => $kind_name,
        field     => unpack( 'Z*', $detail->field ),
        reason    => unpack( 'Z*', $detail->reason ),
        position  => $status >= 256 ? int( $status / 256 ) - 1 : undef
    );
    my $bit = 1;
    for my $field (qw(expected found index expected_value found_value)) {
        $fields{$field} = $detail->$field() if $detail->set & $bit;
        $bit *= 2;
    }
    my $class       = $Math::RiceMath::OutdoorSound::Error::KINDS[$kind] // 'UnknownError';
    my $error_class = "Math::RiceMath::OutdoorSound::Error::$class";
    $error_class->throw(%fields);
    return;
}
1;
__END__

=head1 NAME

Math::RiceMath::OutdoorSound::FFI - Internal C loader and ABI records

Uses RICEMATH_OUTDOOR_SOUND_LIB, otherwise target/release under the repository root.
Detail and complex records follow the C header field order and native types.

=cut
