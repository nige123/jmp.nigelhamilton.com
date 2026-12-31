# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Config;
use JMP::Editor;
use JMP::Finder;
use JMP::Memory;
use JMP::Terminal;
use JMP::UI;
use JMP::UI::Log;
use JMP::Welcome::Once;

#| jmp - find it, jump to it, edit it, with the tools you already use
#| (2016-now, Artistic Licence 2.0). jmp is a meta-tool: the searching and
#| the editing are done by the person's own tools, and jmp joins them up.
#| The program as a whole: the Finder finds places, the interface shows
#| them, and the Editor is handed the one the person chooses.
unit class JMP;

# a whole number, as a line number is typed
my constant WHOLE-NUMBER = /^ <[+-]>? \d+ $/;

has JMP::Config $.config;
has JMP::Editor $.editor;
has JMP::Finder $.finder;
has JMP::Memory $.memory;

has $.command is rw;        # the jmp being run, as it is titled and remembered

#| the terminal the interface is shown on: JMP::Terminal, or a stand-in
#| with the same methods
has $.terminal = JMP::Terminal.new;

#| open the config file in the person's editor; True when the editor opened
method edit-config (--> Bool) {
    return $!editor.edit-file($!config.config-file);
}

#| open a file at a line number; True when the editor opened
method edit-file ($filename, $line-number = 1 --> Bool) {
    my $hit = $!finder.find-line-in-file($filename, $line-number);
    return $!editor.edit($!command, $hit);
}

#| `jmp edit <file>` and what follows it: nothing, a line number, or
#| words to find the line by
method edit-file-as-asked ($filename, @after --> Bool) {
    return self.edit-file($filename, 1) unless @after.elems;
    return self.edit-file($filename, +@after[0]) if @after.elems == 1 and @after[0] ~~ WHOLE-NUMBER;
    return self.edit-file-at-matching-line($filename, @after.join(' '));
}

#| open a file at the first line that holds the search terms
method edit-file-at-matching-line ($filename, $search-terms --> Bool) {
    my $hit = $!finder.find-matching-line-in-file($filename, $search-terms);
    return $!editor.edit($!command, $hit);
}

#| jmp to: show the files the locate tool finds
method locate-files ($search-terms) {
    self!show(verb => 'to', text => $search-terms);
}

#| jmp on: show the lines a command prints
method find-files-in-command-output ($sub-command) {
    self!show(verb => 'on', text => $sub-command);
}

#| jmp in: show the matching lines in the files searched
method search-in-files ($search-terms) {
    self!show(verb => 'in', text => $search-terms);
}

#| bare jmp: show the places jumped to recently
method recent-jmps ($last-n-entries) {
    self!show(hits => $!memory.get-recent-jmps($last-n-entries));
}

#| Show some hits, or what a verb finds for some words. A person at a
#| terminal gets the interface, where they can choose one and ask for
#| more. Anything else that reads jmp's output gets the hits as lines.
method !show (:@hits, Str :$verb = '', Str :$text = '') {
    return self!print(self!hits-for(@hits, $verb, $text)) unless $!terminal.is-a-terminal;

    my $uses-colour = colour-is-wanted();
    self!stop-at-once unless welcome-the-first-time($!terminal, :$uses-colour);

    JMP::UI.new(
        title       => $!command,
        editor      => $!editor,
        hits        => @hits,
        searcher    => -> $terms    { $!finder.find-in-files($terms) },
        outputer    => -> $command  { $!finder.find-files-in-command-output($command) },
        locater     => -> $filename { $!finder.find-files-on-filesystem($filename) },
        terminal    => $!terminal,
        uses-colour => $uses-colour,
        log         => JMP::UI::Log.for-this-machine,
        verb-to-run => $verb,
        text-to-run => $text,
    ).run;
}

#| the hits to show when there is no interface to find them from
method !hits-for (@hits, Str $verb, Str $text) {
    given $verb {
        when 'in' { return $!finder.find-in-files($text) }
        when 'on' { return $!finder.find-files-in-command-output($text) }
        when 'to' { return $!finder.find-files-on-filesystem($text) }
    }
    return @hits;
}

#| the hits as plain lines, as the results pane would list them
method !print (@hits) {
    .render.say for @hits;
}

#| jmp was told to stop before its interface opened: give the terminal back and go
method !stop-at-once {
    $!terminal.close;
    exit 1;
}

#| Colour is wanted unless NO_COLOR is set to something: the way a person
#| tells every program at once that they want none.
sub colour-is-wanted (--> Bool) {
    return (%*ENV<NO_COLOR> // '') eq '';
}

submethod TWEAK {
    $!config = JMP::Config.new;
    $!memory = JMP::Memory.new;
    $!editor = JMP::Editor.new(:$!config, :$!memory);
    $!finder = JMP::Finder.new(:$!config);
}
