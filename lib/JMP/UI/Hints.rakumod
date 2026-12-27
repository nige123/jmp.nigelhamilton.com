# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| The key hints at the foot of the screen: two rows of "i In files". This
#| is the one place the keys are taught. A hint is a pair, the key's label
#| and a word or two for what it does. They are laid out in columns, two
#| hints to a column, and as many columns as fit. A column is as wide in
#| one place as in the next, so a hint both places share stays where it was.
unit module JMP::UI::Hints;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant NARROWEST-HINT = JMP::Settings::NARROWEST-HINT;
my constant USUAL-COLUMNS  = JMP::Settings::USUAL-HINT-COLUMNS;
my constant REVERSE        = JMP::Settings::REVERSE;
my constant PLAIN          = JMP::Settings::PLAIN;

#| the two rows of hints, for a screen so many columns wide
sub hint-rows (@hints, Int $columns, Str :$keys-drawn-in = REVERSE) is export {
    my $pairs-of-hints = (@hints.elems + 1) div 2;
    my $room           = max(1, $columns div NARROWEST-HINT);
    my $shown          = min($pairs-of-hints, $room);
    my $width          = $columns div max($shown, min($room, USUAL-COLUMNS));

    return (0, 1).map(-> $row {
        (^$shown).map(-> $column { hint-cell(@hints[$column * 2 + $row], $width, $keys-drawn-in) }).join.trim-trailing
    }).List;
}

#| one hint, cut or filled out to its width; a gap where there is no hint
sub hint-cell ($hint, Int $width, Str $key-drawn-in --> Str) {
    return ' ' x $width without $hint;

    my $label = $hint.key.substr(0, $width);
    my $words = (' ' ~ $hint.value ~ ' ' x $width).substr(0, $width - $label.chars);
    return $key-drawn-in ~ $label ~ PLAIN ~ $words;
}
