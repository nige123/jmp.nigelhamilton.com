# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Words;

#| Which key does what, in each place the keys can be: the results, the
#| preview, the help, and a line being typed. Up and Down move within a
#| pane; Right and Enter go in; Left and Esc go back one level, and Esc
#| from the results, the first level, leaves jmp. A deed is the name of a
#| method of the interface.
unit module JMP::UI::Keymap;

# the keys that move the cursor in the pane that has them
my constant MOVING = %(
    'up'        => 'move-up',
    'down'      => 'move-down',
    'page-up'   => 'page-up',
    'page-down' => 'page-down',
    'l'         => 'page-down',
    'home'      => 'go-to-first',
    'end'       => 'go-to-last',
);

# the keys that ask for something from any pane
my constant ASKING = %(
    'i'      => 'ask-in',
    'o'      => 'ask-on',
    't'      => 'ask-to',
    'h'      => 'show-help',
    '?'      => 'show-help',
    'q'      => 'leave',
    'Q'      => 'leave',
    'x'      => 'leave',
    'X'      => 'leave',
    'ctrl-c' => 'leave',
    'ctrl-l' => 'redraw',
);

# the keys that go in and go back: these are what differ from place to place
my constant IN-THE-RESULTS = %(
    'right'  => 'go-in',
    'enter'  => 'go-in',
    'escape' => 'leave',
);

my constant IN-THE-PREVIEW = %(
    'right'  => 'go-in',
    'enter'  => 'go-in',
    'left'   => 'go-back',
    'escape' => 'go-back',
);

my constant IN-THE-HELP = %(
    'left'   => 'go-back',
    'escape' => 'go-back',
);

# while a line is typed every other key is a character of it
my constant WHILE-TYPING = %(
    'enter'     => 'run-what-was-typed',
    'escape'    => 'stop-typing',
    'backspace' => 'rub-out',
    'ctrl-c'    => 'stop-typing',
);

# the hints shown in each place, two to a column, in this order. A hint is
# named for its deed, and one deed has another name where it does another
# thing: Right previews from the results and edits from the preview.
# The first hints are the ones a narrow screen keeps: how to move, go in,
# go back and leave.
my constant HINTS-IN-THE-RESULTS = <move preview show-help leave ask-in ask-on ask-to>;
my constant HINTS-IN-THE-PREVIEW = <move edit go-back leave ask-in ask-on ask-to show-help>;
my constant HINTS-IN-THE-HELP    = <move go-back leave>;

#| the deed a key does in a place; '' for a key that does nothing there
sub deed-for (Str $place, Str $key --> Str) is export {
    my %here = keys-in($place);
    return %here{$key} if %here{$key}:exists;
    return '' if $place eq 'typing';
    return MOVING{$key} // ASKING{$key} // '';
}

#| The hints for a place, as pairs of a key's label and its words. A verb
#| that is not on offer has no hint; while a line is typed, Enter is
#| hinted by what it will do for the verb.
sub hints-for (Str $place, @verbs, Str :$typing = '') is export {
    my @names = hint-names-in($place, $typing).grep({ is-on-offer($_, @verbs) });
    return @names.map({ hint($_) }).List;
}

#| one hint: the key's label and its words
sub hint (Str $name) is export {
    return phrase('key.' ~ $name) => phrase('hint.' ~ $name);
}

sub keys-in (Str $place) {
    given $place {
        when 'results' { return IN-THE-RESULTS }
        when 'preview' { return IN-THE-PREVIEW }
        when 'help'    { return IN-THE-HELP    }
        default        { return WHILE-TYPING   }
    }
}

sub hint-names-in (Str $place, Str $typing) {
    given $place {
        when 'results' { return HINTS-IN-THE-RESULTS }
        when 'preview' { return HINTS-IN-THE-PREVIEW }
        when 'help'    { return HINTS-IN-THE-HELP    }
        default        { return ('run-' ~ $typing, 'stop-typing') }
    }
}

#| a hint that asks for a verb is shown only where that verb is on offer
sub is-on-offer (Str $name, @verbs --> Bool) {
    return True unless $name.starts-with('ask-');
    return so $name.substr(4) eq any(@verbs);
}
