# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Reads the tokens of some JSON into a value, one after another: a string,
#| a number, a list of values, or a hash of named ones.
unit class JMP::JSON::Reader;

my constant NUMBER = /^ '-'? \d /;

# what follows a backslash in a string: a letter that stands for a
# character, or `u` and the four hex digits of one
my constant ESCAPE = / '\\' ( <["\\\/bfnrt]> | 'u' <xdigit> ** 4 ) /;

# a character beyond the first 65,536 is written as two `\u` halves
my constant TWO-HALVES = / '\\u' ( <[dD]> <[89abAB]> <xdigit> ** 2 ) '\\u' ( <[dD]> <[c..fC..F]> <xdigit> ** 2 ) /;

# a half with no other half is not a character: this stands in for it
my constant NOT-A-CHARACTER = "\x[FFFD]";

my constant FIRST-HALF-FROM  = 0xD800;
my constant SECOND-HALF-FROM = 0xDC00;
my constant LAST-HALF        = 0xDFFF;
my constant BEYOND-THE-FIRST = 0x10000;
my constant HALF-HOLDS       = 0x400;

my constant STANDS-FOR = %(
    '"'  => '"',
    '\\' => '\\',
    '/'  => '/',
    'b'  => "\b",
    'f'  => "\x[0C]",
    'n'  => "\n",
    'r'  => "\r",
    't'  => "\t",
);

has @.tokens;
has Int $!at = 0;

method has-read-everything (--> Bool) {
    return $!at == @!tokens.elems;
}

#| the next value among the tokens
method value {
    my $token = self!next-token;
    given $token {
        when '{'     { return self!object }
        when '['     { return self!array  }
        when 'true'  { return True  }
        when 'false' { return False }
        when 'null'  { return Any   }
    }
    return unescaped($token) if $token.starts-with('"');
    return +$token if $token ~~ NUMBER;
    die "not JSON: $token";
}

method !next-token (--> Str) {
    die 'not JSON: it ends too soon' if $!at >= @!tokens.elems;
    return @!tokens[$!at++];
}

#| is the next token this mark? If so it is taken.
method !takes (Str $mark --> Bool) {
    return False if $!at >= @!tokens.elems;
    return False if @!tokens[$!at] ne $mark;
    $!at++;
    return True;
}

#| the fields of an object, after its opening brace
method !object {
    my %object;
    return $%object if self!takes('}');

    loop {
        my $name = self.value;
        die 'not JSON: a field has no name' unless $name ~~ Str;
        die 'not JSON: a name is parted from its value by a colon' unless self!takes(':');

        my $value = self.value;
        %object{$name} = $value;
        return $%object if self!takes('}');
        die 'not JSON: fields are parted by commas' unless self!takes(',');
    }
}

#| the values of an array, after its opening bracket
method !array {
    my @array;
    return $@array if self!takes(']');

    loop {
        my $value = self.value;
        @array.push($value);
        return $@array if self!takes(']');
        die 'not JSON: values are parted by commas' unless self!takes(',');
    }
}

#| the text a string token stands for: its quotes off, its escapes read
sub unescaped (Str $token --> Str) {
    my $text = $token.substr(1, $token.chars - 2);
    return $text unless $text.contains('\\');

    return $text
        .subst(TWO-HALVES, -> $found { character-in-two-halves(~$found[0], ~$found[1]) }, :g)
        .subst(ESCAPE,     -> $found { character-for(~$found[0]) }, :g);
}

#| the character an escape stands for: `n` is a line break, `u00e9` is é
sub character-for (Str $escape --> Str) {
    return STANDS-FOR{$escape} if STANDS-FOR{$escape}:exists;

    my $code = :16($escape.substr(1));
    return NOT-A-CHARACTER if FIRST-HALF-FROM <= $code <= LAST-HALF;
    return chr($code);
}

#| the one character two `\u` halves stand for
sub character-in-two-halves (Str $first, Str $second --> Str) {
    my $high = :16($first)  - FIRST-HALF-FROM;
    my $low  = :16($second) - SECOND-HALF-FROM;
    return chr(BEYOND-THE-FIRST + $high * HALF-HOLDS + $low);
}
