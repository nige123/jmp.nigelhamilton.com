# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::Hit;
use JMP::Settings;
use JMP::UI::Pane;
use JMP::Version;
use JMP::Words;

#| The preview: the file behind the chosen result, with the cursor on the
#| line it will open at. The help is shown here too, in place of a file.
unit class JMP::UI::Preview;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant MATCHING-TEXT-CAP = JMP::Settings::MATCHING-TEXT-CAP;

has JMP::UI::Pane $.pane = JMP::UI::Pane.new;

has $.hit;                      # the place on show, when a file is
has Str $.name = '';            # what is on show, as the line above the pane names it

#| is a file on show, that the editor could open?
method shows-a-file (--> Bool) {
    return $!hit.defined;
}

#| is anything on show: a file, or the help?
method shows-something (--> Bool) {
    return $!name ne '';
}

#| show a hit's file, with the cursor on the hit's line
method show-hit ($hit) {
    $!hit  = $hit;
    $!name = $hit.relative-path;
    $!pane.take(lines-of($hit), cursor => $hit.line-number.Int - 1);
}

#| Show the file again as it now is: the editor may have changed it. The
#| cursor stays on its line and the view stays where it was, so what the
#| person comes back to is what they left.
method read-again {
    return unless self.shows-a-file;
    return self.show-nothing unless $!hit.file-exists;
    $!pane.take-again(lines-of($!hit));
}

#| show the help in place of a file
method show-help (@lines) {
    $!hit  = Nil;
    $!name = phrase('preview.help', version => JMP::Version::VERSION);
    $!pane.take(@lines);
}

#| show nothing: there is no file to open
method show-nothing {
    $!hit  = Nil;
    $!name = '';
    $!pane.take(());
}

#| the line of the file the cursor is on, counted from 1
method line-number (--> Int) {
    return $!pane.cursor + 1;
}

#| where the cursor is in the file, in words; nothing to say without a file
method where (--> Str) {
    return '' unless self.shows-a-file;
    return phrase('preview.where', line => self.line-number, lines => $!pane.line-count);
}

#| the place the cursor is on, as a hit the editor can open and the
#| history can remember: the file, the line, and what the line says
method hit-under-cursor {
    return JMP::File::Hit.new(
        relative-path => $!hit.relative-path,
        absolute-path => $!hit.absolute-path,
        line-number   => self.line-number,
        matching-text => $!pane.line-under-cursor.trim.substr(0, MATCHING-TEXT-CAP),
    );
}

#| the lines of a hit's file, read whole, so that the file is closed again
#| before anything is drawn; an empty file previews as one empty line
sub lines-of ($hit) {
    my @lines = $hit.absolute-path.IO.slurp(:enc('utf8-c8')).lines;
    return ('',) unless @lines.elems;
    return @lines;
}
