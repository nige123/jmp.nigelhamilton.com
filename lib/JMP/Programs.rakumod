# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| The other programs jmp runs: where one is along the path, and what one
#| said and how it ended when it is run for its answer.
unit module JMP::Programs;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PATH-SEPARATOR as a call when an operator follows it.
my constant PATH-SEPARATOR = JMP::Settings::PATH-SEPARATOR;
my constant NOT-RUN        = JMP::Settings::NOT-RUN;

#| where a program named alone is along the path, as a shell would find
#| it; none when it is not there
sub program-on-the-path (Str $name) is export {
    my $found = folders-on-the-path().map({ .add($name) }).first({ is-a-program($_) });
    return IO::Path without $found;
    return $found;
}

#| is this a file that can be run?
sub is-a-program (IO::Path $file --> Bool) is export {
    return False unless $file.f;        # asking a file that is not there whether it runs is a failure
    return $file.x;
}

#| Run a program for its answer: how it ended, and what it said on its
#| standard output. What it said on standard error is not shown. A program
#| that is not there to run ends with NOT-RUN and says nothing.
sub answer-of (*@command) is export {
    my $ran = try run |@command, :out, :err;
    return (NOT-RUN, '') without $ran;

    my $said = $ran.out.slurp(:close);
    $ran.err.slurp(:close);
    return ($ran.exitcode, $said);
}

#| the folders a command is looked for in
sub folders-on-the-path {
    my @folders = (%*ENV<PATH> // '').split(PATH-SEPARATOR).grep({ $_ ne '' });
    return @folders.map({ .IO }).List;
}
