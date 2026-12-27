# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Terminal::Key;

#| The keys on their way to being acted on. A read from the terminal can
#| bring several at once (keys typed ahead); they wait here and are handed
#| out one at a time. The screen is drawn just before waiting for more, so
#| keys that arrived together are drawn once.
unit class JMP::UI::Keys;

#| the terminal: JMP::Terminal, or a stand-in with the same methods
has $.terminal;

#| what draws the screen: called before each wait for a key
has $.draw-the-screen;

#| what to do when jmp is told to stop: it does not come back
has $.stop-at-once;

has @!waiting;                  # keys read from the terminal and not yet handed out
has Bool $!has-news = True;     # has anything happened since the screen was drawn?

#| the next key to act on
method next-key {
    until @!waiting.elems {
        self!draw-if-there-is-news;
        @!waiting.append($!terminal.next-keys);
    }
    $!has-news = True;

    my $key = @!waiting.shift;
    return $!stop-at-once.() if $key.name eq 'stop';
    return self.next-key if $key.name eq 'resize';      # drawing again was all it asked
    return $key;
}

#| put characters back to wait their turn: what was typed straight after
#| a key that took only the first of them
method put-back (Str $typed) {
    return if $typed eq '';
    @!waiting.unshift(JMP::Terminal::Key.typed($typed));
}

method !draw-if-there-is-news {
    return unless $!has-news;

    $!draw-the-screen.();
    $!has-news = False;
}
