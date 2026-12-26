# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Template;
use JMP::Words::English;

#| jmp's own sentences, asked for by a dotted key. The sentences themselves
#| are in a catalogue (JMP::Words::English); this is how the code asks for one.
unit module JMP::Words;

#| the sentence for a key, with its [-slots-] filled in:
#|     phrase('cli.bad-count', count => 'lots')
sub phrase (Str $key, *%slots) is export {
    my $sentence = JMP::Words::English::sentence-for($key);
    die "jmp has no words for '$key'" unless $sentence.defined;

    return JMP::Template.new.render($sentence, %slots);
}
