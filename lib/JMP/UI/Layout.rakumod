# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| How the terminal's rows are shared out, from the top: the title bar, the
#| results, the line between the panes, the preview, the status line, then
#| two rows of key hints. Every row keeps its place whatever is on show:
#| nothing moves up or down. A short terminal drops the hints and keeps
#| the panes.
unit class JMP::UI::Layout;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant TITLE-ROWS             = JMP::Settings::TITLE-ROWS;
my constant DIVIDER-ROWS           = JMP::Settings::DIVIDER-ROWS;
my constant STATUS-ROWS            = JMP::Settings::STATUS-ROWS;
my constant HINT-ROWS              = JMP::Settings::HINT-ROWS;
my constant FEWEST-ROWS-WITH-HINTS = JMP::Settings::FEWEST-ROWS-WITH-HINTS;
my constant RESULTS-SHARE          = JMP::Settings::RESULTS-SHARE;

has Int $.rows;
has Int $.columns;

#| the rows of key hints: none when the terminal is short
method hint-rows (--> Int) {
    return 0 if $!rows < FEWEST-ROWS-WITH-HINTS;
    return HINT-ROWS;
}

#| the rows the two panes share: always at least one each
method !rows-to-share (--> Int) {
    my $taken = TITLE-ROWS + DIVIDER-ROWS + STATUS-ROWS + self.hint-rows;
    return max(2, $!rows - $taken);
}

#| the rows of the results pane: its share of the terminal, leaving the
#| preview at least a row
method results-rows (--> Int) {
    my $share = $!rows * RESULTS-SHARE div 100;
    return max(1, min($share, self!rows-to-share - 1));
}

#| the rows of the preview pane: what the results leave
method preview-rows (--> Int) {
    return self!rows-to-share - self.results-rows;
}

#| the row of the status line, where jmp remarks on what happened
method status-row (--> Int) {
    return TITLE-ROWS + self.results-rows + DIVIDER-ROWS + self.preview-rows;
}
