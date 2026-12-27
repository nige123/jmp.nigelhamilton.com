# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| Where jmp keeps what it remembers about a machine, as distinct from the
#| person's own config and history in their home: that the welcome has
#| played, and the log.
unit module JMP::State;

#| a file of jmp's state, by name: under $XDG_STATE_HOME, or ~/.local/state
#| where that is not set
sub state-file (Str $name --> IO::Path) is export {
    return state-folder().add(JMP::Settings::STATE-FOLDER).add($name);
}

sub state-folder (--> IO::Path) {
    my $named = %*ENV<XDG_STATE_HOME> // '';
    return $named.IO if $named ne '';
    return $*HOME.add('.local').add('state');
}
