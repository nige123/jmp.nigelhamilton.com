# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::UI::Footer;
use JMP::UI::Help;
use JMP::UI::Preview;
use JMP::UI::Prompt;
use JMP::UI::Screen;
use JMP::Words;

#| The interface: what it shows and what each key does. It shows hits in
#| the results pane, previews the one the person chooses, and hands the
#| line they choose there to the editor. From inside it they can ask for
#| more: jmp in, jmp on and jmp to.
unit class JMP::UI;

# Terminal::UI's own actions that move a pane's cursor
my constant CURSOR-MOVES = <
    select-up select-down select-up_10 select-down_10
    page-up page-down select-first select-last
>;

has $.title  is required;       # the jmp on show: `jmp in ...`, `jmp on ...`
has $.editor is required;
has @.hits   is required;

# what the person can ask for from inside the interface. Each takes what
# was typed and gives back hits; one that is left out is not offered.
has $.searcher;                 # jmp in
has $.outputer;                 # jmp on
has $.locater;                  # jmp to

has $!screen = JMP::UI::Screen.new;
has $!footer = JMP::UI::Footer.new;
has $!prompt = JMP::UI::Prompt.new;
has $!preview;                  # JMP::UI::Preview, once the screen is open

has Bool $!is-editing = False;

#| show the interface, and stay in it until the person leaves
method display {
    $!screen.open;
    $!preview = JMP::UI::Preview.new(pane => $!screen.preview-pane);

    self!fill-panes;
    self!wire-choosing;
    self!wire-cursor-counter;
    self!wire-typing;
    self!wire-keys;

    $!screen.take-keys-until-quit;
}

#| the hits in the results pane, hints in the preview, and the keys on the results
method !fill-panes {
    $!preview.show-welcome(JMP::UI::Help.welcome-lines);
    self!put-hits($!screen.results-pane);
    $!screen.results-pane.select-first;
    $!screen.focus-on-results;
    self!restore-chrome;
}

#| the routine that finds hits for a verb, if that verb is on offer
method !finder-for (Str $verb) {
    my %finders = %(
        in => $!searcher,
        on => $!outputer,
        to => $!locater,
    );
    return %finders{$verb};
}

#| the verbs on offer, in the order the footer and the help list them
method !verbs-on-offer {
    return <in on to>.grep({ self!finder-for($_).defined }).List;
}

#| jmp in: search for what was typed and show what is found
method load-search-results (Str $terms, $results-pane) {
    return self!load-results('in', $terms, $results-pane);
}

#| jmp on: run the command that was typed and show what it prints
method load-command-output (Str $command, $results-pane) {
    return self!load-results('on', $command, $results-pane);
}

#| jmp to: locate the file that was typed and show where it is found
method load-locate-results (Str $filename, $results-pane) {
    return self!load-results('to', $filename, $results-pane);
}

#| find hits for what was typed and show them. False when the verb is not
#| on offer, or nothing was typed.
method !load-results (Str $verb, Str $typed, $results-pane) {
    my $finder = self!finder-for($verb);
    return False unless $finder.defined;

    my $text = $typed.trim;
    return False unless $text;

    $!title = phrase('command.' ~ $verb, :$text);
    my @found = $finder.($text);
    self!show-hits($results-pane, @found);
    return True;
}

#| put these hits in the results pane in place of what was there
method !show-hits ($results-pane, @hits) {
    @!hits = @hits;
    $results-pane.clear;
    self!put-hits($results-pane);
    $results-pane.put(phrase('results.none')) unless @!hits.elems;
    $results-pane.select-first;
}

#| a line in the results pane for each hit, which knows which hit it is
method !put-hits ($results-pane) {
    for @!hits.kv -> $index, $hit {
        my %meta = hit-index => $index;
        $results-pane.put($hit.render, :%meta);
    }
}

#| the footer's key hints, one for each thing the interface can do
method footer-actions-text {
    return $!footer.actions-text(self!verbs-on-offer);
}

