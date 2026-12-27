# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::UI::Row;

#| The title bar: jmp's texticon on the left, then the jmp on show (or the
#| one being typed), and where the cursor is among the results on the right.
unit module JMP::UI::Title;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant MARGIN = JMP::Settings::TITLE-MARGIN;

#| The title bar, as wide as the screen. The counter keeps its room on the
#| right, and the words are cut short before it is.
sub title-bar (Str :$program, Str :$words, Str :$counter, Int :$columns, Str :$drawn-in --> Str) is export {
    my $right = $counter ~ MARGIN;
    my $room  = $columns - $right.chars - 1;
    return drawn-in($drawn-in, fit-to(start-of-title($program) ~ $words, $columns)) if $room < 1;

    my $left = fit-to(start-of-title($program) ~ $words, $room);
    return drawn-in($drawn-in, $left ~ ' ' ~ $right);
}

#| the column the words start at: where a line being typed begins
sub title-words-start (Str $program --> Int) is export {
    return start-of-title($program).chars;
}

sub start-of-title (Str $program --> Str) {
    return MARGIN ~ $program ~ MARGIN;
}
