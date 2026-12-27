package main;

use 5.020;
use strict;
use warnings;

use Carp    qw(croak);
use English qw( -no_match_vars );
use FindBin qw($Bin);
use Test2::V0;
use lib "$Bin/lib";
use NativeLibrary qw(library_path skip_reason);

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
my @want = split /\n/xms, defined $expected ? $expected : q{};
SKIP: {
    my $library_path = NativeLibrary::library_path();
    skip NativeLibrary::skip_reason(), 2 + @want if !defined $library_path;
    local $ENV{RICEMATH_OUTDOOR_SOUND_LIB} = $library_path;
    open my $process, '-|', $EXECUTABLE_NAME, "-I$Bin/../lib", $script
        or croak "Cannot run the example: $OS_ERROR";
    local $INPUT_RECORD_SEPARATOR = undef;
    my $output = <$process>;
    ok close($process), 'example exits with zero';
    my @got = split /\n/xms, $output;
    is scalar @got, scalar @want, 'output has the documented number of lines';

    for my $index ( 0 .. $#want ) {
        is $got[$index], $want[$index],
            'output line ' . ( $index + 1 ) . " equals the document: $want[$index]";
    }
}

# Given the document, when its perl block is read, then it equals the script.
my ($block) = $document =~ /```perl\n(.*?)```/xms;
is $block, $source, 'perl block equals perl/examples/example.pl';

# Given the module, when its export list is read, then each name has its own section with all fields.
my @fields = ( 'In plain words', 'Call', 'Inputs', 'Result', 'Errors', 'Example', 'Method' );
for my $name ( grep { !/_f32\z/xms } @Math::RiceMath::OutdoorSound::EXPORT_OK ) {
    my ($section) = $document =~ /^\#\#\# [ ] `\Q$name\E`\n(.*?)(?=^\#\#\#? [ ]|\z)/xms;
    ok defined $section, "document has a section for $name" or next;
    for my $label (@fields) {
        like $section, qr/^\*\*\Q$label\E:\*\*/xms, "$name has $label";
    }
    my $table_head = join q{ | }, qw(Name Type Unit Meaning Limits);
    like $section, qr/^\|[ ]\Q$table_head\E[ ]\|$/xms, "$name has an inputs table";
}

# Given the document, when its marker and sections are read, then the page standard holds.
like $document, qr/^<!--[ ]user-page[ ]-->\n\z/xms, 'document ends with the user-page marker';
like $document, qr/^\*\*\[justanyone[.]com\]/xms,   'document has the footer';
for my $heading (
    'Install',      'Quick start', 'Functions',     'Errors',
    'Number types', 'Accuracy',    'Release notes', 'Help',
    'Technical notes'
    )
{
    like $document, qr/^\#\#[ ]\Q$heading\E$/xms, "document has the section $heading";
}
my ($main) = $document =~ /\A(.*?)^\#\#[ ]Technical[ ]notes/xms;
for my $word (
    'Status',  'Why this route', 'Lint and tests', 'PLAN.md',
    'dev-0',   'mutants',        'fixture',        'route O',
    'route X', 'names no overlap'
    )
{
    unlike $main, qr/\Q$word\E/xms, "document has no banned text: $word";
}

done_testing;

1;
