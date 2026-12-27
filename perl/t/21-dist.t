package main;

use 5.020;
use strict;
use warnings;

use Carp    qw(croak);
use English qw( -no_match_vars );
use CPAN::Meta;
use CPAN::Meta::Validator;
use Cwd        qw(getcwd);
use File::Copy qw(copy);
use File::Find qw(find);
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
use Test2::V0;

use IPC::Open3 qw(open3);
use Symbol     qw(gensym);

plan skip_all => 'repository checkout required' if !-e "$Bin/../../.git";

sub run_in {
    my ( $directory, @command ) = @_;
    my $error = gensym;
    chdir $directory or croak "Cannot enter $directory: $OS_ERROR";
    my $pid = open3( my $in, my $out, $error, @command );
    close $in or croak "Cannot close input: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $text   = <$out>;
    my $errors = <$error>;
    waitpid $pid, 0;
    return [ $CHILD_ERROR, ( $text // q{} ) . ( $errors // q{} ) ];
}

my $make = 0;
for my $path ( split /:/xms, $ENV{PATH} // q{} ) {
    $make = 1 if -x "$path/make";
}
plan skip_all => 'make is not installed' if !$make;

my $start     = getcwd();
my $temporary = tempdir( CLEANUP => 1 );
my $copy      = "$temporary/perl";

# Given a copy of perl/ outside the tree, when built, then the dist checks pass.
my $root = "$Bin/..";
make_path($copy);
find(
    {   no_chdir => 1,
        wanted   => sub {
            my $name = $File::Find::name;
            $name =~ s{\A\Q$root\E/?}{}xms;
            return if $name eq q{};
            if ( -d $File::Find::name ) { make_path("$copy/$name"); }
            else {
                copy( $File::Find::name, "$copy/$name" ) or croak "Cannot copy $name: $OS_ERROR";
            }
            return;
        },
    },
    $root
);
for my $step ( [ $EXECUTABLE_NAME, 'Makefile.PL' ], [ 'make', 'distmeta' ],
    [ 'make', 'distcheck' ] )
{
    my $result = run_in( $copy, @{$step} );
    is $result->[0], 0, "@{$step} works" or diag $result->[1];
}

# Given generated metadata, when validated, then meta-spec 2 and release resources exist.
my $meta      = CPAN::Meta->load_file("$copy/Math-RiceMath-OutdoorSound-v0.1.2/META.json");
my $validator = CPAN::Meta::Validator->new( $meta->as_struct, { version => 2 } );
ok $validator->is_valid, 'metadata validates against meta-spec 2';
is $meta->meta_spec_version, 2,                                     'meta-spec version 2';
is [ $meta->authors ],       ['Kevin J. Rice <info@ricemath.com>'], 'author';
my %licenses = map { $_ => 1 } $meta->licenses;
is [ sort keys %licenses ], ['mit'], 'MIT license';

# Given the LICENSE of the distribution, when read, then it holds the full MIT and Apache-2.0 texts.
open my $licence_handle, '<', "$Bin/../LICENSE" or croak "Cannot read LICENSE: $OS_ERROR";
local $INPUT_RECORD_SEPARATOR = undef;
my $license = <$licence_handle>;
close $licence_handle or croak "Cannot close LICENSE: $OS_ERROR";
ok index( $license, 'Permission is hereby granted, free of charge' ) >= 0, 'full MIT text';
ok index( $license, 'TERMS AND CONDITIONS FOR USE, REPRODUCTION, AND DISTRIBUTION' ) >= 0,
    'full Apache-2.0 text';
my $resources = $meta->resources;
is $resources->{repository}{web}, 'https://github.com/ricemath/ricemath-outdoor-sound',
    'repository web';
ok $resources->{homepage},        'homepage';
ok $resources->{bugtracker}{web}, 'bugtracker';
my $dist = run_in( $copy, 'make', 'dist' );
is $dist->[0], 0, 'make dist works' or diag $dist->[1];
chdir $start or croak "Cannot return: $OS_ERROR";
my @tarballs = glob "$copy/*.tar.gz";
is \@tarballs, ["$copy/Math-RiceMath-OutdoorSound-v0.1.2.tar.gz"], 'release tarball name';

done_testing;

1;
