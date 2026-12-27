# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Words;

#| The help: every key, shown in the preview pane. Only the choosing is
#| here; the sentences themselves are in JMP::Words. With every verb on
#| offer, all but its last line show at once in a terminal of 24 rows.
unit module JMP::UI::Help;

#| the help, with a line for each verb on offer
sub help-lines (@verbs) is export {
    my @lines = <intro blank move page go-in go-back>;
    @lines.append(@verbs);
    @lines.append(<help leave redraw>);

    return @lines.map({ phrase('help.' ~ $_) }).List;
}
