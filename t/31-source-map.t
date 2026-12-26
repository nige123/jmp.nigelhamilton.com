# Copyright Nige Ltd. Author: Nigel Hamilton.

# SOURCE-MAP.md says where to go to change a thing.  This keeps it true:
# every path it names is in the repo, and every source file in the repo
# is named in it.  What it cannot check is that a line says the right
# thing about its file: a reviewer reads that.
use v6;
use Test;

plan 3;

# Where this repo's source lives.  Add a directory here when one appears.
my @source-dirs = <lib bin dev rakupp>;

my $repo = $*PROGRAM.parent.parent;             # this file lives in t/
my $map  = $repo.add('SOURCE-MAP.md');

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

#| A word in backticks is a path when it has a slash and starts with
#| something at the top of the repo: `lib/JMP/Finder.rakumod` is one,
#| `jmp to <file> <line>` and `~/.jmp` are not.
sub is-a-path-here (Str $word) {
    return False unless $word.contains('/');

    my $top = $word.split('/')[0];
    return False if $top eq '';
    return $repo.add($top).e;
}

unless $map.e {
    flunk 'the repo has a SOURCE-MAP.md at its root';
    skip-rest 'there is no map to check';
    exit;
}

my @quoted = $map.slurp.comb(/ '`' <-[`]>+ '`' /).map({ .substr(1, .chars - 2) }).unique;
my @paths  = @quoted.grep({ is-a-path-here($_) });
my %mapped = @paths.map({ $_ => True });

my @not-here = @paths.grep({ not $repo.add($_).e });
is @not-here.elems, 0, 'every path the map names is in the repo'
    or diag "named in SOURCE-MAP.md and not here:\n  " ~ @not-here.join("\n  ");

my @source;
for @source-dirs -> $dir {
    @source.append(files-under($repo.add($dir)));
}

my @unmapped = @source.grep({ not %mapped{$_} });
is @unmapped.elems, 0, 'every source file is in the map'
    or diag "here and not in SOURCE-MAP.md (one line each, under Every module):\n  " ~ @unmapped.join("\n  ");

ok @source.elems > 0, 'and there is source to map';
