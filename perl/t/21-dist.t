package main;

use 5.020;
use strict;
use warnings;

use Carp       qw(croak);
use English    qw( -no_match_vars );
use Cwd        qw(getcwd);
use File::Copy qw(copy);
use File::Find qw(find);
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use FindBin    qw($Bin);
use Test2::V0;

use IPC::Open3 qw(open3);
use Symbol     qw(gensym);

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
for my $step ( [ $EXECUTABLE_NAME, 'Makefile.PL' ], [ 'make', 'distcheck' ], [ 'make', 'dist' ] ) {
    my $result = run_in( $copy, @{$step} );
    is $result->[0], 0, "@{$step} works" or diag $result->[1];
}
chdir $start or croak "Cannot return: $OS_ERROR";
my @tarballs = glob "$copy/*.tar.gz";
is scalar @tarballs, 1, 'make dist made one tarball';

done_testing;

1;
