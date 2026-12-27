# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::State;
use JMP::Welcome::Player;

#| The welcome, once on a machine. jmp remembers that it has played in a
#| small file under the person's state folder; after that it plays only
#| when asked for.
unit module JMP::Welcome::Once;

#| The first time jmp opens its interface on a machine, play the welcome
#| before it. A window too small to show it as meant gets it another time.
#| True unless jmp was told to stop while it played.
sub welcome-the-first-time ($terminal, Bool :$uses-colour = True --> Bool) is export {
    return True if has-been-welcomed();

    $terminal.open;                                 # an open terminal knows how big it is
    return True unless welcome-fits($terminal);

    remember-the-welcome();
    my $ended-well = play-the-welcome($terminal, :$uses-colour);
    $terminal.redraw-everything;                    # a clean screen for the interface
    return $ended-well;
}

#| has this machine seen the welcome?
sub has-been-welcomed (--> Bool) is export {
    return state-file(JMP::Settings::WELCOMED-FILE).e;
}

#| Remember that the welcome has played. If the file cannot be written,
#| the welcome plays again next time, which does no harm.
sub remember-the-welcome is export {
    my $file = state-file(JMP::Settings::WELCOMED-FILE);
    try $file.parent.mkdir;
    try $file.spurt(DateTime.now.utc.Str ~ "\n");
}
