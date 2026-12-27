# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP;
use JMP::CLI::Update;
use JMP::Settings;
use JMP::Terminal;
use JMP::Version;
use JMP::Welcome::Player;
use JMP::Words;

#| The command line: which command was asked for, and what answers it.
unit module JMP::CLI;

# a whole number, as a count of jmps or a line number is typed
my constant WHOLE-NUMBER = /^ <[+-]>? \d+ $/;

# the exit status for a command line jmp could not make sense of
my constant NOT-UNDERSTOOD = 2;

#| run jmp with a command line's words
sub run-jmp (@words) is export {
    my $command = @words.elems ?? @words[0] !! '';
    my @rest    = @words.elems > 1 ?? @words[1 .. @words.end] !! ();

    given $command {
        when ''                    { show-recent-jmps(@words, @rest)  }
        when 'back'                { show-recent-jmps(@words, @rest)  }
        when 'config'              { edit-config(@words)              }
        when 'edit'                { edit(@words, @rest)              }
        when 'in'                  { jmp-in(@words, @rest)            }
        when 'to'                  { jmp-to(@words, @rest)            }
        when 'on'                  { jmp-on(@words, @rest)            }
        when 'welcome'             { play-the-welcome-again()         }
        when 'update'              { update-jmp()                     }
        when 'version'             { say-the-version()                }
        when '--version'           { say-the-version()                }
        when 'help'                { say phrase('cli.usage')          }
        when '--help' | '-h' | '-?' { say phrase('cli.usage')         }
        default                    { jmp-on-a-command(@words)         }
    }
}

#| jmp itself, for a command line. The command line as typed is what
#| `jmp edit` and `jmp to <file> <line>` remember; the commands that open
#| the interface tidy it to `jmp in|on|to ...`.
sub jmp-for (@words, Str $command = 'jmp ' ~ @words.join(' ')) {
    return JMP.new(:$command);
}

sub say-the-version {
    say phrase('cli.version', version => JMP::Version::VERSION);
}

#| bare jmp, and jmp back: show the most recent jmps, or the last so many
sub show-recent-jmps (@words, @rest) {
    my $count = @rest.elems ?? @rest[0] !! JMP::Settings::HISTORY-CAP;
    stop-with(phrase('cli.bad-count', :$count)) unless $count ~~ WHOLE-NUMBER;

    jmp-for(@words, phrase('command.recent')).recent-jmps(+$count);
}

#| jmp config: edit ~/.jmp to set the editor and search commands
sub edit-config (@words) {
    my $jmp = jmp-for(@words);
    answer-for-the-editor($jmp, $jmp.edit-config, $jmp.config.config-file.Str);
}

#| jmp edit: start editing at a line number, or at a matching line
sub edit (@words, @rest) {
    stop-with(phrase('cli.edit-needs-a-file')) unless @rest.elems;

    my $filename = @rest[0];
    my @after    = @rest.elems > 1 ?? @rest[1 .. @rest.end] !! ();
    my $jmp      = jmp-for(@words);

    answer-for-the-editor($jmp, $jmp.edit-file-as-asked($filename, @after), $filename);
}

#| After the editor: when it did not open, or opened and ended badly, say
#| so in a line with what to do next, and end with 1.
sub answer-for-the-editor (JMP $jmp, Bool $has-opened, Str $filename) {
    return stop-with(why-nothing-opened($filename)) unless $has-opened;
    return if $jmp.editor.ended-well;
    stop-with(phrase('cli.editor-ended-badly', status => $jmp.editor.last-status));
}

#| why the editor did not open: there is no such file, or its command
#| could not be run
sub why-nothing-opened (Str $filename --> Str) {
    return phrase('cli.no-such-file', :$filename) unless $filename.IO.f;
    return phrase('cli.editor-failed');
}

#| jmp in: search in files for matching lines
sub jmp-in (@words, @rest) {
    my $search-terms = @rest.join(' ').trim;
    jmp-for(@words, phrase('command.in', text => $search-terms)).search-in-files($search-terms);
}

#| jmp to: locate a file, or jump to a line number in it
sub jmp-to (@words, @rest) {
    stop-with(phrase('cli.to-needs-a-file')) unless @rest.elems;

    my $filename    = @rest[0];
    my $line-number = line-number-after(@rest);
    return edit-at-a-line(@words, $filename, $line-number) if $line-number > 0;

    jmp-for(@words, phrase('command.to', text => $filename)).locate-files($filename);
}

#| jmp to <file> <line>: straight to the editor, at that line
sub edit-at-a-line (@words, Str $filename, Int $line-number) {
    my $jmp = jmp-for(@words);
    answer-for-the-editor($jmp, $jmp.edit-file($filename, $line-number), $filename);
}

#| the line number that follows a filename, or 0 when what follows is not
#| one: anything else after the filename is ignored
sub line-number-after (@rest --> Int) {
    return 0 if @rest.elems < 2;
    return 0 unless @rest[1] ~~ WHOLE-NUMBER;
    return +@rest[1];
}

#| jmp on: jump on the files found in a command's output; with no
#| command, the jmp history
sub jmp-on (@words, @rest) {
    my $command = @rest.join(' ').trim;
    return show-recent-jmps(@words, ()) if $command eq '';

    jmp-for(@words, phrase('command.on', text => $command)).find-files-in-command-output($command);
}

#| The older way to say it: a command with no `on` before it. A word that
#| starts with a dash is no command of jmp's and none to run either.
sub jmp-on-a-command (@words) {
    return stop-with(phrase('cli.usage'), NOT-UNDERSTOOD) if @words[0].starts-with('-');
    jmp-on(@words, @words);
}

#| jmp welcome: play the welcome again, and go back to the shell
sub play-the-welcome-again {
    my $terminal = JMP::Terminal.new;
    stop-with(phrase('cli.needs-a-terminal')) unless $terminal.is-a-terminal;

    $terminal.open;
    my $fits = welcome-fits($terminal);
    play-the-welcome($terminal, uses-colour => (%*ENV<NO_COLOR> // '') eq '') if $fits;
    $terminal.close;
    stop-with(welcome-needs-room()) unless $fits;
}

#| the complaint about a window too small for the welcome
sub welcome-needs-room (--> Str) {
    return phrase(
        'cli.welcome-needs-room',
        rows    => JMP::Settings::WELCOME-FEWEST-ROWS,
        columns => JMP::Settings::WELCOME-FEWEST-COLUMNS,
    );
}

#| stop with a complaint on standard error
sub stop-with (Str $complaint, Int $status = 1) {
    note $complaint;
    exit $status;
}
