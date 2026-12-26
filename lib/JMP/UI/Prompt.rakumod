# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::Words;

#| The line being typed in the title: `jmp in`, `jmp on` or `jmp to`, what
#| has been typed after it, and a cursor.
unit class JMP::UI::Prompt;

has Str $.verb = '';        # in, on or to while a line is being typed; empty otherwise
has Str $.text = '';        # what has been typed so far

#| is a line being typed?
method is-open {
    return $!verb ne '';
}

#| start a new line for a verb
method open (Str $verb) {
    $!verb = $verb;
    $!text = '';
}

#| stop typing, and forget what was typed
method close {
    $!verb = '';
    $!text = '';
}

#| add a character to the line
method type (Str $character) {
    $!text ~= $character;
}

#| take the last character off the line
method rub-out {
    $!text = $!text.chop;
}

#| the line as the title shows it
method line {
    return phrase('command.' ~ $!verb, text => $!text) ~ JMP::Settings::PROMPT-CURSOR;
}
