# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Config::Defaults;
use JMP::Settings;
use JMP::Template;
use JMP::Words;

#| The person's own tools, read from the config file in their home. Each
#| value is a command template; jmp hard-codes none of them.
unit class JMP::Config;

has $.config-file;
has %!fields;

#| the value for a config key, as it is written in the file
multi method get ($key) {
    return %!fields{$key} if %!fields{$key}:exists;
    die phrase('config.no-such-key', :$key, config-file => $!config-file);
}

#| the value for a config key, with its [-slots-] filled in
multi method get ($key, %params) {
    return JMP::Template.new.render(self.get($key), %params);
}

#| every `key = value` in the config file
method !fields-in-config-file {
    my %fields;
    for $!config-file.IO.lines -> $line {
        my ($key, $value) = self!key-and-value-in($line);
        next unless $key;
        %fields{$key} = $value;
    }
    return %fields;
}

#| the key and the value on a line; nothing for a blank line, a comment or
#| a line with no `=`
method !key-and-value-in (Str $line-as-written) {
    my $line = $line-as-written.trim;       # trimmed first, so an indented comment is still a comment
    return if $line eq '' or $line.starts-with('#');

    # config_keys.CAN.look-like.this = value: split on the first `=`
    return unless $line ~~ /^ (.*?) '=' (.*) $/;

    # double quotes come off a value: jmp quotes a filename itself
    return (~$0).trim, (~$1).trim.subst('"', '', :g);
}

#| a first run writes the config file, so jmp works out of the box
method !write-first-run-config {
    $!config-file.IO.spurt(JMP::Config::Defaults::FIRST-RUN-CONFIG);
}

submethod BUILD {
    $!config-file = $*HOME.add(JMP::Settings::CONFIG-FILE-NAME).path;
    self!write-first-run-config unless $!config-file.IO.e;
    %!fields = self!fields-in-config-file;
}
