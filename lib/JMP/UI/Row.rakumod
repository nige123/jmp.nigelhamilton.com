# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| A row of the screen: a line of a file or of a command's output made
#| safe to show, and fitted to the width it has.
unit module JMP::UI::Row;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant TAB-WIDTH    = JMP::Settings::TAB-WIDTH;
my constant CONTROL-MARK = JMP::Settings::CONTROL-MARK;
my constant CUT-SHORT    = JMP::Settings::CUT-SHORT;
my constant PLAIN        = JMP::Settings::PLAIN;

# a character that would move the cursor or change a colour if it reached
# the terminal: every control character but a tab, which becomes spaces
my constant CONTROL = / <[\x[00]..\x[08] \x[0a]..\x[1f] \x[7f]..\x[9f]]> /;

#| A line as a row exactly so many columns wide. Its tabs run to their
#| stops, and a control character is shown as a mark, so nothing a file or
#| a command says can draw on the screen itself.
sub row-of (Str $line, Int $columns --> Str) is export {
    my $start = $line.substr(0, $columns);          # a tab only makes it longer: the rest is never on show
    return fit-to(without-controls(with-tabs-run-out($start)), $columns);
}

#| a row drawn in a colour, or plain when it has none
sub drawn-in (Str $how, Str $row --> Str) is export {
    return $row if $how eq '';
    return $how ~ $row ~ PLAIN;
}

#| exactly so many columns: cut short, or filled out with spaces
sub fit-to (Str $text, Int $columns --> Str) is export {
    my $cut = $text.substr(0, max(0, $columns));
    return $cut ~ ' ' x ($columns - $cut.chars);
}

#| a name too long for its room keeps its end, where a file's own name is
sub shortened (Str $name, Int $room --> Str) is export {
    return $name if $name.chars <= $room;
    return '' if $room <= CUT-SHORT.chars;          # no room for the mark and any of the name

    my $kept = $room - CUT-SHORT.chars;
    return CUT-SHORT ~ $name.substr($name.chars - $kept);
}

#| each tab run out with spaces to the next stop
sub with-tabs-run-out (Str $text --> Str) {
    return $text unless $text.contains("\t");

    my $run-out = '';
    for $text.split("\t").kv -> $index, $stretch {
        $run-out ~= ' ' x (TAB-WIDTH - $run-out.chars % TAB-WIDTH) if $index > 0;
        $run-out ~= $stretch;
    }
    return $run-out;
}

sub without-controls (Str $text --> Str) {
    return $text.subst(CONTROL, CONTROL-MARK, :g);
}
