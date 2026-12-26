# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP;
use JMP::Settings;
use JMP::Version;
use JMP::Words;

#| The command line: which command was asked for, and what answers it.
unit module JMP::CLI;

sub USAGE is export {
    say phrase('cli.usage');
}

# the command line as typed is what `jmp edit` and `jmp to <file> <line>`
# remember; the commands that open the interface tidy it to `jmp in|on|to ...`
my $jmp = JMP.new(command => 'jmp ' ~ join(' ', @*ARGS));

#| stop with a one-line error on standard error
sub usage-error (Str $message) {
    note $message;
    exit 1;
}

#| show recent jmps
multi sub MAIN ('back', Int $last-n-jmps = JMP::Settings::HISTORY-CAP) is export {
    $jmp.command = phrase('command.recent');
    $jmp.recent-jmps($last-n-jmps);
}

#| a count that is not a number
multi sub MAIN ('back', $count) is export {
    usage-error(phrase('cli.bad-count', :$count));
}

#| edit the ~/.jmp config to set the editor and search commands
multi sub MAIN ('config') is export {
    $jmp.edit-config;
}

#| edit needs a file
multi sub MAIN ('edit') is export {
    usage-error(phrase('cli.edit-needs-a-file'));
}

#| start editing at a line number
multi sub MAIN ('edit', $filename, Int $line-number = 1) is export {
    $jmp.edit-file($filename, $line-number);
}

#| start editing at a matching line
multi sub MAIN ('edit', $filename, *@search-terms) is export {
    $jmp.edit-file-at-matching-line($filename, @search-terms.join(' '));
}

#| show the current version
multi sub MAIN ('version', *@) is export {
    say phrase('cli.version', version => JMP::Version::VERSION);
}

#| show this help
multi sub MAIN ('help', *@) is export {
    USAGE();
}

#| jmp in - search in files for matching lines
multi sub MAIN ('in', *@search-terms) is export {
    my $search-terms = @search-terms.join(' ').trim;
    $jmp.command = phrase('command.in', text => $search-terms);
    $jmp.search-in-files($search-terms);
}

#| jmp to needs a file
multi sub MAIN ('to') is export {
    usage-error(phrase('cli.to-needs-a-file'));
}

#| jmp to - locate a file, or jump to a line number in it
multi sub MAIN ('to', $filename, *@rest) is export {
    my $line-number = line-number-in(@rest);
    return $jmp.edit-file($filename, $line-number) if $line-number > 0;

    $jmp.command = phrase('command.to', text => $filename);
    $jmp.locate-files($filename);
}

#| the line number that follows a filename, or 0 when what follows is not
#| one: anything else after the filename is ignored
sub line-number-in (@rest) {
    return 0 unless @rest.elems;
    return 0 unless @rest[0] ~~ /^ <[+-]>? \d+ $/;
    return +@rest[0];
}

#| jmp on files found in command output
multi sub MAIN ('on', *@command-args) is export {
    jmp-on(@command-args.join(' ').trim);
}

#| the older way to say it: a command with no `on` before it
multi sub MAIN (*@command-args) is export {
    jmp-on(@command-args.join(' ').trim);
}

#| show the lines a command prints; with no command, the jmp history
sub jmp-on (Str $command) {
    return MAIN('back') unless $command;

    $jmp.command = phrase('command.on', text => $command);
    $jmp.find-files-in-command-output($command);
}
