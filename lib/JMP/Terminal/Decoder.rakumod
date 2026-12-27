# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::Terminal::Key;

#| Turns the bytes a terminal sends into keys. A key can be one byte
#| (Ctrl-X), several (an arrow is Escape, `[`, `A`) or a run of typed
#| characters in UTF-8, and the bytes of one key can arrive in two reads.
#| So bytes wait here until they make a whole key. Text pasted in arrives
#| between two marks, and is handed on as one key: a paste.
unit class JMP::Terminal::Decoder;

my constant Key = JMP::Terminal::Key;

my constant PASTE-WAITS = JMP::Settings::PASTE-WAITS;

# bytes that mean something to a terminal
my constant ESCAPE       = 0x1b;
my constant DELETE       = 0x7f;
my constant SPACE        = 0x20;
my constant OPEN-BRACKET = 0x5b;    # Escape [ opens most keys' sequences
my constant LETTER-O     = 0x4f;    # Escape O opens the rest

# a key's sequence ends at a byte from @ to ~: a letter, or ~ itself
my constant FIRST-ENDING-BYTE = 0x40;
my constant LAST-ENDING-BYTE  = 0x7e;

# UTF-8: a character's first byte says how long it is by being at or above
# one of these, and each byte that follows it is in a range of its own
my constant FIRST-FOLLOWING-BYTE = 0x80;
my constant OPENS-TWO-BYTES      = 0xc0;
my constant OPENS-THREE-BYTES    = 0xe0;
my constant OPENS-FOUR-BYTES     = 0xf0;
my constant LONGEST-CHARACTER    = 4;

# the keys below a space, by their byte: Ctrl and a letter, mostly. Ctrl-H
# is what some terminals send for Backspace, and Ctrl-J is a line feed,
# which is Enter too.
my constant CONTROL-KEYS = (
    'ctrl-space', 'ctrl-a', 'ctrl-b', 'ctrl-c', 'ctrl-d', 'ctrl-e', 'ctrl-f', 'ctrl-g',
    'backspace',  'tab',    'enter',  'ctrl-k', 'ctrl-l', 'enter',  'ctrl-n', 'ctrl-o',
    'ctrl-p',     'ctrl-q', 'ctrl-r', 'ctrl-s', 'ctrl-t', 'ctrl-u', 'ctrl-v', 'ctrl-w',
    'ctrl-x',     'ctrl-y', 'ctrl-z', 'escape', 'ctrl-\\', 'ctrl-]', 'ctrl-^', 'ctrl-_',
);

# what follows `Escape [`: arrows and the keys above them
my constant BRACKET-KEYS = %(
    'A'   => 'up',
    'B'   => 'down',
    'C'   => 'right',
    'D'   => 'left',
    'H'   => 'home',
    'F'   => 'end',
    'Z'   => 'shift-tab',
    '1~'  => 'home',
    '2~'  => 'insert',
    '3~'  => 'delete',
    '4~'  => 'end',
    '5~'  => 'page-up',
    '6~'  => 'page-down',
    '7~'  => 'home',
    '8~'  => 'end',
    '11~' => 'f1',
    '12~' => 'f2',
    '13~' => 'f3',
    '14~' => 'f4',
    '15~' => 'f5',
    '17~' => 'f6',
    '18~' => 'f7',
    '19~' => 'f8',
    '20~' => 'f9',
    '21~' => 'f10',
    '23~' => 'f11',
    '24~' => 'f12',
    '200~' => 'paste-starts',
);

# what follows `Escape O`: the same keys as some terminals send them
my constant LETTER-O-KEYS = %(
    'A' => 'up',
    'B' => 'down',
    'C' => 'right',
    'D' => 'left',
    'H' => 'home',
    'F' => 'end',
    'P' => 'f1',
    'Q' => 'f2',
    'R' => 'f3',
    'S' => 'f4',
);

# a number in an arrow's sequence says what was held down with it
my constant HELD-WITH = %(
    '2' => 'shift-',
    '3' => 'alt-',
    '5' => 'ctrl-',
    '6' => 'ctrl-shift-',
);

