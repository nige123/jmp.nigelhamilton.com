# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::Hit;

#| A line of a command's output that may name a file. The file is looked for
#| later, when the person asks to see the line: most lines are never chosen.
unit class JMP::File::HitLater is JMP::File::Hit;

has $.text-to-match is rw;

#| how tools say where something happened. Each pattern captures a file and
#| a line number; the first that names a file that is there wins.
#| Patterns for other languages are welcome here.
method !file-and-line-patterns {
    return (
        # Perl:  at SomePerl.pl line 12
        / at \s+ (\S+) \s+ 'line' \s+ (\d+) /,

        # Raku:  at SomeRaku.raku:12
        / at \s+ (<-[\s:]>+) ':' (\d+) /,

        # Raku:  at SomeRaku.raku (Some::Raku):12
        / at \s+ (<-[\s:]>+) \s* '(' \S+ ')' ':' (\d+) /,

        # Raku:  at /Some/Module.rakumod (Some::Module) line 12
        / at \s+ (<-[\s:]>+) \s* '(' \S+ ')' \s+ 'line' \s+ (\d+) /,
    );
}

#| look in the text for a file that is there, and the line to open it at
method find-file-path {
    return if self.file-exists;
    return if self!finds-a-file-and-line;
    self!finds-a-file-alone;
}

#| is there a file and a line, said the way a tool says them?
method !finds-a-file-and-line {
    for self!file-and-line-patterns -> $pattern {
        my $found = $!text-to-match.match($pattern);
        next unless $found;
        return True if self!settles-on(~$found[0], +$found[1]);
    }
    return False;
}

#| is one of the words a file? The first that is wins, at line 1.
method !finds-a-file-alone {
    for $!text-to-match.words -> $word {
        return True if self!settles-on($word, 1);
    }
    return False;
}

#| take this file and line as the place, if the file is there
method !settles-on (Str() $file-path, Int() $line-number) {
    return False unless $file-path.IO.e;
    return False unless $file-path.IO.f;

    self.relative-path = $file-path;
    self.absolute-path = $file-path.IO.absolute;
    self.line-number   = $line-number < 1 ?? 1 !! $line-number;     # a line below 1 opens line 1
    self.matching-text = $!text-to-match;

    return True;
}

method render {
    return $!text-to-match;
}

submethod TWEAK {
    $!text-to-match = self!without-colour-codes(self!without-control-characters($!text-to-match));
}

#| the text with its control characters gone, tabs and line ends kept
#| (comb and grep, not a regex conjunction: it runs the same on Rakudo and Raku++)
method !without-control-characters (Str $text) {
    return $text.comb.grep({
        $_ eq "\t" | "\n" | "\r" or .uniprop ne 'Cc'
    }).join;
}

#| the text without what is left of a colour code once its escape character
#| has gone: `[31m`, `[0m`
method !without-colour-codes (Str $text) {
    return $text.subst(/'[' <[0..9;]>* 'm'/, '', :g);
}
