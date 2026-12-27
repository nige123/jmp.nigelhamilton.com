# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Programs;
use JMP::Settings;
use JMP::Update::Checksum;

#| jmp's latest release: which of its files is for this system, the
#| sha256 it gives for a file, and the fetching of one.
unit class JMP::Update::Release;

my constant RELEASES-URL         = JMP::Settings::RELEASES-URL;
my constant UPDATE-VARIABLE      = JMP::Settings::UPDATE-VARIABLE;
my constant RELEASED-FILES       = JMP::Settings::RELEASED-FILES;
my constant CHECKSUM-ENDING      = JMP::Settings::CHECKSUM-ENDING;
my constant FETCHER              = JMP::Settings::FETCHER;
my constant FETCH-CONNECT-WITHIN = JMP::Settings::FETCH-CONNECT-WITHIN;
my constant FETCH-WITHIN         = JMP::Settings::FETCH-WITHIN;

#| where its files are: a URL with no / at its end
has Str $.from = RELEASES-URL;

#| the release to update from: the one JMP_UPDATE_FROM names, or jmp's own
method to-update-from {
    my $named = (%*ENV{UPDATE-VARIABLE} // '').trim;
    return self.new if $named eq '';
    return self.new(from => $named);
}

#| is the program that fetches here to run?
method can-fetch (--> Bool) {
    return program-on-the-path(FETCHER).defined;
}

#| this system, as it names itself: Linux x86_64, Darwin arm64
method this-system (--> Str) {
    my ($, $kernel)  = answer-of('uname', '-s');
    my ($, $machine) = answer-of('uname', '-m');
    return ($kernel.trim, $machine.trim).join(' ');
}

#| the name of the file released for this system; '' when there is none
method file-for-this-system (--> Str) {
    return RELEASED-FILES{self.this-system} // '';
}

#| the sha256 the release gives for one of its files; '' when the release
#| cannot be read
method checksum-of (Str $name --> Str) {
    my ($ended, $said) = answer-of(|self!fetching($name ~ CHECKSUM-ENDING));
    return '' unless $ended == 0;
    return first-word-of($said);
}

#| fetch one of its files to a place; True when it is all there
method fetch (Str $name, IO::Path $to --> Bool) {
    my ($ended, $) = answer-of(|self!fetching($name), '--output', $to.Str);
    return $ended == 0;
}

#| The command that fetches a file: quiet, failing when the file is not
#| there, following where the release sends it, and giving up in time.
method !fetching (Str $name) {
    return (
        FETCHER,
        '--fail', '--silent', '--show-error', '--location',
        '--connect-timeout', FETCH-CONNECT-WITHIN.Str,
        '--max-time', FETCH-WITHIN.Str,
        $!from ~ '/' ~ $name,
    );
}
