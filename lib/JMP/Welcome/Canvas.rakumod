# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| A canvas the size of the screen: text is put on it at any row and
#| column, in a colour or plain, and it gives back the rows to draw. What
#| falls off its edges is not drawn.
unit class JMP::Welcome::Canvas;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant PLAIN = JMP::Settings::PLAIN;

has Int $.rows;
has Int $.columns;

has @!characters;       # the character in each cell, row by row
has @!hows;             # how each cell is drawn: a colour, or '' for plain

#| every cell starts as a plain space
submethod TWEAK {
    for ^$!rows {
        @!characters.push([' ' xx $!columns]);
        @!hows.push(['' xx $!columns]);
    }
}

#| put text on a row, starting at a column, drawn plain or in a colour
method put (Int $row, Int $column, Str $text, Str $how = '') {
    return unless 0 <= $row < $!rows;

    for $text.comb.kv -> $index, $character {
        my $at = $column + $index;
        next unless 0 <= $at < $!columns;

        @!characters[$row][$at] = $character;
        @!hows[$row][$at]       = $how;
    }
}

#| the rows as the terminal is to draw them, from the top
method drawn {
    return (^$!rows).map({ self!drawn-row($_) }).List;
}

#| one row: the terminal is told how to draw only where that changes
method !drawn-row (Int $row --> Str) {
    my $drawn = '';
    my $how   = '';
    for ^$!columns -> $column {
        my $wanted = @!hows[$row][$column];
        $drawn ~= PLAIN ~ $wanted if $wanted ne $how;
        $drawn ~= @!characters[$row][$column];
        $how    = $wanted;
    }
    return $drawn.trim-trailing;
}
