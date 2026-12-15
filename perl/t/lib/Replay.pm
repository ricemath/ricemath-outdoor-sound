package Replay;
use 5.020;
use strict;
use warnings;
use Carp     qw(croak);
use Exporter qw(import);
our @EXPORT_OK = qw(results_path read_results hex_to_double bits_of call_row function_name @NAMES);

# Function numbers follow the native results file. The second item is the position of the
# integer argument that the file carries but the public sub does not take (or undef).
our @NAMES = (
    [ saturation_pressure_ratio        => undef ],
    [ molar_concentration_water_vapour => undef ],
    [ relaxation_frequency_oxygen      => undef ],
    [ relaxation_frequency_nitrogen    => undef ],
    [ attenuation_coefficient          => undef ],
    [ barrier_path_difference          => undef ],
    [ fresnel_number                   => undef ],
    [ barrier_attenuation              => undef ],
    [ kurze_anderson_attenuation       => undef ],
    [ receiver_level                   => undef ],
    [ meteorological_correction        => undef ],
    [ a_weighted_level                 => 0 ],
    [ ground_attenuation_alternative   => undef ],
    [ path_length_difference           => undef ],
    [ specular_cos_angle               => undef ],
    [ two_ray_excess_attenuation       => undef ],
    [ delany_bazley_impedance          => undef ],
    [ plane_wave_reflection_coefficient => undef ],
    [ ray_radius_of_curvature          => undef ],
    [ ray_height                       => undef ],
    [ shadow_zone_distance             => undef ],
    [ point_source_level                => undef ],
    [ divergence_between               => undef ],
    [ line_source_level                => undef ],
    [ finite_line_source_level         => undef ],
);

sub results_path {
    my $path = $ENV{RICEMATH_OUTDOOR_SOUND_RESULTS};
    croak 'RICEMATH_OUTDOOR_SOUND_RESULTS is not set: it must name the fixture results file'
        if !defined $path || $path eq q{};
    return $path;
}

# Returns ( \@rows, $end ). Each row is a hash with the eight columns.
sub read_results {
    my ($path) = @_;
    open my $input, '<', $path or croak "Cannot open $path: $!";
    my ( @rows, $end );
    while ( my $line = <$input> ) {
        chomp $line;
        if ( $line =~ /\AEND[ ](\d+)\z/xms ) { $end = $1; next; }
        my @column = split /\t/xms, $line;
        croak "Bad results line: $line" if @column != 8 || $column[0] ne 'R';
        my %row;
        @row{qw(tag precision number variant arguments results status field)} = @column;
        push @rows, \%row;
    }
    close $input or croak "Cannot close $path: $!";
    return ( \@rows, $end );
}

sub hex_to_double { return unpack 'd<', pack 'Q<', hex $_[0]; }

sub bits_of {
    my ( $precision, $value ) = @_;
    return $precision eq 'f32' ? sprintf( '%08x', unpack 'L<', pack 'f<', $value )
        : sprintf( '%016x', unpack 'Q<', pack 'd<', $value );
}

sub function_name {
    my ($row) = @_;
    return $NAMES[ $row->{number} ][0] . ( $row->{precision} eq 'f32' ? '_f32' : q{} );
}

# Calls the public sub for one row. Returns ( $status, $result_bits, $field ).
sub call_row {
    my ( $function, $row ) = @_;
    my @args = map { hex_to_double($_) } split /;/xms, $row->{arguments};
    my $number = $row->{number};
    if ( defined $NAMES[$number][1] ) { my $length = shift @args; @args = ( [ splice @args, 0, $length ], [@args] ); }
    elsif ( $number == 5 ) { @args = map { [ splice @args, 0, 2 ] } 1 .. 3; }
    elsif ( $number == 9 )  { @args = ( @args[ 0, 1 ], [ @args[ 2 .. $#args ] ] ); }
    elsif ( $number == 15 ) { @args = ( @args[ 0 .. 3 ], [ @args[ 4, 5 ] ] ); }
    elsif ( $number == 17 ) { @args = ( [ @args[ 0, 1 ] ], $args[2] ); }
    my $result = eval { $function->(@args) };
    if ( my $error = $@ ) {
        croak $error if !ref $error || !$error->can('status');
        my $field = $error->field;
        return ( $error->status, q{-}, defined $field && length $field ? $field : q{-} );
    }
    my @values = ref $result eq 'ARRAY' ? @{$result} : ($result);
    return ( 0, join( q{;}, map { bits_of( $row->{precision}, $_ ) } @values ), q{-} );
}
1;
__END__

=head1 NAME

Replay - helpers that replay the native fixture results through the Perl dist

=cut
