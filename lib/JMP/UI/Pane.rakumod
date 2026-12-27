# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A pane: lines of text, the line the cursor is on, and the stretch of
#| them on show. The cursor's line is always on show: the stretch follows it.
unit class JMP::UI::Pane;

has @.lines;
has Int $.cursor = 0;                   # the line the cursor is on, counted from 0

has Int  $!first          = 0;          # the first line on show
has Bool $!is-to-be-centred = False;    # is the cursor's line to be put in the middle?

#| take new lines in place of the old, with the cursor on one of them. The
#| next time it is shown, that line is in the middle where it can be.
method take (@lines, Int :$cursor = 0) {
    @!lines = @lines;
    $!first = 0;
    self.go-to($cursor);
    $!is-to-be-centred = True;
}

#| Take the same lines as they now are: the cursor stays on its line, as
#| near as it can, and the stretch on show stays where it was.
method take-again (@lines) {
    @!lines = @lines;
    self.go-to($!cursor);
}

method is-empty (--> Bool) {
    return @!lines.elems == 0;
}

method line-count (--> Int) {
    return @!lines.elems;
}

#| the text of the line the cursor is on; '' in a pane with no lines
method line-under-cursor (--> Str) {
    return '' if self.is-empty;
    return @!lines[$!cursor];
}

#| put the cursor on a line: the nearest there is, if there is no such line
method go-to (Int $line) {
    $!cursor = max(0, min($line, @!lines.elems - 1));
}

#| move the cursor so many lines down, or up for a number below 0
method move-by (Int $lines) {
    self.go-to($!cursor + $lines);
}

method go-to-first {
    self.go-to(0);
}

method go-to-last {
    self.go-to(@!lines.elems - 1);
}

#| The first line on show when the pane has so many rows. It moves only as
#| far as it must to keep the cursor's line on show, and never leaves rows
#| empty that lines could fill.
method first-on-show (Int $rows --> Int) {
    $!first = $!cursor - $rows div 2     if $!is-to-be-centred;
    $!first = $!cursor                   if $!cursor < $!first;
    $!first = $!cursor - $rows + 1       if $!cursor >= $!first + $rows;
    $!first = max(0, min($!first, @!lines.elems - $rows));

    $!is-to-be-centred = False;
    return $!first;
}
