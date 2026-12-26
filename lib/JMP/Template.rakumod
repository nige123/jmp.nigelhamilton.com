# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Fills the [-slots-] of a template with values. The config file's command
#| templates and jmp's own sentences are both written this way.
unit class JMP::Template;

#| the template with each [-name-] replaced by its value
method render (Str $template is copy, %values) {
    $template ~~ s:g/'[-' (<[a..z-]>+) '-]'/{ self!value-for(~$0, %values) }/;
    return $template;
}

#| the value for a slot. A slot with no value is left as it was written
#| (the same as go-jmp), so a template can name a slot jmp does not fill.
method !value-for (Str $name, %values) {
    return %values{$name} if %values{$name}:exists;
    return '[-' ~ $name ~ '-]';
}
