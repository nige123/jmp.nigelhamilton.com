# Copyright Nige Ltd. Author: Nigel Hamilton.

#| One press at the keyboard, by name: 'up', 'enter', 'ctrl-x', 'alt-u'.
#| Characters typed arrive together as the one key named 'text', carrying
#| what was typed. Text pasted in arrives as the key named 'paste': it
#| goes into what is being typed, and is never taken for keys.
unit class JMP::Terminal::Key;

has Str $.name;
has Str $.text = '';

#| a key that does something
method named (Str $name) {
    return self.new(:$name);
}

#| characters to go into the text
method typed (Str $text) {
    return self.new(name => 'text', :$text);
}

#| text pasted in, all at once
method pasted (Str $text) {
    return self.new(name => 'paste', :$text);
}

method is-text (--> Bool) {
    return $!name eq 'text';
}

method is-paste (--> Bool) {
    return $!name eq 'paste';
}

method Str {
    return $!name ~ '(' ~ $!text ~ ')' if $!text ne '';
    return $!name;
}
