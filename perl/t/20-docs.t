package main;

use 5.020;
use strict;
use warnings;

use Carp    qw(croak);
use English qw( -no_match_vars );
use FindBin qw($Bin);
use Test2::V0;

use Math::RiceMath::OutdoorSound ();

plan skip_all => 'repository checkout required' if !-e "$Bin/../../.git";

sub read_text {
    my ($path) = @_;
    open my $handle, '<', $path or croak "Cannot open $path: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $text = <$handle>;
    close $handle or croak "Cannot close $path: $OS_ERROR";
    return $text;
}

my $script   = "$Bin/../examples/example.pl";
my $document = read_text("$Bin/../../docs/perl.md");
my $source   = read_text($script);

# Given the document, when its marker is read, then a text block follows it.
my $marker = "<!-- expected output of perl/examples/example.pl -->\n\n```text\n";
my $at     = index $document, $marker;
my $expected;
if ( $at >= 0 ) {
    my $from = $at + length $marker;
    $expected = substr $document, $from, index( $document, '```', $from ) - $from;
}
ok defined $expected, 'expected output block found after the marker';

# Given the example, when run, then its output equals the document block line by line.
open my $process, '-|', $EXECUTABLE_NAME, "-I$Bin/../lib", $script
    or croak "Cannot run the example: $OS_ERROR";
local $INPUT_RECORD_SEPARATOR = undef;
my $output = <$process>;
ok close($process), 'example exits with zero';
my @got  = split /\n/xms, $output;
my @want = split /\n/xms, defined $expected ? $expected : q{};
is scalar @got, scalar @want, 'output has the documented number of lines';

for my $index ( 0 .. $#want ) {
    is $got[$index], $want[$index],
        'output line ' . ( $index + 1 ) . " equals the document: $want[$index]";
}

# Given the document, when its perl block is read, then it equals the script.
my ($block) = $document =~ /```perl\n(.*?)```/xms;
is $block, $source, 'perl block equals perl/examples/example.pl';

# Given the module, when its export list is read, then the document names every name.
for my $name (@Math::RiceMath::OutdoorSound::EXPORT_OK) {
    next if $name =~ /_f32\z/xms;
    like $document, qr/`\Q$name\E`/xms, "document names $name";
}

done_testing;

1;
