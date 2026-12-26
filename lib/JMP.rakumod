# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Config;
use JMP::Editor;
use JMP::Finder;
use JMP::Memory;
use JMP::UI;

#| jmp - jump quickly to edit matching files (2016-now, Artistic Licence 2.0).
#| The program as a whole: the Finder finds places, the interface shows
#| them, and the Editor is handed the one the person chooses.
unit class JMP;

has JMP::Config $.config;
has JMP::Editor $.editor;
has JMP::Finder $.finder;
has JMP::Memory $.memory;

has $.command is rw;        # the jmp being run, as it is titled and remembered

#| open the config file in the person's editor
method edit-config {
    $!editor.edit-file($!config.config-file);
}

#| open a file at a line number
method edit-file ($filename, $line-number = 1) {
    my $hit = $!finder.find-line-in-file($filename, $line-number);
    return $!editor.edit($!command, $hit);
}

#| open a file at the first line that holds the search terms
method edit-file-at-matching-line ($filename, $search-terms) {
    my $hit = $!finder.find-matching-line-in-file($filename, $search-terms);
    return $!editor.edit($!command, $hit);
}

#| jmp to: show the files the locate tool finds
method locate-files ($search-terms) {
    self.display-hits($!finder.find-files-on-filesystem($search-terms));
}

#| jmp on: show the lines a command prints
method find-files-in-command-output ($sub-command) {
    self.display-hits($!finder.find-files-in-command-output($sub-command));
}

#| jmp in: show the matching lines in the files searched
method search-in-files ($search-terms) {
    self.display-hits($!finder.find-in-files($search-terms));
}

#| bare jmp: show the places jumped to recently
method recent-jmps ($last-n-entries) {
    self.display-hits($!memory.get-recent-jmps($last-n-entries));
}

#| show hits in the interface, where the person can also ask for more;
#| with nothing to show there is no interface
method display-hits (@hits) {
    return unless @hits.elems;

    JMP::UI.new(
        title    => $!command,
        editor   => $!editor,
        hits     => @hits,
        searcher => -> $terms    { $!finder.find-in-files($terms) },
        outputer => -> $command  { $!finder.find-files-in-command-output($command) },
        locater  => -> $filename { $!finder.find-files-on-filesystem($filename) },
    ).display;
}

submethod TWEAK {
    $!config = JMP::Config.new;
    $!memory = JMP::Memory.new;
    $!editor = JMP::Editor.new(:$!config, :$!memory);
    $!finder = JMP::Finder.new(:$!config);
}
