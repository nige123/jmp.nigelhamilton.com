# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::File::Hit;
use JMP::UI::Preview;

plan 5;

class FakePane {
    has @.lines;

    method clear                 { @!lines = () }
    method put ($line, *%_)      { @!lines.push($line) }
    method select ($index)       { }
    method select-first          { }
}

my $pane    = FakePane.new;
my $preview = JMP::UI::Preview.new(:$pane);

my $hit = JMP::File::Hit.new(
    relative-path => 't/data/1.txt',
    absolute-path => 't/data/1.txt'.IO.absolute,
    line-number   => 3,
);

$preview.show-hit($hit);
ok $preview.hit.defined, 'a previewed file is the place on show';
is $preview.line-number, 3, 'and the cursor is on its line';
is $preview.hit-under-cursor.line-number, 3, 'which is where the editor would open';

# a result that is not a file takes the file's place: there is nothing to open
$preview.show-nothing;
is-deeply $pane.lines, ['No preview available for this entry.'], 'a result that is not a file says so';
nok $preview.hit.defined, 'and the file shown before it is no longer the place on show';
