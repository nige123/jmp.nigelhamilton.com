# Copyright Nige Ltd. Author: Nigel Hamilton.

use NativeCall;
use JMP::Settings;
use JMP::Terminal::Decoder;
use JMP::Terminal::Key;

#| The terminal: taken over while jmp shows its interface, drawn on, read
#| from, and given back as it was found. The interface only ever asks it
#| for four things: its size, the next keys, to show some rows, and to
#| start or stop.
unit class JMP::Terminal;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::REVERSE as a call when an operator follows it.
my constant USUAL-ROWS             = JMP::Settings::USUAL-ROWS;
my constant USUAL-COLUMNS          = JMP::Settings::USUAL-COLUMNS;
my constant IDLE-TENTHS            = JMP::Settings::IDLE-TENTHS;
my constant ENTER-SCREEN           = JMP::Settings::ENTER-SCREEN;
my constant CLEAR-SCREEN           = JMP::Settings::CLEAR-SCREEN;
my constant SHOW-CURSOR            = JMP::Settings::SHOW-CURSOR;
my constant LEAVE-SCREEN           = JMP::Settings::LEAVE-SCREEN;
my constant KEY-CHUNK-BYTES        = JMP::Settings::KEY-CHUNK-BYTES;
my constant HIDE-CURSOR            = JMP::Settings::HIDE-CURSOR;
my constant CLEAR-ROW              = JMP::Settings::CLEAR-ROW;
my constant PLAIN                  = JMP::Settings::PLAIN;
my constant READS-TO-GIVE-UP-AFTER = JMP::Settings::READS-TO-GIVE-UP-AFTER;

my constant Key = JMP::Terminal::Key;

#| read(2) on standard input: it hands over whatever the keyboard has sent,
#| or nothing once the wait is up. Raku's own `read` waits for every byte
#| it was asked for, which a single key never sends.
sub read-from-keyboard (int32 $fd, Blob $into, size_t $most --> ssize_t) is native is symbol('read') { * }

has Int $.rows    = USUAL-ROWS;
has Int $.columns = USUAL-COLUMNS;

has JMP::Terminal::Decoder $!decoder = JMP::Terminal::Decoder.new;
has Str $!settings-as-found = '';   # what `stty -g` said, to put back at the end
has Bool $!is-open          = False;
has Bool $!is-listening     = False;    # for signals: once is enough, however often it is opened
has @!rows-on-show;                 # what was last drawn, so only changed rows are drawn again
has Int $!failed-reads      = 0;

# set from a signal, on another thread, and looked at between reads
has Bool $!was-resized       = False;
has Bool $!was-told-to-stop  = False;

#| is there a person at a terminal on both ends?
method is-a-terminal (--> Bool) {
    return False unless $*IN.t;
    return $*OUT.t;
}

#| Take the terminal over: keys arrive as they are pressed and are not
#| echoed, and jmp draws on the terminal's other screen. Safe to ask twice,
#| and to ask again after giving the terminal back for a while.
method open {
    return if $!is-open;

    # as it was found the first time: what another program left is not kept
    $!settings-as-found = said-by('stty', '-g') if $!settings-as-found eq '';
    said-by('stty', 'raw', '-echo', 'min', '0', 'time', IDLE-TENTHS.Str);
    $!is-open = True;

    self!listen-for-signals;
    self!measure;
    @!rows-on-show = ();
    self!send(ENTER-SCREEN ~ CLEAR-SCREEN);
}

#| A change of size and being told to stop arrive as signals, and are
#| looked at between reads. Ctrl-C is a key while jmp has the terminal.
#| While the editor has it, Ctrl-C is the editor's to act on, and jmp
#| carries on.
method !listen-for-signals {
    return if $!is-listening;
    $!is-listening = True;

    signal(SIGWINCH).tap({ $!was-resized = True });
    signal(SIGTERM).tap({ $!was-told-to-stop = True });
    signal(SIGHUP).tap({ $!was-told-to-stop = True });
    signal(SIGINT).tap({ Nil });        # heard, so that it does not stop jmp, and left at that
}

