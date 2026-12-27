# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Words;

#| The line being typed in the title bar: `jmp in`, `jmp on` or `jmp to`,
#| and what has been typed after it.
unit class JMP::UI::Prompt;

has Str $.verb = '';        # in, on or to while a line is being typed; empty otherwise
has Str $.text = '';        # what has been typed so far

#| is a line being typed?
method is-open (--> Bool) {
    return $!verb ne '';
}

#| start a line for a verb: empty, or with some words already in it
method open (Str $verb, Str $text = '') {
    $!verb = $verb;
    $!text = $text;
}

#| stop typing, and forget what was typed
method close {
    $!verb = '';
    $!text = '';
}

#| add what was typed, or pasted, to the line
method type (Str $typed) {
    $!text ~= $typed;
}

#| take the last character off the line
method rub-out {
    $!text = $!text.chop;
}

#| the line as the title bar shows it; the cursor stands at its end
method line (--> Str) {
    return phrase('command.' ~ $!verb, text => $!text);
}
