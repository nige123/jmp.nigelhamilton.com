# Copyright Nige Ltd. Author: Nigel Hamilton.

#| The version of jmp: said by `jmp version` and in the help.
unit module JMP::Version;

our constant VERSION = '57';

#| Is a version newer than another? Each is numbers, the first counting
#| most: 2 is newer than 1, 1.10 than 1.9, and 1.1 than 1.
sub is-newer (Str $version, Str :$than --> Bool) is export {
    my @ours   = numbers-in($version);
    my @theirs = numbers-in($than);

    for ^max(@ours.elems, @theirs.elems) -> $part {
        my $ours   = @ours[$part]   // 0;
        my $theirs = @theirs[$part] // 0;
        next if $ours == $theirs;
        return $ours > $theirs;
    }
    return False;
}

sub numbers-in (Str $version) {
    return $version.comb(/\d+/).map({ +$_ }).List;
}