#| give the terminal back as it was found; safe to ask twice
method close {
    return unless $!is-open;

    $!is-open = False;
    self!send(SHOW-CURSOR ~ LEAVE-SCREEN);
    said-by('stty', $!settings-as-found);
}

#| With the terminal given back, say some words and wait for Enter: for
#| when the editor has left something on the screen worth reading.
method wait-for-enter (Str $words) {
    return if $!is-open;

    self!send("\n" ~ $words ~ ' ');
    my $line = Buf.new(0 xx KEY-CHUNK-BYTES);
    read-from-keyboard(0, $line, KEY-CHUNK-BYTES);
}

#| The keys pressed since last asked. It waits a moment for one, and gives
#| back none when nothing was pressed, so the caller comes round again. A
#| change of size arrives as the key 'resize', and being told to stop
#| (the terminal closed, or a kill) as the key 'stop'.
method next-keys {
    return (Key.named('stop'),) if $!was-told-to-stop;
    return self!resize-key if $!was-resized;

    my $bytes = Buf.new(0 xx KEY-CHUNK-BYTES);
    my $count = read-from-keyboard(0, $bytes, KEY-CHUNK-BYTES);
    return self!nothing-read($count) if $count <= 0;

    $!failed-reads = 0;
    return $!decoder.keys-in($bytes.subbuf(0, $count));
}

#| Draw rows from the top of the screen down, and put the cursor at a row
#| and column, both counted from 0. A row that already shows is left
#| alone. A cursor row below 0 means no cursor is shown: jmp shows one
#| only where something is being typed.
method show (@rows, Int $cursor-row, Int $cursor-column) {
    my $drawing = HIDE-CURSOR;
    for @rows.kv -> $row, $text {
        last if $row >= $!rows;
        next if self!already-shows($row, $text);
        $drawing ~= go-to($row, 0) ~ CLEAR-ROW ~ $text ~ PLAIN;
    }
    @!rows-on-show = @rows;

    return self!send($drawing) if $cursor-row < 0;
    self!send($drawing ~ go-to($cursor-row, $cursor-column) ~ SHOW-CURSOR);
}

#| does a row of the screen show this text already?
method !already-shows (Int $row, Str $text --> Bool) {
    return False if $row >= @!rows-on-show.elems;
    return @!rows-on-show[$row] eq $text;
}

#| forget what is on show, so the next drawing draws every row
method redraw-everything {
    @!rows-on-show = ();
    self!send(CLEAR-SCREEN);
}

#| the terminal changed size: measure it again and say so
method !resize-key {
    $!was-resized = False;
    self!measure;
    self.redraw-everything;
    return (Key.named('resize'),);
}

#| A read that brought nothing. Mostly the wait was up with no key pressed,
#| and a half-arrived key can be settled. A read that fails over and over
#| means the terminal has gone.
method !nothing-read (Int $count) {
    return $!decoder.settle if $count == 0;

    $!failed-reads++;
    return (Key.named('stop'),) if $!failed-reads >= READS-TO-GIVE-UP-AFTER;
    return ();
}

#| ask the terminal how big it is; it answers "rows columns"
method !measure {
    my $size = said-by('stty', 'size') ~~ /^ (\d+) \s+ (\d+) /;
    return unless $size;
    return if +$size[0] == 0;           # a terminal that does not know says 0 0

    $!rows    = +$size[0];
    $!columns = +$size[1];
}

method !send (Str $text) {
    $*OUT.print($text);
    $*OUT.flush;
}

#| What a command prints, with standard input left as the terminal so that
#| `stty` can ask it questions. A terminal that has gone away answers
#| nothing, and that is not a failure worth stopping for.
sub said-by (*@command --> Str) {
    my $ran  = run |@command, :out, :err;
    my $said = $ran.out.slurp(:close).trim;
    $ran.err.slurp(:close);
    return $said;
}

#| the words that move the cursor to a row and column, counted from 0
sub go-to (Int $row, Int $column --> Str) {
    return "\e[" ~ ($row + 1) ~ ';' ~ ($column + 1) ~ 'H';
}
