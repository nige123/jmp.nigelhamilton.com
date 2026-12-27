# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::UI::Row;

#| The line between the two panes. It names what the preview shows, on the
#| left, and says where the cursor is in it, on the right.
unit module JMP::UI::Divider;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant MARK = JMP::Settings::DIVIDER-MARK;
my constant LEAD = JMP::Settings::DIVIDER-LEAD;

#| the line, as wide as the screen; a name too long for it keeps its end
sub divider-line (Str :$name, Str :$where, Int :$columns --> Str) is export {
    my $right = spaced($where) ~ MARK x LEAD;
    my $room  = $columns - LEAD - $right.chars - 2;
    my $left  = MARK x LEAD ~ spaced(shortened($name, $room));
    my $fill  = max(0, $columns - $left.chars - $right.chars);

    return fit-to($left ~ MARK x $fill ~ $right, $columns);
}

#| words with a space each side, so the line does not touch them
sub spaced (Str $words --> Str) {
    return '' if $words eq '';
    return ' ' ~ $words ~ ' ';
}
