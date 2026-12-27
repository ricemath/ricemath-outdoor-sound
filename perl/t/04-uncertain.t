package main;

use 5.020;
use strict;
use warnings;
use Carp    qw(croak);
use English qw(-no_match_vars);
use FindBin qw($Bin);
use Test2::V0;
use lib "$Bin/lib";
use NativeLibrary qw(library_available skip_reason);
plan skip_all => skip_reason() if !library_available();

use Math::RiceMath::OutdoorSound qw(
    barrier_path_difference two_ray_excess_attenuation plane_wave_reflection_coefficient
    delany_bazley_impedance fresnel_number divergence_between kurze_anderson_attenuation
    receiver_level
);
my %api
    = map { $_ => Math::RiceMath::OutdoorSound->can($_) } @Math::RiceMath::OutdoorSound::EXPORT_OK;

plan skip_all => 'repository checkout required' if !-e "$Bin/../../.git";

sub rec {
    my ( $value, $std_dev ) = @_;
    return { value => $value, std_dev => $std_dev };
}

# Build the arguments in the original order from flat items (a point or complex number takes two).
sub build {
    my ( $function, @i ) = @_;
    return ( [ @i[ 0, 1 ] ], [ @i[ 2, 3 ] ], [ @i[ 4, 5 ] ] )
        if $function eq 'barrier_path_difference';
    return ( @i[ 0 .. 3 ],   [ @i[ 4, 5 ] ] ) if $function eq 'two_ray_excess_attenuation';
    return ( [ @i[ 0, 1 ] ], $i[2] )          if $function eq 'plane_wave_reflection_coefficient';
    return @i;
}

sub close_to {
    my ( $got, $want ) = @_;
    return abs( $got - $want ) <= 1e-9 * ( abs($want) > 1e-12 ? abs($want) : 1e-12 ) + 1e-300;
}

# Given the reference file, when the existing names get records, then value bits match the plain call
# and std_dev and gradient agree with the reference (Perl matches the uncertainty reference).
open my $handle, '<', "$Bin/../../tests/data/uncertain_reference.tsv" or croak "open: $OS_ERROR";
my @reference = <$handle>;
close $handle or croak "close: $OS_ERROR";
open my $gone_handle, '<', "$Bin/../../docs/withdrawn.txt" or croak "open: $OS_ERROR";
my %withdrawn = map { ( split /\t/xms )[0] => 1 } grep {length} <$gone_handle>;
close $gone_handle or croak "close: $OS_ERROR";
my $checked = 0;
local $SIG{__WARN__} = sub { return; };    # near_limit warnings are checked below

for my $line (@reference) {
    chomp $line;
    next if $line =~ /\A\#/xms;
    my ( $label, $vs, $ss, $gs, $sd ) = split /\t/xms, $line;
    my ( $function, $part ) = split /[.]/xms, $label;
    next if $withdrawn{$function};    # withdrawn: docs/WITHDRAWN.md
    my @values = split /,/xms, $vs;
    my @stds   = split /,/xms, $ss;
    my @items  = map { $stds[$_] == 0 && $_ == 0 ? $values[$_] : rec( $values[$_], $stds[$_] ) }
        0 .. $#values;
    my $result = $api{$function}->( build( $function, @items ) );
    my $plain  = $api{$function}->( build( $function, @values ) );
    my $out    = $part ? $result->{$part}                  : $result;
    my $want   = $part ? $plain->[ $part eq 're' ? 0 : 1 ] : $plain;
    is pack( 'd', $out->{value} ), pack( 'd', $want ), "$label value bits";
    ok close_to( $out->{std_dev}, $sd ), "$label std_dev";
    my @g = split /,/xms, $gs;
    ok close_to( $out->{gradient}[$_], $g[$_] ), "$label gradient $_" for 0 .. $#g;
    my $exact = $api{$function}->( build( $function, map { rec( $_, 0 ) } @values ) );
    is + ( $part ? $exact->{$part} : $exact )->{std_dev}, 0,
        "$label exact input gives zero std_dev";
    $checked++;
}
ok $checked >= 60, "rows checked: $checked";

# Given plain numbers, when called, then the result is a plain number or pair (Plain Perl calls stay unchanged).
is ref \fresnel_number( 0.5, 0.34 ),           'SCALAR', 'plain result is a scalar';
is ref delany_bazley_impedance( 1000, 20000 ), 'ARRAY',  'plain complex result is a pair';
like dies { fresnel_number(0.5) }, qr/expects\s2\sarguments/xms, 'argument count error unchanged';

# Given invalid inputs, when called, then the error names the reason (Perl rejects invalid inputs).
for my $bad ( -1, 9**9**9, -9**9**9, 9**9**9 / 9**9**9 ) {
    my $error = dies { fresnel_number( rec( 0.5, $bad ), 0.34 ) };
    isa_ok $error, ['Math::RiceMath::OutdoorSound::Error::BadStdDev'], "bad std_dev $bad";
    is $error->field, 'std_dev', 'field is std_dev';
}
like dies { fresnel_number( bless( {}, 'Math::RiceMath::Uncertain' ), 0.34 ) }, qr/correlations/xms,
    'Uncertain object rejected with the reason';
like dies { receiver_level( rec( 1, 0 ), 0, [1] ) }, qr/does\snot\saccept\suncertain/xms,
    'out of scope function rejects records';
isa_ok dies { divergence_between( rec( -1, 0.1 ), 10 ) },
    ['Math::RiceMath::OutdoorSound::Error::InvalidInput'], 'nominal range violation';

# Given a nominal value near its limit, when called, then the full result and a near_limit warning follow
# (Perl warns near input limits).
{
    my @warnings;
    local $SIG{__WARN__} = sub { push @warnings, @_ };
    my $result = kurze_anderson_attenuation( rec( 0.1, 0.1 ) );
    ok defined $result->{value}, 'full result';
    like "@warnings", qr/near_limit:\sfresnel_number/xms, 'carp names the input';
}

# Given a corner, when called, then near_limit is issued and the result is kept (Perl preserves corner results).
{
    my @warnings;
    local $SIG{__WARN__} = sub { push @warnings, @_ };
    my $result = kurze_anderson_attenuation( rec( 0, 0.1 ) );
    ok defined $result->{std_dev},     'corner keeps std_dev';
    ok !exists $result->{unavailable}, 'no unavailable key for a corner';
    like "@warnings", qr/near_limit/xms, 'corner issues near_limit through carp';
}

done_testing;
1;
