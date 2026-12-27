# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::JSON::Reader;

#| JSON, for the history file: its text read into lists, hashes, strings and
#| numbers, and those written back as text. jmp reads and writes the file
#| itself, so it needs no other module to run.
unit module JMP::JSON;

# one token of JSON: a string, a number, a word that is a value, or a mark
my constant TOKEN = /
    | '"' [ <-["\\]> | '\\' . ]* '"'
    | '-'? \d+ [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]?
    | 'true' | 'false' | 'null'
    | <[\[\]{}:,]>
/;

# a character that cannot stand as itself in a string, and how it is written
my constant NEEDS-ESCAPING = / <["\\] + [\x[00]..\x[1f]]> /;
my constant WRITTEN-AS = %(
    '"'  => '\\"',
    '\\' => '\\\\',
    "\n" => '\\n',
    "\r" => '\\r',
    "\t" => '\\t',
);

my constant INDENT = '  ';

#| What some JSON text holds. Nothing (an undefined value) when the text
#| is not JSON: a file that cannot be read is for the caller to deal with.
sub parse-json (Str $text) is export {
    my @tokens = $text.comb(TOKEN);
    return Nil unless $text.subst(TOKEN, '', :g).trim eq '';      # something in it is no token at all

    my $reader = JMP::JSON::Reader.new(:@tokens);
    my $value  = try $reader.value;
    return Nil if $!;
    return Nil unless $reader.has-read-everything;
    return $value;
}

#| a value as JSON text, set out a line to a field, to be read by people too
sub as-json ($value --> Str) is export {
    return written($value, '') ~ "\n";
}

#| a value as JSON text; what is inside it is set in from this indent
sub written ($value, Str $indent --> Str) {
    return 'null' without $value;

    given $value {
        when Associative { return written-object($value, $indent) }
        when Positional  { return written-array($value, $indent)  }
        when Str         { return written-string($value) }
        when Bool        { return $value ?? 'true' !! 'false' }
        when Numeric     { return ~$value }
    }
    return written-string(~$value);
}

#| an object, a field to a line, its names in order so the file is steady
sub written-object (%object, Str $indent --> Str) {
    return '{}' unless %object.elems;

    my $inner  = $indent ~ INDENT;
    my @fields = %object.keys.sort.map({ $inner ~ written-string($_) ~ ' : ' ~ written(%object{$_}, $inner) });
    return "\{\n" ~ @fields.join(",\n") ~ "\n" ~ $indent ~ '}';
}

#| an array, a value to a line
sub written-array (@array, Str $indent --> Str) {
    return '[]' unless @array.elems;

    my $inner  = $indent ~ INDENT;
    my @values = @array.map({ $inner ~ written($_, $inner) });
    return "[\n" ~ @values.join(",\n") ~ "\n" ~ $indent ~ ']';
}

#| a string in its quotes, with what cannot stand as itself escaped
sub written-string (Str $text --> Str) {
    return '"' ~ $text.subst(NEEDS-ESCAPING, -> $found { escape-for(~$found) }, :g) ~ '"';
}

#| how a character that needs it is written: by its letter, or by number
sub escape-for (Str $character --> Str) {
    return WRITTEN-AS{$character} if WRITTEN-AS{$character}:exists;
    return '\\u' ~ $character.ord.fmt('%04x');
}
