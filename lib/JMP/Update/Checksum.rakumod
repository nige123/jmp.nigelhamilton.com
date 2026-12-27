# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Programs;
use JMP::Settings;

#| A file's sha256, as the system's own program says it: what tells a
#| released file from any other.
unit module JMP::Update::Checksum;

my constant CHECKSUM-TOOLS = JMP::Settings::CHECKSUM-TOOLS;

#| the sha256 of a file; '' when no program here can say it
sub sha256-of (IO::Path $file --> Str) is export {
    for CHECKSUM-TOOLS -> $tool {
        my ($ended, $said) = answer-of(|$tool.words, $file.Str);
        return first-word-of($said) if $ended == 0;
    }
    return '';
}

#| the first word of what a checksum program said, or of a checksum file:
#| the sum itself, before the name of the file
sub first-word-of (Str $said --> Str) is export {
    return ($said.words[0] // '').lc;
}
