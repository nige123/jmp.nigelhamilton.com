# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::HitLater;
use JMP::Memory::Command;
use JMP::Settings;
use JMP::Terminal::Key;
use JMP::UI::Help;
use JMP::UI::Keymap;
use JMP::UI::Keys;
use JMP::UI::Log;
use JMP::UI::Pane;
use JMP::UI::Preview;
use JMP::UI::Prompt;
use JMP::UI::Screen;
use JMP::Words;

#| The interface: it takes each key and has its deed done. It shows hits
#| in the results pane, previews the one the person chooses, and hands
#| the line they choose there to the editor. From inside it they can ask
#| for more: jmp in, jmp on and jmp to.
#|
#| The keys are in one of four places: the `results`, the `preview`, the
#| `help` (shown in the preview pane), or `typing` a line in the title bar.
unit class JMP::UI;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant WAITING-MARK = JMP::Settings::WAITING-MARK;

# a remembered jmp that can be asked for again from here: its verb and its words
my constant CAN-BE-ASKED-AGAIN = /^ 'jmp' \s+ ( 'in' | 'on' | 'to' ) \s+ ( \S .* ) $/;

has $.title  is rw = '';        # the jmp on show: `jmp in ...`, `jmp on ...`
has $.editor is required;
has @.hits;

# what the person can ask for from inside the interface. Each takes what
# was typed and gives back hits; one that is left out is not offered.
has $.searcher;                 # jmp in
has $.outputer;                 # jmp on
has $.locater;                  # jmp to

#| the terminal: JMP::Terminal, or a stand-in with the same methods
has $.terminal is required;

#| is the interface drawn in colour?
has Bool $.uses-colour = True;

#| where each key and each change of the screen is written down
has JMP::UI::Log $.log = JMP::UI::Log.new;

#| A jmp to run as the interface opens: its verb and its words. The
#| interface is on show, saying that it is waiting, before the tool runs.
has Str $.verb-to-run = '';
has Str $.text-to-run = '';

has JMP::UI::Pane    $!results = JMP::UI::Pane.new;
has JMP::UI::Preview $!preview = JMP::UI::Preview.new;
has JMP::UI::Prompt  $!prompt  = JMP::UI::Prompt.new;
has JMP::UI::Screen  $!screen;
has JMP::UI::Keys    $!keys;

has Str  $!place        = 'results';    # where the keys are
has Str  $!remark       = '';           # what the status line says
has Bool $!has-finished = False;

submethod TWEAK {
    $!screen = JMP::UI::Screen.new(
        terminal    => $!terminal,
        uses-colour => $!uses-colour,
        results     => $!results,
        preview     => $!preview,
        prompt      => $!prompt,
    );
    $!keys = JMP::UI::Keys.new(
        terminal        => $!terminal,
        draw-the-screen => { self!draw },
        stop-at-once    => { self!stop-at-once },
    );
    self!show-hits(@!hits);
}

# ------------------------------------------------------------ the main loop

#| Take the terminal, take keys until the person leaves, and give the
#| terminal back. If jmp itself fails, the terminal is given back first.
method run {
    $!terminal.open;
    $!log.note('opens ' ~ $!terminal.columns ~ 'x' ~ $!terminal.rows);

    self!start-with-what-was-asked;
    self!act-on($!keys.next-key) until $!has-finished;

    $!terminal.close;
    $!log.note('leaves');

    CATCH {
        default { self!stop-after($_) }
    }
}

#| run the jmp the interface was opened for; or, with nothing to show,
#| say so
method !start-with-what-was-asked {
    return self!remark-on-nothing-to-show if $!verb-to-run eq '';
    return self!ask($!verb-to-run) if $!text-to-run eq '';      # a verb alone: its words are typed here
    self!find-and-show($!verb-to-run, $!text-to-run);
}

method !remark-on-nothing-to-show {
    self!remark-on('remark.no-jmps-yet') unless @!hits.elems;
}

#| one key: a line being typed takes it, or it does its deed
method !act-on (JMP::Terminal::Key $key) {
    $!remark = '';
    return self!take-paste($key.text) if $key.is-paste;
    return self!type($key.text) if $key.is-text and $!place eq 'typing';
    return if $key.name eq 'unknown';       # a key the terminal has and jmp has no name for

    my $name = self!name-of($key);
    my $deed = deed-for($!place, $name);
    $!log.key(self!name-to-log($key, $deed), $!place, $deed);
    return self!remark-on('remark.does-nothing', key => $name) if $deed eq '';

    self."$deed"();
}

