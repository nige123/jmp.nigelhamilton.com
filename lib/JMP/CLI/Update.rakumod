# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;
use JMP::Update;
use JMP::Update::Outcome;
use JMP::Update::OwnFile;
use JMP::Update::Release;
use JMP::Version;
use JMP::Words;

#| `jmp update` on the command line: the screen it shows. The title comes
#| first; while the new file is fetched one line under it says so, on a
#| terminal only, and is wiped; then what happened, and a last line that
#| says how things stand. What went wrong is one line on standard error.
unit module JMP::CLI::Update;

my constant WIPE-THE-LINE = JMP::Settings::WIPE-THE-LINE;

#| update jmp and show how it went; ends jmp, with 1 when it failed
sub update-jmp is export {
    my $on-a-terminal = $*OUT.t;
    say '' if $on-a-terminal;                   # a blank row above, and one below: air
    say phrase('update.title', version => JMP::Version::VERSION);

    my $outcome = JMP::Update.new(
        release => JMP::Update::Release.to-update-from,
        file    => (runs-as-its-own-file() ?? own-file() !! IO::Path),
        version => JMP::Version::VERSION,
        tell    => ($on-a-terminal ?? &show-on-one-line !! &say-nothing),
    ).run;
    print WIPE-THE-LINE if $on-a-terminal;

    stop-over($outcome) if $outcome.has-failed;
    say '';
    .say for what-happened($outcome);
    say '' if $on-a-terminal;
}

#| the rows of the screen, and the line that says how things stand
sub what-happened (JMP::Update::Outcome $outcome) {
    given $outcome.happened {
        when 'updated' { return rows-of-an-update($outcome) }
        when 'kept'    { return (phrase('update.kept', version => $outcome.was, latest => $outcome.latest),) }
        default        { return (phrase('update.already-latest', version => $outcome.was),) }
    }
}

sub rows-of-an-update (JMP::Update::Outcome $outcome) {
    return (
        phrase('update.row.was',     version => $outcome.was),
        phrase('update.row.now',     version => $outcome.latest),
        phrase('update.row.file',    file    => $outcome.file),
        phrase('update.row.checked'),
        '',
        phrase('update.updated',     version => $outcome.latest),
    );
}

#| the update failed: say why and what to do, in one line, and stop
sub stop-over (JMP::Update::Outcome $outcome) {
    note phrase('update.failed', complaint => $outcome.complaint);
    exit 1;
}

#| what is being done, on one line that the next thing said writes over
sub show-on-one-line ($words) {
    print WIPE-THE-LINE ~ $words;
    $*OUT.flush;
}

sub say-nothing ($words) { }
