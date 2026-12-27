# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP;
use JMP::Terminal::Key;
use JMP::UI::Layout;

#| What the tests share: a terminal that plays a script of keys, so the
#| whole interface runs with no real terminal; a home folder of a test's
#| own, so no test touches the person's config, history or state; and the
#| one way every test runs the jmp command, so the same tests can run the
#| compiled file.
unit module JMPTest;

# The repo, worked out as the tests start: t/lib/JMPTest.rakumod is three
# levels down in it. A test may change folder afterwards, and a path that
# was not whole would then lead nowhere.
my constant REPO = $?FILE.IO.absolute.IO.parent.parent.parent;

#| the repo's own folder, whatever folder a test is working in
sub repo (--> IO::Path) is export {
    return REPO;
}

#| A stand-in for JMP::Terminal. It hands the interface the keys of a
#| script, one at a time, and keeps every screen it was asked to show.
class ScriptedTerminal is export {
    has Int $.rows    = 24;
    has Int $.columns = 80;
    has @.keys;                     # the script still to play
    has @.rows-shown;               # the last screen, row by row
    has @.screens;                  # every screen shown, oldest first
    has @.drawings;                 # every screen as it was drawn, colours and all
    has Int $.cursor-row    = 0;
    has Int $.cursor-column = 0;
    has Bool $.is-open = False;
    has Int $.times-given-back = 0;     # how often the terminal was handed back

    method is-a-terminal (--> Bool) { True }

    method open { $!is-open = True }

    method close {
        $!times-given-back++ if $!is-open;
        $!is-open = False;
    }

    method redraw-everything { }

    method next-keys {
        die 'the script ran out of keys before jmp finished' unless @!keys.elems;
        return (@!keys.shift,);
    }

    method show (@rows, Int $cursor-row, Int $cursor-column) {
        @!rows-shown    = @rows;
        $!cursor-row    = $cursor-row;
        $!cursor-column = $cursor-column;
        @!screens.push(self.screen);
        @!drawings.push(@rows.List);
    }

    #| the last screen as a person reads it: no colours, no trailing spaces
    method screen {
        return @!rows-shown.map({ without-colours($_).trim-trailing }).List;
    }

    #| the last screen as it was drawn, with its colours
    method drawing {
        return @!drawings[@!drawings.end].list;
    }

    #| a screen from earlier: 1 is the one before the last, 2 the one before that
    method screen-before (Int $how-many) {
        return @!screens[@!screens.end - $how-many].list;
    }

    #| a screen from earlier, as it was drawn
    method drawing-before (Int $how-many) {
        return @!drawings[@!drawings.end - $how-many].list;
    }