# what a terminal sends after the last byte of a paste: Escape [ 2 0 1 ~
my constant PASTE-ENDS = (0x1b, 0x5b, 0x32, 0x30, 0x31, 0x7e);

# a line break or a tab in pasted text is shown as a space: what is typed
# in jmp is one line
my constant BREAKS-IN-A-PASTE = / <[\n\r\t]>+ /;

has @!waiting;      # bytes that have arrived and are not yet a whole key
has Bool $!is-pasting = False;      # are the bytes arriving part of a paste?
has Int $!silences-in-the-paste = 0; # how many waits have passed with no more of it

#| the keys in some bytes, together with any bytes that were waiting
method keys-in (Blob $bytes) {
    @!waiting.append($bytes.list);
    $!silences-in-the-paste = 0;

    my @keys;
    while self!next-key -> $key {
        @keys.push($key);
    }
    return @keys;
}

#| No more bytes came for a while. An Escape with nothing after it is the
#| Escape key: in jmp it goes back, and nobody should wait for that. The
#| start of any other key that never finished is forgotten.
method settle {
    return self!wait-for-the-rest-of-the-paste if $!is-pasting;

    my $is-lone-escape = (@!waiting.elems == 1 and @!waiting[0] == ESCAPE);
    @!waiting = ();
    return (Key.named('escape'),) if $is-lone-escape;
    return ();
}

#| A paste can pause on its way, over a slow line. Its end is waited for,
#| so that the rest of it is never taken for keys; after a long silence
#| what has arrived is taken as the whole of it.
method !wait-for-the-rest-of-the-paste {
    $!silences-in-the-paste++;
    return () if $!silences-in-the-paste < PASTE-WAITS;
    return (self!paste-so-far,);
}

#| the next whole key among the waiting bytes; none when more bytes are needed
method !next-key {
    return self!pasted-key if $!is-pasting;
    return Key unless @!waiting.elems;

    my $byte = @!waiting[0];
    return self!escape-key if $byte == ESCAPE;
    return self!text-key   if is-typed($byte);

    @!waiting.shift;
    return Key.named('backspace') if $byte == DELETE;
    return Key.named(CONTROL-KEYS[$byte]);
}

