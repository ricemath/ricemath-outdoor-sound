package main;

use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(
    molar_concentration_water_vapour fresnel_number point_source_level
    divergence_between delany_bazley_impedance
);

printf "molar_concentration_water_vapour: %.6f\n", molar_concentration_water_vapour( 50, 293.15, 101325 );
printf "fresnel_number: %.6f\n",            fresnel_number( 0.5, 0.34 );
printf "point_source_level: %.4f\n",        point_source_level( 100, 1, 50 );
printf "divergence_between: %.4f\n",        divergence_between( 10, 100 );
my $impedance = delany_bazley_impedance( 1000, 20_000 );
printf "delany_bazley_impedance: %.4f %.4f\n", @{$impedance};

my $ok    = eval { fresnel_number( 0.5, 0 ); 1 };
my $error = $@;
if ( !$ok && ref $error && $error->isa('Math::RiceMath::OutdoorSound::Error') ) {
    printf "error kind: %s\n", $error->kind_name;
}
else { print "no error\n"; }

1;
