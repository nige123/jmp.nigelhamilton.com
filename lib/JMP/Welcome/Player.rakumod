# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Welcome;

#| Plays the welcome on a terminal that is already open: a frame, a moment's
#| wait for a key, and the next frame, until a key is pressed or the
#| welcome has run its length.
unit module JMP::Welcome::Player;

# the welcome keeps time in milliseconds, and the clock in seconds
my constant MILLISECONDS-IN-A-SECOND = 1000;

#| Play the welcome. True when it ended as it should; False when jmp was
#| told to stop while it played.
sub play-the-welcome ($terminal, Bool :$uses-colour = True --> Bool) is export {
    my $began = now;
    loop {
        my $welcome = welcome-for($terminal, :$uses-colour);
        my $ms      = ((now - $began) * MILLISECONDS-IN-A-SECOND).Int;
        return True if $ms >= $welcome.length;

        my ($row, $column) = $welcome.cursor-at($ms);
        $terminal.show($welcome.frame-at($ms), $row, $column);

        my @keys = $terminal.next-keys;                 # waits a moment: the pause between frames
        return False if has-key(@keys, 'stop');
        return True  if ends-the-welcome(@keys);
    }
}

#| Is the terminal's window big enough for the welcome?
sub welcome-fits ($terminal --> Bool) is export {
    return welcome-for($terminal).fits;
}

#| the welcome for a terminal's window as it is now: it may change size as it plays
sub welcome-for ($terminal, Bool :$uses-colour = True) {
    return JMP::Welcome.new(
        rows        => $terminal.rows,
        columns     => $terminal.columns,
        uses-colour => $uses-colour,
        less-motion => less-motion-is-wanted(),
    );
}

#| Has the person asked for less motion? JMP_MOTION set to 0, no or off
#| shows the welcome whole and still.
sub less-motion-is-wanted (--> Bool) {
    my $motion = (%*ENV<JMP_MOTION> // '').lc;
    return so $motion eq '0' | 'no' | 'off';
}

#| any key ends the welcome; the window changing size does not
sub ends-the-welcome (@keys --> Bool) {
    return so @keys.grep({ .name ne 'resize' });
}

sub has-key (@keys, Str $name --> Bool) {
    return so @keys.grep({ .name eq $name });
}
