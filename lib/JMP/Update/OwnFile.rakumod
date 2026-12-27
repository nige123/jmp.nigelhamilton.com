# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Programs;
use JMP::Settings;

#| jmp's own file: whether jmp is running as one, and where it is. Only a
#| file of its own, as Raku++ builds, can be replaced by a newer one.
unit module JMP::Update::OwnFile;

my constant LINUX-OWN-FILE = JMP::Settings::LINUX-OWN-FILE;

#| Is jmp running as a file of its own? Then the program and what runs it
#| are one and the same. From its source a raku runs it, and they differ.
sub runs-as-its-own-file (--> Bool) is export {
    return $*EXECUTABLE.IO.resolve.Str eq $*PROGRAM.IO.resolve.Str;
}

#| Where that file is, behind any link to it; none when it cannot be
#| found. Linux says outright. Elsewhere it is as jmp was called: by its
#| folder, or by its name alone, which the path then finds.
sub own-file is export {
    my $linux-says = LINUX-OWN-FILE.IO;
    return $linux-says.resolve if $linux-says.e;

    my $called = $*EXECUTABLE.Str;
    return $called.IO.resolve if $called.contains('/');

    my $found = program-on-the-path($called);
    return IO::Path without $found;
    return $found.resolve;
}
