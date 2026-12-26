# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::Hit;
use JMP::File::HitLater;

#| Finds places to jump to: in a file, in many files, on the filesystem and
#| in the output of any command. The search and locate tools are the
#| person's own, named in the config file.
unit class JMP::Finder;

has $.config;

#| a hit at a line in a file; a line below 1 opens line 1
method find-line-in-file ($filename, $line-number) {
    return JMP::File::Hit.new(
        relative-path => $filename,
        absolute-path => $filename.IO.absolute,
        line-number   => $line-number < 1 ?? 1 !! $line-number,
    );
}

#| a hit at the first line of a file that holds the search terms. A file
#| with no such line, or one that cannot be read, opens at line 1.
method find-matching-line-in-file ($filename, $search-terms) {
    my $hit = self.find-line-in-file($filename, 1);
    return $hit unless $filename.IO.f;

    my $line-number = 0;
    for $filename.IO.lines -> $line {
        $line-number++;
        next unless $line.chomp.contains($search-terms);

        $hit.line-number   = $line-number;
        $hit.matching-text = $line;
        last;
    }
    return $hit;
}

#| every matching line in the files searched, each under a hit for its file
method find-in-files ($search-terms) {
    my $find-command = $!config.get('find.command.template', { :$search-terms });

    my @hits;
    my $previous-file = '';

    for self!output-lines-of($find-command) -> $line {
        my ($file-path, $line-number, $matching-text) = self!file-line-and-text-in($line);
        next unless $file-path.defined;

        @hits.push(self!hit-for-file($file-path)) if $file-path ne $previous-file;
        @hits.push(self!hit-for-line($file-path, $line-number, $matching-text));
        $previous-file = $file-path;
    }
    return @hits;
}

#| the file, the line number and the text in a `file:line:text` line of a
#| search tool's output; nothing for a line in any other shape. The first
#| `:number:` ends the file's name: the text after it may hold colons and
#| numbers of its own, such as a time.
method !file-line-and-text-in ($line) {
    return unless $line ~~ /^ (.*?) ':' (\d+) ':' (.*) $/;
    return (~$0, +$1, ~$2);
}

#| the hit that heads a file's matching lines in the results pane
method !hit-for-file ($file-path) {
    return JMP::File::Hit.new(
        relative-path => $file-path,
        absolute-path => $file-path.IO.absolute,
    );
}

#| the hit for one matching line: jumping to it lands on that line
method !hit-for-line ($file-path, $line-number, $matching-text) {
    return JMP::File::Hit.new(
        relative-path => $file-path,
        absolute-path => $file-path.IO.absolute,
        line-number   => $line-number,
        matching-text => $matching-text,
    );
}

#| every file the locate tool finds for a name
method find-files-on-filesystem ($search-terms) {
    my $locate-command = $!config.get('locate.command.template', { :$search-terms });
    return self!hits-to-look-into-later(self!output-lines-of($locate-command));
}

#| a hit for every line a command prints, on standard output or standard
#| error, in the order the lines happened
method find-files-in-command-output ($command) {
    my $proc   = run '/bin/sh', '-c', $command, :out, :merge;
    my $output = $proc.out.slurp(:enc('utf8-c8'));
    return self!hits-to-look-into-later(self!lines-of($output));
}

#| run a command and give back the lines of its standard output. Its
#| standard error is read and dropped, after standard output, so the search
#| tool cannot write over the interface.
method !output-lines-of ($command) {
    my $proc  = run '/bin/sh', '-c', $command, :out, :err;
    my @lines = $proc.out.lines(:enc('utf8-c8'));
    $proc.err.slurp;
    return @lines;
}

#| the lines of some output: its line ends made the same, and the newline
#| that ends it dropped
method !lines-of (Str $output) {
    my $text = $output.subst("\r\n", "\n", :g);
    $text = $text.chop if $text.ends-with("\n");
    return $text.split("\n").List;
}

#| a hit for each line, whose file is looked for only when the person asks
#| to see the line
method !hits-to-look-into-later (@lines) {
    return @lines.map({ JMP::File::HitLater.new(text-to-match => $_) }).Array;
}
