# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::UI::Divider;
use JMP::UI::Hints;
use JMP::UI::Layout;
use JMP::UI::Pane;
use JMP::UI::Preview;
use JMP::UI::Prompt;
use JMP::UI::Row;
use JMP::UI::Title;
use JMP::Welcome::Texticon;

#| What is on show, and how it is drawn: the title bar, the results, the
#| line between the panes, the preview, the status line and the key hints.
#| The interface says which place has the keys and what to remark on; this
#| turns the panes into rows for the terminal.
unit class JMP::UI::Screen;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant GREEN         = JMP::Settings::GREEN;
my constant GREY          = JMP::Settings::GREY;
my constant REVERSE       = JMP::Settings::REVERSE;
my constant UNDERLINE     = JMP::Settings::UNDERLINE;
my constant PLAIN         = JMP::Settings::PLAIN;
my constant REMARK-OPENS  = JMP::Settings::REMARK-OPENS;
my constant REMARK-CLOSES = JMP::Settings::REMARK-CLOSES;

#| the terminal: JMP::Terminal, or a stand-in with the same methods
has $.terminal;

#| is the interface drawn in jmp's green? Where colour is not wanted, in reverse
has Bool $.uses-colour = True;

has JMP::UI::Pane    $.results;     # the hits, a line each
has JMP::UI::Preview $.preview;     # the file behind the chosen one
has JMP::UI::Prompt  $.prompt;      # the line being typed, while one is

#| how the rows are shared out in the terminal as it is now
method layout {
    return JMP::UI::Layout.new(
        rows    => $!terminal.rows,
        columns => $!terminal.columns,
    );
}

#| Draw the whole screen. The place says where the keys are: `results`,
#| `preview`, `help`, or `typing` while a line is typed in the title bar.
method draw (Str :$title, Str :$counter, Str :$place, Str :$remark, :@hints) {
    my $layout  = self.layout;
    my $columns = $layout.columns;

    my @rows = self!title-bar($title, $counter, $columns);
    @rows.append(self!pane-rows($!results, $layout.results-rows, $columns, self!results-cursor-colour($place)));
    @rows.push(divider-line(name => $!preview.name, where => $!preview.where, :$columns));
    @rows.append(self!pane-rows($!preview.pane, $layout.preview-rows, $columns, self!preview-cursor-colour($place)));
    @rows.push(self!status-line($remark, $columns));
    @rows.append(hint-rows(@hints, $columns, keys-drawn-in => self!colour-with-the-keys)) if $layout.hint-rows > 0;

    my ($row, $column) = self!cursor-on-screen($place, $columns);
    $!terminal.show(@rows, $row, $column);
}

# ------------------------------------------------------------- the colours

#| what the interface, and the line the cursor is on where the keys are,
#| is drawn in: jmp's green, or reverse where colour is not wanted
method !colour-with-the-keys (--> Str) {
    return GREEN if $!uses-colour;
    return REVERSE;
}

#| what the cursor's line is drawn in where the keys are not
method !colour-without-the-keys (--> Str) {
    return GREY if $!uses-colour;
    return UNDERLINE;
}

method !results-cursor-colour (Str $place --> Str) {
    return self!colour-with-the-keys if $place eq 'results';
    return self!colour-without-the-keys;
}

#| the preview's cursor is drawn only when something is on show in it
method !preview-cursor-colour (Str $place --> Str) {
    return self!colour-with-the-keys if $place eq 'preview' | 'help';
    return self!colour-without-the-keys if $!preview.shows-something;
    return '';
}

# ---------------------------------------------------------------- the rows

method !title-bar (Str $title, Str $counter, Int $columns --> Str) {
    return title-bar(
        program  => texticon-in-a-row(),
        words    => $title,
        counter  => $counter,
        columns  => $columns,
        drawn-in => self!colour-with-the-keys,
    );
}

#| the rows of a pane: the stretch of its lines on show, with the cursor's
#| line drawn in a colour across the whole width
method !pane-rows (JMP::UI::Pane $pane, Int $rows, Int $columns, Str $cursor-drawn-in) {
    my $first = $pane.first-on-show($rows);
    return (^$rows).map(-> $row { self!pane-row($pane, $first + $row, $columns, $cursor-drawn-in) }).List;
}

method !pane-row (JMP::UI::Pane $pane, Int $line, Int $columns, Str $cursor-drawn-in --> Str) {
    return '' if $line >= $pane.line-count;

    my $row = row-of($pane.lines[$line], $columns);
    return drawn-in($cursor-drawn-in, $row) if $line == $pane.cursor and $cursor-drawn-in ne '';
    return $row.trim-trailing;
}

#| the status line: what jmp last remarked, in the middle
method !status-line (Str $remark, Int $columns --> Str) {
    return '' if $remark eq '';

    my $words  = REMARK-OPENS ~ $remark ~ REMARK-CLOSES;
    my $indent = max(0, ($columns - $words.chars) div 2);
    return ' ' x $indent ~ drawn-in(self!colour-with-the-keys, $words);
}

#| Where the terminal's own cursor goes: at the end of the line being
#| typed in the title bar. Nowhere else: a pane's cursor is its green line.
method !cursor-on-screen (Str $place, Int $columns) {
    return (-1, 0) unless $place eq 'typing';

    my $column = title-words-start(texticon-in-a-row()) + $!prompt.line.chars;
    return (0, min($column, $columns - 1));
}
