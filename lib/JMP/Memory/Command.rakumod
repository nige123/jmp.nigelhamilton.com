# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A remembered command: the jmp that was run, and the directory it was run in.
unit class JMP::Memory::Command;

has $.current-directory is rw;      # where the person was when they ran it
has $.jmp-command       is rw;      # the jmp that led to the hit remembered after it

method render {
    return $!current-directory ~ '> ' ~ $!jmp-command;
}

#| run the command again, from where it was first run
method execute {
    chdir($!current-directory);
    shell $!jmp-command;
}
