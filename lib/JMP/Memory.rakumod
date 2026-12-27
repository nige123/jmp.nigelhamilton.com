# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::JSON;
use JMP::Memory::Command;
use JMP::Memory::Hit;
use JMP::Settings;

#| Remembers every jmp in a file in the person's home: the command that led
#| there and the place chosen, most recent first.
unit class JMP::Memory;

has $.max-entries = JMP::Settings::HISTORY-CAP;
has $!file;
has @!latest-jmps;

#| the most recent entries, each as the kind of thing it remembers
method get-recent-jmps ($last-n-jmps) {
    return @!latest-jmps.head($last-n-jmps).map({ self!entry-from($_) }).Array;
}

#| a remembered command or a remembered place, from its record in the file
method !entry-from (%record) {
    return JMP::Memory::Command.new(|%record) if %record<jmp-command>:exists;
    return JMP::Memory::Hit.new(|%record);
}

#| remember a jmp as two entries: the command that led there, then the place chosen
method save ($jmp-command, $hit) {
    my %command = %(
        current-directory => $*CWD.path,
        jmp-command       => $jmp-command,
    );

    my %place = %(
        line-number   => $hit.line-number,
        relative-path => $hit.relative-path,
        absolute-path => $hit.absolute-path,
        matching-text => $hit.matching-text,
    );

    @!latest-jmps.unshift(%place);
    @!latest-jmps.unshift(%command);
    self!forget-the-oldest;

    $!file.IO.spurt(as-json(@!latest-jmps));
}

#| keep only as many entries as the history holds
method !forget-the-oldest {
    my @everything = @!latest-jmps;     # a copy, so the list is not cut while it is read
    @!latest-jmps  = @everything.head($!max-entries);
}

submethod TWEAK {
    $!file = $*HOME.add(JMP::Settings::HISTORY-FILE-NAME).path;
    return unless $!file.IO.e;

    my $history = parse-json($!file.IO.slurp);
    return self!set-aside-what-cannot-be-read unless $history ~~ Positional;

    @!latest-jmps = $history.List;
}

#| A history file that is not a list of jmps is kept under another name,
#| never thrown away, and jmp starts a new one.
method !set-aside-what-cannot-be-read {
    $!file.IO.rename($!file ~ JMP::Settings::UNREADABLE-SUFFIX);
}
