# Copyright Nige Ltd. Author: Nigel Hamilton.

#| jmp's texticon: its name in letters built of blocks, then an arrow. The
#| dot of the j is the jumper: it hops along the name and comes to rest on
#| the j, and the arrow says where a jmp goes next, into your editor. Each
#| letter is rows of text, all of one height, and a space in a row is a
#| gap that nothing is drawn in. The top row is left for the dot.
unit module JMP::Welcome::Texticon;

my constant LETTER-J = (
    '    ',
    '  ██',
    '  ██',
    '  ██',
    '  ██',
    '▀▀▀▀',
);

my constant LETTER-M = (
    '          ',
    '████▄███▄ ',
    '██  ██  ██',
    '██  ██  ██',
    '██  ██  ██',
    '          ',
);

my constant LETTER-P = (
    '      ',
    '████▄ ',
    '██  ██',
    '██  ██',
    '████▀ ',
    '██    ',
);

my constant THE-ARROW = (
    '    ',
    '█▄  ',
    '███▄',
    '███▀',
    '█▀  ',
    '    ',
);

# the gap before each letter, in columns: the arrow stands a little apart
my constant GAPS-BEFORE = (0, 1, 1, 2);

# the column of each letter the dot lands on: the j's stem, the middle of
# the m, the top of the p, the arrow's tail
my constant LANDS-AT = (2, 4, 2, 0);

# which of them is the arrow, counted from 0
my constant ARROW = 3;

# The dot is two columns wide and half a row high, so it can move by half
# a row: in the top half of a row, or in the bottom half.
my constant DOT-IN-THE-TOP    = '▀▀';
my constant DOT-IN-THE-BOTTOM = '▄▄';

#| The texticon in one row, for the title bar: jmp's name and its arrow.
my constant IN-A-ROW = 'jmp►';

sub texticon-in-a-row (--> Str) is export {
    return IN-A-ROW;
}

#| the letters and the arrow, in the order the dot lands on them
sub texticon-letters is export {
    return (LETTER-J, LETTER-M, LETTER-P, THE-ARROW);
}

#| how many rows high the texticon is, with the row the dot rests in
sub texticon-height (--> Int) is export {
    return LETTER-J.elems;
}

#| how many columns wide it is
sub texticon-width (--> Int) is export {
    my $last = texticon-letters().elems - 1;
    return letter-columns()[$last] + texticon-letters()[$last][0].chars;
}

#| the column each letter starts at, counted from the texticon's left edge
sub letter-columns is export {
    my @columns;
    my $at = 0;
    for texticon-letters().kv -> $index, $letter {
        $at += GAPS-BEFORE[$index];
        @columns.push($at);
        $at += $letter[0].chars;
    }
    return @columns.List;
}

#| the column the dot lands at on each letter, from the texticon's left edge
sub landing-columns is export {
    my @columns = letter-columns();
    return (^@columns.elems).map({ @columns[$_] + LANDS-AT[$_] }).List;
}

#| is this the arrow? It is lit, as the dot is.
sub is-the-arrow (Int $letter --> Bool) is export {
    return $letter == ARROW;
}

#| the dot as it is drawn in the top half of a row, or in the bottom half
sub dot-in-the (Str $half --> Str) is export {
    return DOT-IN-THE-TOP if $half eq 'top';
    return DOT-IN-THE-BOTTOM;
}
