# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::File::Hit;

#| A remembered place: the file and line a jmp ended at.
unit class JMP::Memory::Hit is JMP::File::Hit;

#| how it reads in the results pane, set in under the command that led there
method render {
    my $place = '    ' ~ self.relative-path ~ ' (' ~ self.line-number ~ ')';
    return $place unless self.matching-text;
    return $place ~ ' ' ~ self.matching-text;
}
