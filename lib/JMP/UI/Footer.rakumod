# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Version;
use JMP::Words;

#| The footer line: where the cursor is, what the keys do, and the version.
unit class JMP::UI::Footer;

#| the version, at the right of the footer
method version-text {
    return phrase('footer.version', version => JMP::Version::VERSION);
}

#| the key hints in the middle of the footer, with one for each verb on offer
method actions-text (@verbs) {
    my @hints = 'select';
    @hints.append(@verbs);
    @hints.append('help-and-quit');

    return @hints.map({ phrase('footer.' ~ $_) }).join;
}

#| the cursor counter at the left of the footer: `current/total`, counted from 1
method position-text (Int $index, Int $total) {
    return '0/0' if $total < 1;

    my $current = max(1, min($index + 1, $total));
    return "$current/$total";
}

#| the whole line in three zones: the counter at the left, the actions
#| centred, the version at the right. The actions give way first when
#| space runs short; then only the version is left.
method render-line (Str $position, Str $actions, Str $version, Int $width) {
    my $room-left = $width - $position.chars - $version.chars;

    # no room for the counter, a space and the version: the version alone
    return self!fit-to-width($version, $width) if $room-left < 1;

    # no room for the actions: the slack sits between the counter and the version
    return $position ~ (' ' x $room-left) ~ $version if $room-left <= 2;

    return $position ~ ' ' ~ self!centred($actions, $room-left - 2) ~ ' ' ~ $version;
}

#| text cut short or padded out on the right, to exactly a width
method !fit-to-width (Str $text, Int $width) {
    return $text.substr(0, $width) if $text.chars > $width;
    return $text ~ (' ' x ($width - $text.chars));
}

#| text in the middle of a width, cut short when it is too long for it
method !centred (Str $text, Int $width) {
    my $shown   = $text.chars > $width ?? $text.substr(0, $width) !! $text;
    my $padding = $width - $shown.chars;
    my $before  = $padding div 2;

    return (' ' x $before) ~ $shown ~ (' ' x ($padding - $before));
}
