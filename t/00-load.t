# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use Test;

plan 22;

use-ok('JMP');
# Raku++ runs an imported MAIN inside use-ok's EVAL, which would start the UI
if $*RAKU.compiler.name eq 'Raku++' {
    skip 'Raku++ runs an imported MAIN inside use-ok', 1;
}
else {
    use-ok('JMP::CLI');
}
use-ok('JMP::Config');
use-ok('JMP::Editor');
use-ok('JMP::Finder');
use-ok('JMP::File::Hit');
use-ok('JMP::File::HitLater');
use-ok('JMP::Memory');
use-ok('JMP::Memory::Hit');
use-ok('JMP::Memory::Command');
use-ok('JMP::Template');
use-ok('JMP::UI');
use-ok('JMP::UI::Footer');
use-ok('JMP::UI::Help');
use-ok('JMP::UI::Layout');
use-ok('JMP::UI::Preview');
use-ok('JMP::UI::Prompt');
use-ok('JMP::UI::Screen');
use-ok('JMP::Config::Defaults');
use-ok('JMP::Settings');
use-ok('JMP::Words');
use-ok('JMP::Words::English');

