# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Words;

#| What the preview pane says when it is not showing a file: the hints it
#| starts with, and the help. Only the choosing is here; the sentences
#| themselves are in JMP::Words.
unit class JMP::UI::Help;

#| the hints the preview pane starts with
method welcome-lines {
    return <preview edit in on to>.map({ phrase('welcome.' ~ $_) }).List;
}

#| the help, with a line for each verb on offer
method help-lines (@verbs) {
    my @lines = <title blank intro blank open back move page>;
    @lines.append(@verbs);
    @lines.append(<quit help>);

    return @lines.map({ phrase('help.' ~ $_) }).List;
}
