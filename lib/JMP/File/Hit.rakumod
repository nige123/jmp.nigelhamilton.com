# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| A place to jump to: a file, a line in it, and the text that matched there.
unit class JMP::File::Hit;

has $.matching-text is rw = '';     # the line of text that matched
has $.relative-path is rw;
has $.absolute-path is rw;
has $.line-number   is rw = 1;

#| how the hit reads in the results pane: its file on a line of its own, or
#| a matching line set in under it
method render {
    return $!relative-path unless $!matching-text.chars;
    return '    (' ~ $!line-number ~ ') ' ~ $!matching-text;
}

#| is there a file to open? Only a plain file that is there counts.
method file-exists {
    return False unless $!absolute-path;
    return False unless $!absolute-path.IO.e;
    return $!absolute-path.IO.f;
}

submethod TWEAK {
    # a tab would put the results pane's columns out, so it is shown as spaces
    $!matching-text = $!matching-text.subst("\t", ' ' x JMP::Settings::TAB-WIDTH, :g);
}
