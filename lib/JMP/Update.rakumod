# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Programs;
use JMP::Settings;
use JMP::Update::Checksum;
use JMP::Update::Outcome;
use JMP::Update::Release;
use JMP::Version;
use JMP::Words;

#| `jmp update`: jmp replaces its own file with the latest release's. The
#| new file is fetched to beside the old, and is put in its place only
#| once it is known to be the file released (by its sha256), to run here,
#| and to be newer. Until then, and whenever anything fails, the old file
#| is as it was.
unit class JMP::Update;

my constant NEW-FILE-ENDING = JMP::Settings::NEW-FILE-ENDING;
my constant RUNS-FOR-ALL    = JMP::Settings::RUNS-FOR-ALL;

has JMP::Update::Release $.release;     # where the new file comes from
has $.file;                             # jmp's own file; none when jmp runs from its source
has Str $.version;                      # the version of this jmp
has &.tell = sub ($words) { };          # is told what slow thing is being done, as it starts

has Str $!name   = '';                  # the released file for this system
has Str $!latest = '';                  # the version the new file says it is
has $!new-file;                         # the new file, until it is put in place

#| update jmp, and say how it ended
method run (--> JMP::Update::Outcome) {
    my $obstacle = self!obstacle-to-starting;
    return self!failed($obstacle) if $obstacle;

    my $released = $!release.checksum-of($!name);
    return self!failed(phrase('update.cannot-reach', from => $!release.from)) unless $released;
    return self!ended('already-latest') if $released eq sha256-of($!file);

    my $fault = self!fault-in-the-new-file($released);
    return self!given-up(self!failed($fault)) if $fault;
    return self!given-up(self!ended('kept')) unless is-newer($!latest, than => $!version);
    return self!given-up(self!failed(phrase('update.cannot-replace', file => $!file.Str))) unless self!put-in-place;

    return self!ended('updated');
}

# ------------------------------------------------------------- the steps

#| what stops an update before anything is fetched; '' when nothing does
method !obstacle-to-starting (--> Str) {
    return phrase('update.runs-from-source') without $!file;
    return phrase('update.needs-curl') unless $!release.can-fetch;

    $!name = $!release.file-for-this-system;
    return phrase('update.no-file-for-system', system => $!release.this-system) unless $!name;
    return phrase('update.cannot-write', folder => $!file.parent.Str) unless $!file.parent.w;
    return phrase('update.needs-sha256') unless sha256-of($!file);
    return '';
}

#| Fetch the new file and prove it: that it is the file released, and
#| that it runs here and says its version. What is wrong with it; '' when
#| nothing is.
method !fault-in-the-new-file (Str $released --> Str) {
    $!new-file = ($!file.Str ~ NEW-FILE-ENDING).IO;
    &!tell(phrase('update.fetching', name => $!name));

    return phrase('update.cannot-fetch', name => $!name) unless $!release.fetch($!name, $!new-file);
    return phrase('update.checksum-differs') unless sha256-of($!new-file) eq $released;

    $!new-file.chmod(RUNS-FOR-ALL);
    $!latest = version-said-by($!new-file);
    return phrase('update.does-not-run') unless $!latest;
    return '';
}

#| the new file takes the old one's place, in one step
method !put-in-place (--> Bool) {
    return (try rename($!new-file, $!file)).so;
}

#| the update is not to be: the new file goes, and the old one stays
method !given-up (JMP::Update::Outcome $outcome) {
    $!new-file.unlink if $!new-file.e;
    return $outcome;
}

# ------------------------------------------------------------ how it ended

method !ended (Str $happened) {
    return JMP::Update::Outcome.new(
        happened => $happened,
        was      => $!version,
        latest   => $!latest,
        file     => $!file.Str,
    );
}

method !failed (Str $complaint) {
    return JMP::Update::Outcome.new(
        happened  => 'failed',
        was       => $!version,
        complaint => $complaint,
    );
}

#| The version a file of jmp says it is, asked with `jmp version`: the
#| last word of what it says. '' when it does not run.
sub version-said-by (IO::Path $file --> Str) {
    my ($ended, $said) = answer-of($file.Str, 'version');
    return '' unless $ended == 0;
    return $said.words.tail // '';
}
