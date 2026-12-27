# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::State;

#| The log of a sitting at the interface: each key with where it went, and
#| what the screen showed when that changed. It is what to read first when
#| jmp did something a person did not expect. What is typed is never
#| written down, only that something was: a line being typed is where a
#| password in a command would be.
unit class JMP::UI::Log;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant LOG-FILE      = JMP::Settings::LOG-FILE;
my constant LOG-CAP-BYTES = JMP::Settings::LOG-CAP-BYTES;

has $.file;                     # where the log is kept; with none, nothing is logged
has Str $!last-shown = '';

#| The log for this machine, in jmp's state folder. JMP_LOG set to 0, no
#| or off turns it off.
method for-this-machine {
    my $wanted = (%*ENV<JMP_LOG> // '').lc;
    return self.new if $wanted eq '0' | 'no' | 'off';
    return self.new(file => state-file(LOG-FILE));
}

#| write a line down, with the time. A log that cannot be written is no
#| reason to stop: jmp carries on without it.
method note (Str $words) {
    return without $!file;

    try {
        $!file.parent.mkdir;
        self!start-again-if-too-big;
        $!file.spurt(DateTime.now.utc.truncated-to('second').Str ~ ' ' ~ $words ~ "\n", :append);
    }
}

#| a key, the place it was pressed in, and the deed it did
method key (Str $key, Str $place, Str $deed) {
    self.note("key $key place=$place deed=" ~ ($deed eq '' ?? 'none' !! $deed));
}

#| what the screen shows, written down only when it has changed
method shows (Str $state) {
    return if $state eq $!last-shown;

    $!last-shown = $state;
    self.note("shows $state");
}

method !start-again-if-too-big {
    return unless $!file.e;
    return if $!file.s <= LOG-CAP-BYTES;
    $!file.spurt('');
}
