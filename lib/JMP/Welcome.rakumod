# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::UI::Keymap;
use JMP::Welcome::Canvas;
use JMP::Welcome::Texticon;
use JMP::Words;

#| The welcome: what a person sees the first time jmp opens its interface.
#| A dot hops in from the left. Where it lands a letter appears: j, m, p,
#| and then the arrow. Then it jumps all the way back and comes to rest as
#| the dot of the j. What jmp is for is typed in a line; the few keys to
#| know and the first step are shown, and greens run through the name
#| until a key is pressed. The dot and the arrow are lit: the jump, and
#| where it lands.
#|
#| A frame is worked out from the time since the welcome began and from
#| nothing else: no clock, no keys, no disk. So a slow terminal drops
#| frames and never falls behind, and a test can ask for any moment.
unit class JMP::Welcome;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::REVERSE as a call when an operator follows it.
my constant HOPS-START      = JMP::Settings::WELCOME-HOPS-START;
my constant HOP-TAKES       = JMP::Settings::WELCOME-HOP-TAKES;
my constant HOP-HEIGHT      = JMP::Settings::HOP-HEIGHT;
my constant CHARACTER-EVERY = JMP::Settings::WELCOME-CHARACTER-EVERY;
my constant KEYS-AFTER      = JMP::Settings::WELCOME-KEYS-AFTER;
my constant ENDS-AT         = JMP::Settings::WELCOME-ENDS-AT;
my constant STILL           = JMP::Settings::WELCOME-STILL;
my constant DOT-BEATS       = JMP::Settings::DOT-BEATS;
my constant LIT             = JMP::Settings::WELCOME-LIT;
my constant SHEEN           = JMP::Settings::SHEEN;
my constant SHEEN-BAND      = JMP::Settings::SHEEN-BAND;
my constant SHEEN-STEP      = JMP::Settings::SHEEN-STEP;
my constant FEWEST-ROWS     = JMP::Settings::WELCOME-FEWEST-ROWS;
my constant FEWEST-COLUMNS  = JMP::Settings::WELCOME-FEWEST-COLUMNS;
my constant DEEDS           = JMP::Settings::WELCOME-DEEDS;
my constant KEY-COLUMN      = JMP::Settings::WELCOME-KEY-COLUMN;
my constant REVERSE         = JMP::Settings::REVERSE;
my constant GREEN           = JMP::Settings::GREEN;

# The rows of the welcome, counted from its top. The name has rows above
# it for the dot to hop in.
my constant NAME-ROW       = 3;
my constant STRAPLINE-ROW  = 10;
my constant KEYS-ROW       = 12;
my constant FIRST-STEP-ROW = 15;
my constant HEIGHT         = 16;

# the dot starts its first hop this many columns left of the name
my constant STARTS-LEFT-BY = 8;

# the jump back to the j is a long one: it takes as long as this many hops
my constant HOPS-IN-THE-JUMP-BACK = 2;

has Int  $.rows;                    # the size of the window it is drawn in
has Int  $.columns;
has Bool $.uses-colour = True;      # do greens run through the name?
has Bool $.less-motion = False;     # is it shown whole and still?

has $!canvas;                       # what the frame in hand is drawn on
has Int $!ms = 0;                   # the moment the frame in hand shows

#| is the window big enough to show the welcome as it is meant?
method fits (--> Bool) {
    return False if $!rows < FEWEST-ROWS;
    return $!columns >= FEWEST-COLUMNS;
}

#| how long the welcome runs by itself, in milliseconds
method length (--> Int) {
    return $!less-motion ?? STILL !! ENDS-AT;
}

#| the moment the dot comes to rest on the j, in milliseconds: after a
#| hop to each letter, and the jump back
method landed-at (--> Int) {
    return HOPS-START + (texticon-letters().elems + HOPS-IN-THE-JUMP-BACK) * HOP-TAKES;
}

#| the rows of the screen at a moment, in milliseconds from the start
method frame-at (Int $ms) {
    self!start-a-frame($ms);
    self!draw-the-name;
    self!draw-the-dot;
    self!draw-the-strapline;
    self!draw-the-keys;
    self!draw-the-first-step;
    return $!canvas.drawn;
}

#| Where the terminal's own cursor sits at a moment, as a row and a
#| column: nowhere (a row below 0) while the dot hops, at the end of the
#| strapline as it is typed, and then after the first step.
method cursor-at (Int $ms) {
    self!start-a-frame($ms);
    return (-1, 0) if $!ms < self.landed-at;
    return self!after-the-first-step if $!ms >= self!keys-at;

    my $words = phrase('welcome.strapline');
    return (self!top + STRAPLINE-ROW, self!left-of($words.chars) + self!characters-typed($words));
}

# -------------------------------------------------------------- the parts

#| a clean canvas, and the moment to draw: with less motion, the end
method !start-a-frame (Int $ms) {
    $!canvas = JMP::Welcome::Canvas.new(
        rows    => $!rows,
        columns => $!columns,
    );
    $!ms     = $!less-motion ?? ENDS-AT !! $ms;
}

#| the letters the dot has landed on so far
method !draw-the-name {
    my @columns = letter-columns();
    my $left    = self!left-of(texticon-width());

    for ^self!letters-landed-on -> $letter {
        self!draw-letter($letter, self!top + NAME-ROW, $left + @columns[$letter]);
    }
}

#| a letter, with the greens of the moment running through it; the arrow is lit
method !draw-letter (Int $letter, Int $row, Int $column) {
    my $is-lit = is-the-arrow($letter);
    for texticon-letters()[$letter].kv -> $line, $blocks {
        self!draw-blocks($blocks, $row + $line, $column, :$is-lit);
    }
}

