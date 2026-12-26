# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Settings;

#| How the terminal's rows are shared out between the panes.
unit class JMP::UI::Layout;

#| the rows for the results pane and for the preview pane, in a terminal
#| with this many rows: the results take their share, the preview the
#| rest, and each keeps at least one row
method pane-heights (Int $terminal-rows) {
    my $rows-to-share = $terminal-rows - JMP::Settings::FRAME-ROWS - JMP::Settings::TITLE-AND-FOOTER-ROWS;
    return (1, 1) if $rows-to-share < 2;

    my $share        = ($terminal-rows * JMP::Settings::RESULTS-SHARE) div 100;
    my $results-rows = max(1, min($share, $rows-to-share - 1));

    return ($results-rows, $rows-to-share - $results-rows);
}

#| the rows for the results pane inside a frame that has this many rows to
#| give its panes. The preview takes whatever the others leave, and keeps
#| at least one row.
method results-rows-in-frame (Int $frame-rows) {
    my ($results-rows) = self.pane-heights($frame-rows + JMP::Settings::FRAME-ROWS);
    my $most           = $frame-rows - JMP::Settings::TITLE-AND-FOOTER-ROWS - 1;

    return max(1, min($results-rows, $most));
}
