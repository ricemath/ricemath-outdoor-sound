package Replay;
use 5.020;
use strict;
use warnings;
use Carp     qw(croak);
use Exporter qw(import);
our @EXPORT_OK
    = qw(withdrawn_names results_path read_results hex_to_double bits_of call_row function_name @NAMES);

# Function numbers follow the native results file. The second item is the position of the
# integer argument that the file carries but the public sub does not take (or undef).
our @NAMES = (
    [ saturation_pressure_ratio         => undef ],
    [ molar_concentration_water_vapour  => undef ],
    [ relaxation_frequency_oxygen       => undef ],
    [ relaxation_frequency_nitrogen     => undef ],
    [ attenuation_coefficient           => undef ],
    [ barrier_path_difference           => undef ],
    [ fresnel_number                    => undef ],
    [ barrier_attenuation               => undef ],
    [ kurze_anderson_attenuation        => undef ],
    [ receiver_level                    => undef ],
    [ meteorological_correction         => undef ],
    [ a_weighted_level                  => 0 ],
    [ ground_attenuation_alternative    => undef ],
    [ path_length_difference            => undef ],
    [ specular_cos_angle                => undef ],
    [ two_ray_excess_attenuation        => undef ],
    [ delany_bazley_impedance           => undef ],
    [ plane_wave_reflection_coefficient => undef ],
    [ ray_radius_of_curvature           => undef ],
    [ ray_height                        => undef ],
    [ shadow_zone_distance              => undef ],
    [ point_source_level                => undef ],
    [ divergence_between                => undef ],
    [ line_source_level                 => undef ],
    [ finite_line_source_level          => undef ],
);

# A withdrawn function (docs/withdrawn.txt) is closed: its rows are not replayed (docs/WITHDRAWN.md).
sub withdrawn_names {
    my ($root) = @_;
    my %closed;
    open my $in, '<', "$root/docs/withdrawn.txt" or croak "Cannot open withdrawn.txt: $!";
    while ( my $line = <$in> ) {
        my ($name) = split /\t/xms, $line;
        $closed{$name} = 1 if defined $name && length $name;
    }
    close $in or croak "Cannot close withdrawn.txt: $!";
    return %closed;
}

# Argument shapes: the file carries flat numbers; some public subs take points or slices.
my %SHAPE = (
    5 => sub {
        return map { [ splice @_, 0, 2 ] } 1 .. 3;
    },
    9  => sub { return ( @_[ 0, 1 ], [ @_[ 2 .. $#_ ] ] ); },
    11 => sub { my $length = shift; return ( [ splice @_, 0, $length ], [@_] ); },
    15 => sub { return ( @_[ 0 .. 3 ],   [ @_[ 4, 5 ] ] ); },
    17 => sub { return ( [ @_[ 0, 1 ] ], $_[2] ); },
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
    my @lines = <$input>;
    close $input or croak "Cannot close $path: $!";
    my ( @rows, $end );
    for my $line (@lines) {
        chomp $line;
        if ( $line =~ /\AEND[ ](\d+)\z/xms ) { $end = $1; next; }
        my @column = split /\t/xms, $line;
        croak "Bad results line: $line" if @column != 8 || $column[0] ne 'R';
        my %row;
        @row{qw(tag precision number variant arguments results status field)} = @column;
        push @rows, \%row;
    }
    return ( \@rows, $end );
}

sub hex_to_double {
    my ($text) = @_;
    return unpack 'd<', pack 'Q<', unpack 'Q>', pack 'H*', $text;
}

sub bits_of {
    my ( $precision, $value ) = @_;
    return $precision eq 'f32'
        ? sprintf( '%08x',  unpack 'L<', pack 'f<', $value )
        : sprintf( '%016x', unpack 'Q<', pack 'd<', $value );
}

sub function_name {
    my ($row) = @_;
    return $NAMES[ $row->{number} ][0] . ( $row->{precision} eq 'f32' ? '_f32' : q{} );
}

# Calls the public sub for one row. Returns ( $status, $result_bits, $field ).
sub call_row {
    my ( $function, $row ) = @_;
    my @args  = map { hex_to_double($_) } split /;/xms, $row->{arguments};
    my $shape = $SHAPE{ $row->{number} };
    @args = $shape->(@args) if $shape;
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