#| A key's name. A typed letter is a key by its own name: `i`, `q`. What
#| was typed straight after it goes back to wait its turn, so `ifoo` typed
#| ahead asks for a search and then types foo into it.
method !name-of (JMP::Terminal::Key $key --> Str) {
    return $key.name unless $key.is-text;

    $!keys.put-back($key.text.substr(1));
    return $key.text.substr(0, 1);
}

#| A letter is logged only when it is a key that does something: any
#| other is something typed, and what is typed is never written down.
method !name-to-log (JMP::Terminal::Key $key, Str $deed --> Str) {
    return 'typed' if $key.is-text and $deed eq '';
    return $key.is-text ?? $key.text.substr(0, 1) !! $key.name;
}

# ----------------------------------------------------- moving within a pane

method move-up     { self!pane-with-the-keys.move-by(-1) }
method move-down   { self!pane-with-the-keys.move-by(1)  }
method page-up     { self!pane-with-the-keys.move-by(-self!rows-with-the-keys) }
method page-down   { self!pane-with-the-keys.move-by(self!rows-with-the-keys)  }
method go-to-first { self!pane-with-the-keys.go-to-first }
method go-to-last  { self!pane-with-the-keys.go-to-last  }

method !pane-with-the-keys {
    return $!results if $!place eq 'results';
    return $!preview.pane;
}

#| how many rows the pane with the keys has: what a page moves by
method !rows-with-the-keys (--> Int) {
    return $!screen.layout.results-rows if $!place eq 'results';
    return $!screen.layout.preview-rows;
}

# ---------------------------------------------------- going in, going back

#| Right or Enter goes in: from a result to its preview, and from a line
#| of the preview to the editor
method go-in {
    return self!open-the-editor if $!place eq 'preview';
    self!preview-the-chosen-hit;
}

#| Left or Esc goes back one level: from the preview, or the help, to the results
method go-back {
    $!place = 'results';
}

#| show the chosen result's file in the preview pane, and move the keys
#| there. A result that is no file keeps the keys, and says why.
method !preview-the-chosen-hit {
    my $hit = self!chosen-hit;
    return self!remark-on('remark.nothing-to-preview') without $hit;
    return self!offer-to-ask-again($hit) if $hit ~~ JMP::Memory::Command;

    $hit.find-file-path if $hit ~~ JMP::File::HitLater;        # now is when its file is looked for
    return self!remark-on('remark.names-no-file') unless $hit.file-exists;

    $!preview.show-hit($hit);
    $!place = 'preview';
}

#| the hit the results' cursor is on; none when there are no results
method !chosen-hit {
    return Nil unless @!hits.elems;
    return @!hits[$!results.cursor];
}

#| A remembered command is not run on a keypress: it could be any
#| command. It is put in the title bar, ready to run with Enter.
method !offer-to-ask-again (JMP::Memory::Command $command) {
    my $asked = $command.jmp-command.match(CAN-BE-ASKED-AGAIN);
    return self!remark-on('remark.cannot-ask-again') unless $asked;

    self!ask(~$asked[0], ~$asked[1]);
}

#| Hand the line the cursor is on to the person's editor. The terminal is
#| theirs while the editor runs; afterwards the file is read again, since
#| it may have changed.
method !open-the-editor {
    my $hit = $!preview.hit-under-cursor;
    return self!back-from-a-file-that-has-gone unless $hit.file-exists;

    $!terminal.close;
    my $has-opened = $!editor.edit($!title, $hit);
    $!terminal.open;

    $!log.note('editor ' ~ ($has-opened ?? 'opened' !! 'could not be run'));
    self!remark-on-the-editor($has-opened);
    $!preview.read-again;
    self!back-from-a-file-that-has-gone unless $!preview.shows-a-file;
}

#| An editor that could not be run, or that ended badly, is remarked on
#| with what to do. Its own words went by on the other screen.
method !remark-on-the-editor (Bool $has-opened) {
    return self!remark-on('remark.editor-failed') unless $has-opened;
    return if $!editor.ended-well;
    self!remark-on('remark.editor-ended-badly', status => $!editor.last-status);
}

#| the file on show is no longer there: there is no line to be on, so the
#| keys go back to the results
method !back-from-a-file-that-has-gone {
    $!preview.show-nothing;
    $!place = 'results';
    self!remark-on('remark.file-has-gone');
}

# --------------------------------------------------- asking for another jmp

method ask-in { self!ask('in') }
method ask-on { self!ask('on') }
method ask-to { self!ask('to') }

