# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::UI::Preview;

plan 4;

my $preview = JMP::UI::Preview.new;

is(
    $preview.clamp-line(0, 10),
    1,
    'preview line clamp floors to line 1'
);

is(
    $preview.clamp-line(11, 10),
    10,
    'preview line clamp caps at the last line'
);

is(
    $preview.clamp-line(4, 10),
    4,
    'preview line clamp keeps in-range lines unchanged'
);

is(
    $preview.clamp-line(5, 0),
    1,
    'preview line clamp handles empty files'
);
