# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Every number jmp paces or limits itself by, and every fixed mark it draws.
#| Change one here and it changes everywhere it is used.
unit module JMP::Settings;

#| the file in the person's home that names their own tools
our constant CONFIG-FILE-NAME = '.jmp';

#| the file in the person's home that remembers their jmps
our constant HISTORY-FILE-NAME = '.jmp.hist';

#| how many entries the history keeps, and how many a bare `jmp` replays
our constant HISTORY-CAP = 500;

#| the share of the terminal's rows the results pane takes, as a percentage;
#| the preview takes the rest
our constant RESULTS-SHARE = 35;

#| the rows the frame spends on itself: its two borders and its dividers
our constant FRAME-ROWS = 6;

#| the rows the title and the footer take between them
our constant TITLE-AND-FOOTER-ROWS = 2;

#| the most lines of a file the preview loads, around the line it lands on
our constant PREVIEW-WINDOW = 400;

#| a tab in a matching line is shown as this many spaces
our constant TAB-WIDTH = 4;

#| the cursor that follows what is being typed in the title: a green half block
our constant PROMPT-CURSOR = "\e[32m▌\e[0m";
