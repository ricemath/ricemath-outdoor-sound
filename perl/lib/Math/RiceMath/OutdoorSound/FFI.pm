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
use FFI::Platypus;
use Math::RiceMath::OutdoorSound::Error;
my $ffi;

sub library {
    return $ffi if $ffi;
    my $path   = Math::RiceMath::OutdoorSound::library_path();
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

my %propagators;

# Bind one C propagate export: values, std_devs, correlation (null), outputs, gradient, detail.
sub bind_propagate {
    my ($c_name) = @_;
    return $propagators{$c_name}
        //= library()
        ->function( $c_name,
        [ ('opaque') x 5, 'record(Math::RiceMath::OutdoorSound::FFI::Detail)*' ], 'sint32' );
}

sub buffer_pointer {
    my ($reference) = @_;    # a reference keeps the pointer on the caller's own string
    require FFI::Platypus::Buffer;
    my ($pointer) = FFI::Platypus::Buffer::scalar_to_buffer( ${$reference} );
    return $pointer;
}

sub note_text {
    my ($note) = @_;
    return library()->function( 'rm_outdoor_sound_note_text', ['uint32'], 'string' )->call($note);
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

Uses the library discovery routine in Math::RiceMath::OutdoorSound.
Detail and complex records follow the C header field order and native types.

=cut
