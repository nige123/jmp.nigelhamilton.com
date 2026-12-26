# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::UI::Help;

plan 4;

is-deeply JMP::UI::Help.help-lines(<in on to>).Array, [
    'jmp help',
    '',
    'Use arrow keys to move between results and preview, then open what is selected.',
    '',
    'Right / Enter  Open selected result or preview line',
    'Left           Return focus from preview to results',
    'Up / Down      Move selection',
    'PageUp / l     Page through content',
    'i              Search in files (jmp in ...)',
    'o              Jump on files in command output (jmp on ...)',
    't              Locate a file on the filesystem (jmp to ...)',
    'q / x          Quit jmp',
    'h / ?          Show this help',
], 'the help lists every key when every verb is on offer';

my @without-verbs = JMP::UI::Help.help-lines(());
is @without-verbs.elems, 10, 'a verb that is not on offer has no line in the help';
is @without-verbs.grep(/^ <[iot]> \s/).elems, 0, 'and no key is named for it';

is-deeply JMP::UI::Help.welcome-lines.Array, [
    'Press Right Arrow on a result to preview the file here.',
    'Press Right Arrow again in this pane to open the editor.',
    'Press [i] to search in files for keywords.',
    'Press [o] to run a command and jump on its output.',
    'Press [t] to locate a file on the filesystem.',
], 'the preview pane starts with hints';