#| the footer's cursor counter: `current/total` for the pane that has the
#| keys. In the preview it counts the lines loaded, not the lines of the file.
method cursor-position-text (
    Str :$focus          = self!focus-name,
    Int :$selected-index = self!results-index,
    Int :$preview-index  = self!preview-index,
    Int :$preview-count  = self!preview-count,
) {
    return $!footer.position-text($preview-index, $preview-count) if $focus eq 'preview';
    return $!footer.position-text($selected-index, @!hits.elems);
}

#| which pane has the keys
method !focus-name {
    return $!screen.preview-has-the-keys ?? 'preview' !! 'results';
}

method !results-index {
    return 0 unless $!screen.is-open;
    return $!screen.results-pane.current-line-index // 0;
}

method !preview-index { $!preview.defined ?? $!preview.cursor-index !! 0 }
method !preview-count { $!preview.defined ?? $!preview.line-count   !! 0 }

#| the footer line: the cursor counter, the key hints and the version
method !show-footer {
    return unless $!screen.is-open;

    $!screen.show-footer($!footer.render-line(
        self.cursor-position-text,
        self.footer-actions-text,
        $!footer.version-text,
        $!screen.footer-width,
    ));
}

#| the title line: what is being typed, or else the jmp on show
method !show-title {
    return unless $!screen.is-open;
    $!screen.show-title($!prompt.is-open ?? $!prompt.line !! $!title);
}

#| write the title and the footer again, after something has drawn over them
method !restore-chrome {
    return unless $!screen.is-open;

    self!show-title;
    self!show-footer;
    $!screen.redraw-chrome;
}