#| a run of typed characters, up to the next key that is not text
method !text-key {
    my $length = self!whole-text-length;
    return Key if $length == 0;                 # a character is still arriving

    my $bytes = Blob.new(@!waiting.splice(0, $length));
    my $text  = try $bytes.decode('utf8');
    return Key.typed($text // $bytes.decode('latin1'));
}

#| How many of the waiting bytes are whole typed characters. The run stops
#| at a control byte, and before a last character whose bytes have not
#| all arrived.
method !whole-text-length (--> Int) {
    my $length = @!waiting.first({ not is-typed($_) }, :k) // @!waiting.elems;
    return $length - unfinished-bytes-ending(@!waiting[^$length]);
}

#| a key that starts with Escape
method !escape-key {
    return Key if @!waiting.elems == 1;         # wait and see what follows

    given @!waiting[1] {
        when OPEN-BRACKET { return self!sequence-key(BRACKET-KEYS) }
        when LETTER-O     { return self!sequence-key(LETTER-O-KEYS) }
        when DELETE       { return self!alt-key('backspace') }
        when SPACE        { return self!alt-key('space') }
        when ESCAPE       { return self!escape-pressed-twice }
        when SPACE ^..^ DELETE { return self!alt-key(chr($_).lc) }
    }

    # Escape and then a key that Alt is not held with: the Escape key by itself
    @!waiting.shift;
    return Key.named('escape');
}

#| Escape pressed twice is the Escape key twice: the first is taken now,
#| and the second waits to see what follows it
method !escape-pressed-twice {
    @!waiting.shift;
    return Key.named('escape');
}

#| Alt held with a key: the terminal sends Escape, then the key
method !alt-key (Str $name) {
    @!waiting.splice(0, 2);
    return Key.named('alt-' ~ $name);
}

#| A key sent as a sequence: Escape, `[` or `O`, then numbers and a last
#| byte that ends it. One this table does not know is named 'unknown'.
method !sequence-key (%names) {
    my $end = sequence-end(@!waiting);
    return Key without $end;                    # the rest has not arrived

    my @bytes    = @!waiting.splice(0, $end + 1);
    my $sequence = @bytes[2 .. @bytes.end].map({ chr($_) }).join;
    my $name     = name-of-sequence($sequence, %names);
    return Key.named($name) unless $name eq 'paste-starts';

    $!is-pasting = True;
    return self!pasted-key;
}

#| the paste, once the mark that ends it has arrived; none until then
method !pasted-key {
    my $end = where-the-paste-ends(@!waiting);
    return Key without $end;

    my @bytes = @!waiting.splice(0, $end);
    @!waiting.splice(0, PASTE-ENDS.elems);
    $!is-pasting = False;
    return Key.pasted(text-in(@bytes));
}

#| everything that has arrived of a paste, taken as the whole of it
method !paste-so-far {
    my @bytes = @!waiting.splice(0, @!waiting.elems);
    $!is-pasting = False;
    return Key.pasted(text-in(@bytes));
}

#| where the mark that ends a paste starts among some bytes; none while it
#| has not all arrived
sub where-the-paste-ends (@bytes) {
    my $last-start = @bytes.elems - PASTE-ENDS.elems;
    for 0 .. $last-start -> $start {
        return $start if ends-a-paste-at(@bytes, $start);
    }
    return Int;
}

sub ends-a-paste-at (@bytes, Int $start --> Bool) {
    for PASTE-ENDS.kv -> $index, $byte {
        return False if @bytes[$start + $index] != $byte;
    }
    return True;
}

#| pasted bytes as one line of text
sub text-in (@bytes --> Str) {
    my $blob = Blob.new(@bytes);
    my $text = (try $blob.decode('utf8')) // $blob.decode('latin1');
    return $text.subst(BREAKS-IN-A-PASTE, ' ', :g);
}

#| is this the byte of a typed character: anything from a space up, bar delete?
sub is-typed (Int $byte --> Bool) {
    return False if $byte < SPACE;
    return $byte != DELETE;
}

#| where a sequence ends: the first byte after its opening two that is a
#| letter or `~`; none while it is still arriving
sub sequence-end (@bytes) {
    my $after-opening = @bytes[2 .. @bytes.end].first({ FIRST-ENDING-BYTE <= $_ <= LAST-ENDING-BYTE }, :k);
    return Int without $after-opening;
    return $after-opening + 2;
}

#| The name of a sequence. `1;5C` is the `C` key (right) with 5 (Ctrl)
#| held; `3;5~` is `3~` (delete) with Ctrl held.
sub name-of-sequence (Str $sequence, %names --> Str) {
    return %names{$sequence} if %names{$sequence}:exists;

    my $held = $sequence ~~ /^ (\d+) ';' (\d) (<[A..Z~]>) $/;
    return 'unknown' unless $held;

    my $key  = ~$held[2] eq '~' ?? ~$held[0] ~ '~' !! ~$held[2];
    my $name = %names{$key} // 'unknown';
    return (HELD-WITH{~$held[1]} // '') ~ $name;
}

#| How many bytes at the end of a run belong to a character that has not
#| finished arriving. A UTF-8 character opens with a byte that says how
#| long it is; if the run ends before then, those bytes wait.
sub unfinished-bytes-ending (@bytes --> Int) {
    for 1 .. min(LONGEST-CHARACTER - 1, @bytes.elems) -> $back {
        my $byte = @bytes[@bytes.elems - $back];
        next if is-following-byte($byte);                       # look further back for the first
        return bytes-promised-by($byte) > $back ?? $back !! 0;
    }
    return 0;
}

#| is this a byte of a character after its first?
sub is-following-byte (Int $byte --> Bool) {
    return FIRST-FOLLOWING-BYTE <= $byte < OPENS-TWO-BYTES;
}

#| how many bytes long a character is, going by its first byte
sub bytes-promised-by (Int $first-byte --> Int) {
    return 4 if $first-byte >= OPENS-FOUR-BYTES;
    return 3 if $first-byte >= OPENS-THREE-BYTES;
    return 2 if $first-byte >= OPENS-TWO-BYTES;
    return 1;
}
