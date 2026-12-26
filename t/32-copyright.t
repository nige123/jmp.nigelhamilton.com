# Copyright Nige Ltd. Author: Nigel Hamilton.

# Every file starts with its copyright notice: on its first line, or on its
# second when the first is a `#!` line.  Markdown carries it as a comment.
use v6;
use Test;

my $repo   = $*PROGRAM.parent.parent;           # this file lives in t/
my $notice = 'Copyright Nige Ltd. Author: Nigel Hamilton.';

# Files that are left as they are, and why.
my %left-alone = (
    'rakupp/Input.rakumod'   => "Terminal::UI's own file with one change: not jmp's to claim",
    't/invariant-5.rakutest' => "its first lines are iz4's, and the owner's review mark",
    't/data/1.txt'           => 'a fixture: its bytes are what the tests read',
);

#| every file under a directory, as a path from the repo's root
sub files-under (IO::Path $top) {
    my @to-visit = $top;
    my @files;
    while @to-visit {
        for @to-visit.shift.dir -> $entry {
            next if $entry.basename.starts-with('.');
            if $entry.d { @to-visit.push($entry) }
            else        { @files.push($entry)    }
        }
    }
    return @files.map({ .relative($repo) }).sort.List;
}

#| the line that should carry the notice: the first, or the one after a `#!`
sub notice-line (Str $path) {
    my @lines = $repo.add($path).lines;
    return '' unless @lines.elems;
    return @lines[0] unless @lines[0].starts-with('#!');
    return @lines[1] // '';
}

my @files = <README.md CHANGES.md SOURCE-MAP.md>;
for <lib bin dev rakupp t> -> $dir {
    @files.append(files-under($repo.add($dir)));
}

my @ours = @files.grep({ not %left-alone{$_}:exists });

plan @ours.elems + 1;

for @ours -> $path {
    ok notice-line($path).contains($notice), "$path starts with the copyright notice";
}

ok @ours.elems > 20, 'and there are files to check';
