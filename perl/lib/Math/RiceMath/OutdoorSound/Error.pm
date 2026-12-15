package Math::RiceMath::OutdoorSound::Error;
use 5.020;
use strict;
use warnings;
use Carp qw(croak);
use overload q{""} => 'message', fallback => 1;

our @KINDS = qw(Ok InvalidInput NoValue NullPointer Panic UnknownError);
for my $kind ( @KINDS, 'LibraryNotFound' ) {
    my $class = __PACKAGE__ . "::$kind";
    ## no critic (ProhibitNoStrict) -- Install the fixed subclass inheritance table.
    no strict 'refs';
    @{ $class . '::ISA' } = (__PACKAGE__);
}
for my $field (
    qw(status kind kind_name field reason position expected found index
    expected_value found_value)
    )
{
    ## no critic (ProhibitNoStrict) -- Install fixed read-only detail accessors.
    no strict 'refs';
    *{$field} = sub { return $_[0]->{$field}; };
}

sub throw {
    my ( $class, %fields ) = @_;
    croak bless \%fields, $class;
}

sub message {
    my ($self) = @_;
    return join ': ', grep { defined && length } @{$self}{qw(kind_name field reason)};
}
1;
__END__

=head1 NAME

Math::RiceMath::OutdoorSound::Error - C status and per-call error detail

=head1 DESCRIPTION

Errors stringify to a message. Read-only accessors expose status (the full C code),
kind, kind_name, field, reason and position (zero-based C position, or undef).
expected, found, index, expected_value and found_value are undef unless present.
throw accepts named fields. Subclasses are InvalidInput, NoValue, NullPointer,
Panic, UnknownError and LibraryNotFound under this namespace.

=cut
