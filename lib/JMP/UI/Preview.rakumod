# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::Hit;
use JMP::Settings;
use JMP::Words;

#| The preview pane: the file behind the chosen result, around the line it
#| will open at. Only a window of a long file is loaded.
unit class JMP::UI::Preview;

has $.pane;                         # the Terminal::UI pane it draws in
has $.hit is rw;                    # the place on show, when a file is
has Int $.line-number is rw = 1;    # the line of the file the cursor is on

#| a line number brought inside the file: no lower than 1, no higher than its last line
method clamp-line (Int $requested-line, Int $last-line) {
    return 1 if $last-line < 1;
    return max(1, min($requested-line, $last-line));
}

#| the first and last lines to load from a file of this many lines, so the
#| target line sits in the middle of the window where it can
method window (Int $last-line, Int $target-line, Int $window-size = JMP::Settings::PREVIEW-WINDOW) {
    return (1, 1) if $last-line < 1;

    my $size = max(1, $window-size);
    return (1, $last-line) if $last-line <= $size;

    # half a window above the target, then slid back inside the file
    my $first = self.clamp-line($target-line, $last-line) - $size div 2;
    $first = 1                      if $first < 1;
    $first = $last-line - $size + 1 if $first + $size - 1 > $last-line;

    return ($first, $first + $size - 1);
}

#| where the cursor is in the pane, counted from 0
method cursor-index {
    return $!pane.current-line-index // 0;
}

#| how many lines the pane holds
method line-count {
    return $!pane.lines.elems;
}

#| the place the cursor is on, as a hit the editor can open
method hit-under-cursor {
    return JMP::File::Hit.new(
        relative-path => $!hit.relative-path,
        absolute-path => $!hit.absolute-path,
        line-number   => $!line-number // $!hit.line-number // 1,
    );
}

#| show a hit's file, with the cursor on the hit's line
method show-hit ($hit) {
    $!pane.clear;
    $!hit = $hit;

    # read whole, so the file is closed again before anything is drawn
    my @lines = $hit.absolute-path.IO.slurp(:enc('utf8-c8')).lines;
    return self!show-an-empty-file unless @lines.elems;

    my $target         = self.clamp-line($hit.line-number.Int, @lines.elems);
    my ($first, $last) = self.window(@lines.elems, $target);

    self!put-lines(@lines, $first, $last);
    $!pane.select($target - $first);
    $!line-number = $target;
}

#| put a window of a file's lines in the pane, as they are, without line numbers
method !put-lines (@lines, Int $first, Int $last) {
    for $first .. $last -> $line-number {
        my %meta = line-number => $line-number;

        # :!scroll-ok adds the line without scrolling the pane, so a window
        # costs one redraw when its line is selected, not one scroll a line
        # (which showed as the preview crawling to its line)
        $!pane.put(@lines[$line-number - 1], :%meta, :!scroll-ok);
    }
}

#| an empty file previews as one empty line
method !show-an-empty-file {
    $!pane.put('', meta => { line-number => 1 });
    $!pane.select-first;
    $!line-number = 1;
}

#| say there is nothing to preview for a result that is not a file. The
#| file shown before is forgotten, so choosing this line opens nothing.
method show-nothing {
    $!hit = Nil;
    $!pane.clear;
    $!pane.put(phrase('preview.none'));
    $!pane.select-first;
}

#| show the hints the pane starts with
method show-welcome (@lines) {
    $!pane.put($_) for @lines;
}

#| show the help in place of a file
method show-help (@lines) {
    $!hit = Nil;
    $!pane.clear;
    $!pane.put($_, wrap => 'word') for @lines;
    $!pane.select-first;
}