    #| the first screen shown that has some words on it; none when no screen had
    method first-screen-with (Str $words) {
        return (@!screens.first({ .join("\n").contains($words) }) // ()).list;
    }

    method !layout {
        return JMP::UI::Layout.new(
            rows    => $!rows,
            columns => $!columns,
        );
    }

    #| the title bar of the last screen
    method title-bar (--> Str) {
        return self.screen[0];
    }

    #| the rows of the results pane on the last screen
    method results {
        my $rows = self!layout.results-rows;
        return self.screen[1 .. $rows].List;
    }

    #| the line between the panes on the last screen
    method divider (--> Str) {
        return self.screen[1 + self!layout.results-rows];
    }

    #| the rows of the preview pane on the last screen
    method preview {
        my $layout = self!layout;
        my $first  = 2 + $layout.results-rows;
        return self.screen[$first .. $first + $layout.preview-rows - 1].List;
    }

    #| the status line of the last screen: the row under the preview
    method status-line (--> Str) {
        return self.screen[self!layout.status-row].trim;
    }

    #| the two rows of key hints at the foot of the last screen
    method hints {
        my $first = self!layout.status-row + 1;
        return self.screen[$first .. $first + 1].List;
    }
}

#| a row as a person reads it: with the words that set colours taken out
sub without-colours (Str $row --> Str) is export {
    return $row.subst(/ \e '[' <[0..9;?]>* <[a..zA..Z]> /, '', :g);
}

#| keys that do something, by name: press('down', 'enter')
sub press (*@names) is export {
    return @names.map({ JMP::Terminal::Key.named($_) }).List;
}

#| characters typed: type('hello')
sub type (Str $text) is export {
    return (JMP::Terminal::Key.typed($text),);
}

#| text pasted in, all at once
sub paste (Str $text) is export {
    return (JMP::Terminal::Key.pasted($text),);
}

#| A home folder of a test's own. Its config names an "editor" that
#| writes down the line and file it was sent to (in editor.log), and
#| search and locate tools that need nothing installed. jmp's state is
#| kept there too, with the welcome already played unless asked otherwise.
sub scratch-home (Bool :$is-welcomed = True, Str :$editor --> IO::Path) is export {
    my $home = scratch-folder();
    my $log  = $home.add('editor.log');
    $home.add('.jmp').spurt(qq:to"CONFIG");
        editor.command.template = { $editor // "echo [-line-number-] [-filename-] >> $log" }
        find.command.template   = grep -rn '[-search-terms-]' . | sort
        locate.command.template = find . -name '[-search-terms-]'
        CONFIG

    keep-state-in($home);
    welcome-has-played($home) if $is-welcomed;
    return $home;
}

#| Point jmp's state at a scratch home, and clear what a person may have
#| set for their own jmp. A test with two homes says which is in use.
sub keep-state-in (IO::Path $home) is export {
    %*ENV<XDG_STATE_HOME> = $home.add('state').Str;
    %*ENV<NO_COLOR>:delete;
    %*ENV<JMP_MOTION>:delete;
    %*ENV<JMP_LOG>:delete;
}

sub welcome-has-played (IO::Path $home) {
    my $state = $home.add('state').add('jmp');
    $state.mkdir;
    $state.add('welcomed').spurt("in a test\n");
}

#| what the "editor" of a scratch home was sent: a line for each time,
#| as `<line-number> "<file>"`
sub editor-was-sent (IO::Path $home) is export {
    my $log = $home.add('editor.log');
    return () unless $log.e;
    return $log.lines.List;
}

#| the log of a sitting, from a scratch home; '' when there is none
sub log-of (IO::Path $home --> Str) is export {
    my $log = $home.add('state').add('jmp').add('log');
    return $log.e ?? $log.slurp !! '';
}

#| Run jmp's interface on a script of keys until it finishes, and hand
#| back its terminal to look at. The script must end by leaving. With a
#| verb, it is `jmp in|on|to` and some words; with none, bare jmp.
sub jmp-with (@keys, IO::Path :$home!, Str :$verb = '', Str :$text = '', Int :$rows = 24, Int :$columns = 80) is export {
    my $*HOME    = $home;
    my $terminal = ScriptedTerminal.new(:@keys, :$rows, :$columns);
    my $command  = $verb eq '' ?? 'jmp' !! "jmp $verb $text";
    my $jmp      = JMP.new(:$command, :$terminal);

    given $verb {
        when 'in' { $jmp.search-in-files($text) }
        when 'on' { $jmp.find-files-in-command-output($text) }
        when 'to' { $jmp.locate-files($text) }
        default   { $jmp.recent-jmps(500) }
    }
    return $terminal;
}

#| every file under a folder, however deep, leaving out hidden ones
sub files-under (IO::Path $folder) is export {
    my @entries = $folder.dir.grep({ not .basename.starts-with('.') });
    return @entries.map({ .d ?? |files-under($_) !! $_ }).List;
}

#| a folder of its own for a test's files
sub scratch-folder (--> IO::Path) is export {
    # resolved, because the temporary folder can sit behind a link (macOS
    # keeps /var in /private/var), and jmp names a file by where it really is
    my $folder = $*TMPDIR.resolve.add('jmp-test-' ~ $*PID ~ '-' ~ (^1_000_000).pick);
    $folder.mkdir;
    return $folder;
}

#| remove a scratch folder and everything in it
sub remove-folder (IO::Path $folder) is export {
    remove-entry($_) for $folder.dir;
    $folder.rmdir;
}

sub remove-entry (IO::Path $entry) {
    return remove-folder($entry) if $entry.d;
    $entry.unlink;
}

#| Run the jmp command with a home folder of its own. JMP_TEST_BIN names
#| a compiled jmp to run in place of bin/jmp, so the suite can test the
#| file that ships.
sub jmp (*@args, IO::Path :$home) is export {
    my @command = %*ENV<JMP_TEST_BIN>
        ?? (%*ENV<JMP_TEST_BIN>,)
        !! ($*EXECUTABLE.Str, '-I', REPO.add('lib').Str, REPO.add('bin/jmp').Str);

    my %env = %*ENV;
    %env<HOME> = $home.Str with $home;

    # standard input is a closed pipe, never the terminal the tests are run
    # from. Closing it hands back the Proc: kept in a variable, because a
    # Proc that failed throws when it is thrown away.
    my $ran    = run |@command, |@args, :in, :out, :err, :%env;
    my $closed = $ran.in.close;
    my $out = $ran.out.slurp(:close);
    my $err = $ran.err.slurp(:close);
    return ($ran.exitcode, $out, $err);
}
