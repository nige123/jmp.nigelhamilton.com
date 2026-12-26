# Copyright Nige Ltd. Author: Nigel Hamilton.

use Terminal::UI;
use JMP::UI::Layout;

#| The screen: Terminal::UI's frame of four panes - title, results, preview
#| and footer - and the terminal they are drawn on.
unit class JMP::UI::Screen;

# the panes that take keys, as Terminal::UI numbers them down the frame
my constant RESULTS-PANE = 1;
my constant PREVIEW-PANE = 2;

# q, x and Esc leave at once by dying with this, which stops Terminal::UI's key loop
my constant QUIT-WORD = 'JMP_UI_IMMEDIATE_QUIT';

has $.terminal;                 # Terminal::UI, once the screen is open
has $.title-pane;
has $.results-pane;
has $.preview-pane;
has $.footer-pane;

has Bool $!has-shut-down = False;

#| is the screen on show?
method is-open {
    return $!terminal.defined;
}

#| start Terminal::UI and build the frame: title, results, preview, footer
method open {
    $!terminal = Terminal::UI.new;
    $!has-shut-down = False;

    # Built by hand, not with setup(heights => &callback): Rakudo 2026.07
    # reads Terminal::UI's `Callable :&heights!` candidate as
    # Callable[Callable], so no callback ever reaches it and the interface
    # died before it drew. `fr => 1` gives the preview a height that is
    # worked out again when the terminal is resized.
    my $frame = $!terminal.add-screen.add-frame;
    $frame.number-of-dividers = 3;                      # four panes
    my $results-rows = JMP::UI::Layout.new.results-rows-in-frame($frame.available-rows.Int);
    $frame.add-panes(heights => [1, $results-rows, fr => 1, 1]);
    $!terminal.refresh;

    my ($title-pane, $results-pane, $preview-pane, $footer-pane) = $!terminal.panes;
    $!title-pane   = $title-pane;
    $!results-pane = $results-pane;
    $!preview-pane = $preview-pane;
    $!footer-pane  = $footer-pane;

    # the title and the footer only show things: they never take the keys or scroll
    for $title-pane, $footer-pane -> $pane {
        $pane.selectable  = False;
        $pane.auto-scroll = False;
    }
}

#| write the title line
method show-title (Str $text) {
    $!title-pane.update($text, line => 0);
}

#| write the footer line
method show-footer (Str $text) {
    $!footer-pane.update($text, line => 0);
}

#| how many characters the footer line has room for
method footer-width {
    return $!footer-pane.width.Int;
}

#| draw the title and the footer again, after something has drawn over them
method redraw-chrome {
    $!title-pane.redraw;
    $!footer-pane.redraw;
    $!terminal.refresh;
}

#| draw everything again from nothing, after something else has had the terminal
method redraw-everything {
    $!terminal.refresh(:hard);
}

#| give the results pane the keys
method focus-on-results {
    $!terminal.focus(pane => RESULTS-PANE);
}

#| give the preview pane the keys
method focus-on-preview {
    $!terminal.focus(pane => PREVIEW-PANE);
}

#| does the preview pane have the keys?
method preview-has-the-keys {
    return False unless self.is-open;

    my $focused = try $!terminal.focused;
    return False unless $focused.defined;
    return $focused === $!preview-pane;
}

#| from now on a key is a character of a line being typed
method take-keys-as-text {
    $!terminal.mode = 'input';
}

#| from now on a key is a command again
method take-keys-as-commands {
    $!terminal.mode = 'command';
}

#| take keys until the person leaves, then give the terminal back
method take-keys-until-quit {
    try {
        $!terminal.interact;
        CATCH {
            default { self!leave-or-fail($_) }
        }
    }
    self.shut-down;
}

#| leave at once: give the terminal back, then stop the key loop
method quit {
    self.shut-down;
    die QUIT-WORD;
}

#| the quit word means the person left; anything else is a real failure,
#| which is passed on once the terminal has been given back
method !leave-or-fail ($failure) {
    return if $failure.message eq QUIT-WORD;

    self.shut-down;
    $failure.rethrow;
}

#| give the terminal back as a clean prompt: column 1 of a cleared line
method shut-down {
    return if $!has-shut-down;

    $!has-shut-down = True;
    $!terminal.shutdown;
    print "\r\e[2K";
    $*OUT.flush;
}