#| one row of a letter: each block lit, or in the green of its column. A
#| space is a gap.
method !draw-blocks (Str $blocks, Int $row, Int $column, Bool :$is-lit = False) {
    for $blocks.comb.kv -> $index, $block {
        next if $block eq ' ';
        $!canvas.put($row, $column + $index, $block, self!colour-at($column + $index, lit => $is-lit));
    }
}

#| The dot, where its hop has taken it. It moves by half a row: a dot in
#| the bottom half of a row sits on what is below it, and at rest it is
#| in the top half, a little clear of the j.
method !draw-the-dot {
    return if $!ms < HOPS-START;

    my $half-rows-up = self!dot-half-rows-up;
    my $rows-up      = $half-rows-up div 2;
    my $half         = $half-rows-up %% 2 ?? 'bottom' !! 'top';
    my $column       = self!left-of(texticon-width()) + self!dot-column;

    $!canvas.put(self!top + NAME-ROW - $rows-up, $column, dot-in-the($half), self!colour-at($column, lit => self!dot-is-lit));
}

#| what jmp is for, in a line, typed a character at a time
method !draw-the-strapline {
    my $words = phrase('welcome.strapline');
    my $typed = $words.substr(0, self!characters-typed($words));
    $!canvas.put(self!top + STRAPLINE-ROW, self!left-of($words.chars), $typed);
}

#| the keys to know first, two to a row, as the hints at the foot write them
method !draw-the-keys {
    return if $!ms < self!keys-at;

    my $left = self!left-of(2 * KEY-COLUMN);
    for DEEDS.kv -> $index, $deed {
        self!draw-key(hint($deed), self!top + KEYS-ROW + $index div 2, $left + $index % 2 * KEY-COLUMN);
    }
}

#| a key is drawn as the hints draw it: in jmp's green, or in reverse
method !key-colour (--> Str) {
    return GREEN if $!uses-colour;
    return REVERSE;
}

method !draw-key ($hint, Int $row, Int $column) {
    $!canvas.put($row, $column, $hint.key, self!key-colour);
    $!canvas.put($row, $column + $hint.key.chars + 1, $hint.value);
}

#| the first small step: what to do now
method !draw-the-first-step {
    return if $!ms < self!keys-at;

    my $words = phrase('welcome.first-step');
    $!canvas.put(self!top + FIRST-STEP-ROW, self!left-of($words.chars), $words);
}

# ------------------------------------------------------------- the moment

#| how many hops the dot has finished: one to each letter
method !hops-finished (--> Int) {
    return 0 if $!ms < HOPS-START;
    return min(texticon-letters().elems, ($!ms - HOPS-START) div HOP-TAKES);
}

#| a letter appears as the dot lands on it
method !letters-landed-on (--> Int) {
    return self!hops-finished;
}

#| how far through its hop the dot is, from 0 to 1: a hop to a letter, or
#| the long jump back; 1 once it has come to rest
method !through-the-hop (--> Rat) {
    return 1.0 if $!ms >= self.landed-at;

    my $hops = self!hops-finished;
    my $into = $!ms - HOPS-START - $hops * HOP-TAKES;
    return $into / HOP-TAKES if $hops < texticon-letters().elems;
    return $into / (HOPS-IN-THE-JUMP-BACK * HOP-TAKES);
}

#| the column the dot is at, from the name's left edge: on its way from
#| where it last landed to where it lands next
method !dot-column (--> Int) {
    my @lands-at = landing-columns();
    my $hops     = self!hops-finished;
    my $from     = $hops == 0 ?? -STARTS-LEFT-BY !! @lands-at[$hops - 1];
    my $to       = $hops < @lands-at.elems ?? @lands-at[$hops] !! @lands-at[0];

    return ($from + ($to - $from) * self!through-the-hop).round.Int;
}

#| How many half rows the dot is above where it lands: the arc of a hop,
#| highest half way. At rest it is one half row up: the dot of the j.
method !dot-half-rows-up (--> Int) {
    return 1 if $!ms >= self.landed-at;

    my $through = self!through-the-hop;
    return (2 * HOP-HEIGHT * 4 * $through * (1 - $through)).round.Int;
}

#| The dot is lit while it hops, and when the welcome is still. At rest
#| it beats: lit, then in the green of the moment. It never goes out.
method !dot-is-lit (--> Bool) {
    return True if $!less-motion;
    return True if $!ms < self.landed-at;
    return $!ms div DOT-BEATS %% 2;
}

#| the moment the keys and the first step appear
method !keys-at (--> Int) {
    return self.landed-at + KEYS-AFTER;
}

#| how many characters of the strapline have been typed
method !characters-typed (Str $words --> Int) {
    return 0 if $!ms < self.landed-at;
    return min($words.chars, ($!ms - self.landed-at) div CHARACTER-EVERY);
}

#| the colour of a block: lit, or the green running through its column
#| at this moment; none where colour is not wanted
method !colour-at (Int $column, Bool :$lit = False --> Str) {
    return '' unless $!uses-colour;
    return LIT if $lit;

    my $band = ($column + $!ms div SHEEN-STEP) div SHEEN-BAND;
    return SHEEN[$band % SHEEN.elems];
}

# -------------------------------------------------------------- the places

#| the row the welcome starts at, so that it sits in the middle of the window
method !top (--> Int) {
    return max(0, ($!rows - HEIGHT) div 2);
}

#| the column something so wide starts at to sit in the middle
method !left-of (Int $width --> Int) {
    return max(0, ($!columns - $width) div 2);
}

method !after-the-first-step {
    my $words = phrase('welcome.first-step');
    return (self!top + FIRST-STEP-ROW, self!left-of($words.chars) + $words.chars + 1);
}