#| choosing a result previews its file; choosing a line of the preview
#| opens the editor there. Left goes back the other way.
method !wire-choosing {
    my $results-pane = $!screen.results-pane;
    my $preview-pane = $!screen.preview-pane;

    self!when-chosen($results-pane, -> :%meta { self!preview-hit-at(+(%meta<hit-index> // 0)) });
    self!when-chosen($preview-pane, -> :%meta { self!edit-at-line(+(%meta<line-number> // 1)) });

    $results-pane.on-sync(name => 'jmp-help', action => -> { self!show-help });
    $preview-pane.on-sync(name => 'jmp-help', action => -> { self!show-help });
    $results-pane.on-sync(name => 'jmp-left', action => -> { $results-pane.page-up; self!show-footer });
    $preview-pane.on-sync(name => 'jmp-left', action => -> { self!move-keys-to-results });
}

#| what a pane does when its line is chosen: by Enter, which Terminal::UI
#| calls `select`, or by the Right arrow, which jmp binds to `jmp-select`
method !when-chosen ($pane, &action) {
    $pane.on-sync: select => &action;
    $pane.on-sync(name => 'jmp-select', action => &action);
}

#| give the results pane the keys, and keep the footer's counter in step
method !move-keys-to-results {
    $!screen.focus-on-results;
    self!show-footer;
}

#| give the preview pane the keys, and keep the footer's counter in step
method !move-keys-to-preview {
    $!screen.focus-on-preview;
    self!show-footer;
}

#| the hit behind a results line, if it is a file that can be opened
method !file-hit-at (Int $hit-index) {
    my $hit = @!hits[$hit-index];
    return unless $hit.defined;
    return if $hit.isa('JMP::Memory::Command');                 # a remembered command is not a file

    $hit.find-file-path if $hit.isa('JMP::File::HitLater');     # now is when its file is looked for
    return unless $hit.file-exists;
    return $hit;
}

#| show the chosen result in the preview pane, and move the keys there
method !preview-hit-at (Int $hit-index) {
    my $hit = self!file-hit-at($hit-index);

    if $hit { $!preview.show-hit($hit) }
    else    { $!preview.show-nothing   }

    self!move-keys-to-preview;
}

#| open the editor at a line of the file on show, then put the interface back
method !edit-at-line (Int $line-number) {
    $!preview.line-number = $line-number;
    return if $!is-editing;
    return unless $!preview.hit;

    $!is-editing = True;
    $!editor.edit($!title, $!preview.hit-under-cursor);
    $!screen.redraw-everything;
    $!screen.focus-on-preview;
    self!restore-chrome;
    $!is-editing = False;
}

#| show the help in the preview pane
method !show-help {
    $!preview.show-help(JMP::UI::Help.help-lines(self!verbs-on-offer));
    $!screen.focus-on-preview;
    self!restore-chrome;
}

#| a move of the cursor, in either pane, brings the footer's counter up to date
method !wire-cursor-counter {
    self!count-after-moves-in($!screen.results-pane);
    self!count-after-moves-in($!screen.preview-pane);
}

#| each move runs Terminal::UI's own action, then shows the footer again
method !count-after-moves-in ($pane) {
    for CURSOR-MOVES -> $move {
        $pane.on-sync(name => $move, action => -> { $pane."$move"(); self!show-footer });
    }
}

#| while a line is being typed, every key goes to the prompt
method !wire-typing {
    $!screen.results-pane.on-sync: input => -> $key { self!typed($key) };
}

method !typed ($key) {
    given $key {
        when 'Enter'           { self!run-what-was-typed }
        when 'Esc'             { self!stop-typing        }
        when 'Delete' | "\x08" { self!rub-out            }
        default                { self!type($key)         }
    }
}

#| start typing a line for a verb: the keys go to the results pane, which
#| takes them as text until Enter or Esc
method !start-typing (Str $verb) {
    $!screen.focus-on-results;
    $!prompt.open($verb);
    self!show-title;
    $!screen.take-keys-as-text;
}

#| Enter: find hits for the line and show them
method !run-what-was-typed {
    $!screen.take-keys-as-commands;
    my $found = self!load-results($!prompt.verb, $!prompt.text, $!screen.results-pane);
    $!prompt.close;

    return self!show-title unless $found;

    $!screen.redraw-everything;
    self!restore-chrome;
}

#| Esc: forget the line
method !stop-typing {
    $!screen.take-keys-as-commands;
    $!prompt.close;
    self!show-title;
}

method !rub-out {
    $!prompt.rub-out;
    self!show-title;
}

method !type ($key) {
    return unless $key.chars == 1;          # a named key, such as an arrow, types nothing
    $!prompt.type($key);
    self!show-title;
}

#| say which key does what, and what each of jmp's own actions is
method !wire-keys {
    self!bind-keys;

    $!screen.terminal.on-sync(|{
        'jmp-help'   => -> { self!show-help    },
        'jmp-quit'   => -> { $!screen.quit     },
        'jmp-escape' => -> { self!step-back    },
    });

    self!offer($_) for self!verbs-on-offer;
}

#| Right and Enter choose; Left goes back from the preview; l pages down.
#| Terminal::UI names the arrows Right and Left: CursorRight and CursorLeft
#| are kept for older versions of it.
method !bind-keys {
    my $terminal = $!screen.terminal;

    # keys that act on whichever pane has them
    $terminal.bind('pane',
        Right       => 'jmp-select',
        CursorRight => 'jmp-select',
        Enter       => 'select',
        Left        => 'jmp-left',
        CursorLeft  => 'jmp-left',
        PageUp      => 'page-up',
        l           => 'page-down',
        h           => 'jmp-help',
    );

    # One key stays on Terminal::UI's own `quit`, so its key loop knows
    # which key ends it. q and x leave at once, by jmp's own action. Esc
    # depends on where the keys are: see step-back.
    $terminal.bind(
        '?' => 'jmp-help',
        Q   => 'quit',
        q   => 'jmp-quit',
        x   => 'jmp-quit',
        X   => 'jmp-quit',
        Esc => 'jmp-escape',
    );
}

#| a verb on offer has its first letter as its key: i, o or t starts a
#| line being typed for it
method !offer (Str $verb) {
    my $action = 'jmp-' ~ $verb;
    my %key    = $verb.substr(0, 1) => $action;
    my %start  = $action => -> { self!start-typing($verb) };

    $!screen.terminal.bind(|%key);
    $!screen.terminal.on-sync(|%start);
}

#| Esc steps back: from the preview to the results, and from the results out of jmp
method !step-back {
    return $!screen.quit unless $!screen.preview-has-the-keys;
    self!move-keys-to-results;
}