#| start typing a line for a verb in the title bar
method !ask (Str $verb, Str $text = '') {
    return self!remark-on('remark.not-on-offer', :$verb) without self!finder-for($verb);

    $!prompt.open($verb, $text);
    $!place = 'typing';
}

#| add to the line being typed. The log says that something was typed,
#| and never what.
method !type (Str $text) {
    $!log.key('typed', $!place, 'type');
    $!prompt.type($text);
}

#| a paste goes into the line being typed; anywhere else it is not taken
#| for keys, and jmp says where it belongs
method !take-paste (Str $text) {
    return self!remark-on-a-paste-with-no-line unless $!place eq 'typing';

    $!log.key('pasted', $!place, 'type');
    $!prompt.type($text);
}

method !remark-on-a-paste-with-no-line {
    $!log.key('pasted', $!place, '');
    self!remark-on('remark.paste-needs-a-line');
}

method rub-out {
    $!prompt.rub-out;
}

#| Esc: forget the line
method stop-typing {
    $!prompt.close;
    $!place = 'results';
}

#| Enter: find hits for the line and show them
method run-what-was-typed {
    my $verb = $!prompt.verb;
    my $text = $!prompt.text.trim;
    self.stop-typing;
    return if $text eq '';

    self!find-and-show($verb, $text);
}

#| Run a verb's tool on some words and show what it finds. The title and
#| a waiting mark are on show before the tool runs, so a slow one is never
#| a wait that nothing explains.
method !find-and-show (Str $verb, Str $text) {
    $!title = phrase('command.' ~ $verb, :$text);
    self!show-that-jmp-is-waiting($verb);

    my @found = self!finder-for($verb).($text);
    $!remark  = '';
    self!show-hits(@found);
    self!remark-on('remark.nothing-found') unless @found.elems;
}

#| the waiting mark stands where the answer will arrive: in the results pane
method !show-that-jmp-is-waiting (Str $verb) {
    @!hits = ();
    $!results.take((WAITING-MARK,));
    $!preview.show-nothing;
    $!place = 'results';
    self!remark-on('remark.waiting-' ~ $verb);
    self!draw;
}

#| put these hits in the results pane in place of what was there
method !show-hits (@hits) {
    @!hits = @hits;
    $!results.take(@!hits.map({ .render }));
    $!preview.show-nothing;
    $!place = 'results';
}

#| the routine that finds hits for a verb, if that verb is on offer
method !finder-for (Str $verb) {
    given $verb {
        when 'in' { return $!searcher }
        when 'on' { return $!outputer }
        when 'to' { return $!locater  }
    }
    return Nil;
}

#| the verbs on offer, in the order the hints and the help list them
method !verbs-on-offer {
    return <in on to>.grep({ self!finder-for($_).defined }).List;
}

# ------------------------------------------------------- the help, leaving

#| show the help in the preview pane, and move the keys there
method show-help {
    $!preview.show-help(help-lines(self!verbs-on-offer));
    $!place = 'help';
}

#| draw the whole screen again, for when something else has written on it
method redraw {
    $!terminal.redraw-everything;
}

#| leave jmp: the main loop ends after this key
method leave {
    $!has-finished = True;
}

#| The terminal closed, or jmp was told to stop: there is nobody to ask.
method !stop-at-once {
    $!terminal.close;
    $!log.note('told to stop');
    exit 1;
}

#| jmp itself has failed: give the terminal back, then let the failure be seen
method !stop-after ($failure) {
    $!terminal.close;
    $!log.note('fails');
    $failure.rethrow;
}

# ----------------------------------------------------------------- drawing

method !remark-on (Str $key, *%slots) {
    $!remark = phrase($key, |%slots);
}

method !draw {
    $!screen.draw(
        title   => self!title-on-show,
        counter => self!counter,
        place   => $!place,
        remark  => $!remark,
        hints   => hints-for($!place, self!verbs-on-offer, typing => $!prompt.verb),
    );
    $!log.shows("place=$!place results={self!counter} preview={self!preview-in-brief}");
}

#| the title bar's words: the line being typed, or else the jmp on show
method !title-on-show (--> Str) {
    return $!prompt.line if $!prompt.is-open;
    return $!title;
}

#| where the results' cursor is among the hits: `current/total`
method !counter (--> Str) {
    return '0/0' unless @!hits.elems;
    return ($!results.cursor + 1) ~ '/' ~ @!hits.elems;
}

#| what the preview shows, for the log: never the file's name
method !preview-in-brief (--> Str) {
    return 'file:' ~ $!preview.line-number ~ '/' ~ $!preview.pane.line-count if $!preview.shows-a-file;
    return $!preview.shows-something ?? 'help' !! 'nothing';
}
