package main;
use 5.020;
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/lib";
use Test2::V0;
use Math::RiceMath::OutdoorSound;
use FindBin;
use File::Spec;
use Replay qw(results_path read_results hex_to_double bits_of call_row function_name @NAMES);

plan skip_all => 'repository results required'
    if !-e "$Bin/../../.git" && !$ENV{RICEMATH_OUTDOOR_SOUND_RESULTS};

# Given the variable unset, when the path is asked for, then the message names it.
{
    local $ENV{RICEMATH_OUTDOOR_SOUND_RESULTS} = undef;
    like dies { results_path(); }, qr/RICEMATH_OUTDOOR_SOUND_RESULTS/xms, 'unset variable named';
}

# Given the native results file, when each R line goes through the public sub, then it agrees.
my ( $rows, $end ) = read_results( results_path() );
is $end,            scalar @{$rows}, 'R count equals END';
is scalar @{$rows}, 1915,            'every fixture row is present';
# A withdrawn function (docs/withdrawn.txt) is closed: its rows are not replayed (docs/WITHDRAWN.md).
my %withdrawn;
{
    my $file = File::Spec->catfile( $FindBin::Bin, qw(.. .. docs withdrawn.txt) );
    open my $in, '<', $file or die "Cannot open $file: $!";
    while ( my $line = <$in> ) { my ($name) = split /\t/xms, $line; $withdrawn{$name} = 1 if defined $name && length $name; }
    close $in or die "Cannot close $file: $!";
}
my %closed = map { $_ => 1 } grep { $withdrawn{ $NAMES[$_][0] } } 0 .. $#NAMES;
my ( %seen, @differences, %count );
for my $row ( @{$rows} ) {
    next if $closed{ $row->{number} };
    my $function = Math::RiceMath::OutdoorSound->can( function_name($row) );
    $seen{ $row->{precision} }{ $row->{number} }++;
    $count{ $row->{precision} }++;
    if ( !$function ) { push @differences, function_name($row) . ' missing'; next; }
    my $expected
        = $row->{results} eq q{-}
        ? q{-}
        : join q{;}, map { bits_of( $row->{precision}, hex_to_double($_) ) }
        split /;/xms, $row->{results};
    my @actual = call_row( $function, $row );
    my @wanted = ( $expected, $row->{status}, $row->{field} );
    next if $actual[1] eq $wanted[0] && $actual[0] eq $wanted[1] && $actual[2] eq $wanted[2];
    push @differences,
          "$row->{precision} "
        . function_name($row)
        . " $row->{variant}: "
        . "expected @wanted, got @actual[1,0,2]";
}
note "replayed $count{f64} f64 and $count{f32} f32 lines";
note $_ for @differences[ 0 .. ( $#differences < 9 ? $#differences : 9 ) ];
note 'differences: ' . @differences;
is \@differences, [], 'same status, bits and detail field';
for my $precision (qw(f64 f32)) {
    is [ sort { $a <=> $b } keys %{ $seen{$precision} } ], [ grep { !$closed{$_} } 0 .. $#NAMES ],
        "$precision: every function has a line";
}
done_testing;
1;
