# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Every number jmp paces or limits itself by, and every fixed mark it draws.
#| Change one here and it changes everywhere it is used.
unit module JMP::Settings;

# --- the person's own files ---

#| the file in the person's home that names their own tools
our constant CONFIG-FILE-NAME = '.jmp';

#| the file in the person's home that remembers their jmps
our constant HISTORY-FILE-NAME = '.jmp.hist';

#| how many entries the history keeps, and how many a bare `jmp` replays
our constant HISTORY-CAP = 500;

#| a history file that cannot be read is kept under its name with this on
#| the end, and jmp starts a new one
our constant UNREADABLE-SUFFIX = '.unreadable';

#| jmp keeps what it remembers about a machine in this folder of the
#| person's state directory: that the welcome has played, and its log
our constant STATE-FOLDER  = 'jmp';
our constant WELCOMED-FILE = 'welcomed';
our constant LOG-FILE      = 'log';

#| the text of the line a jmp ended on is remembered up to this many characters
our constant MATCHING-TEXT-CAP = 200;

#| the log starts again once it is bigger than this many bytes
our constant LOG-CAP-BYTES = 200_000;

# --- the screen ---

#| the rows the title bar, the line between the panes and the status line take
our constant TITLE-ROWS   = 1;
our constant DIVIDER-ROWS = 1;
our constant STATUS-ROWS  = 1;

#| the rows of key hints at the foot of the screen: always two, so that
#| nothing above them moves when the hints change
our constant HINT-ROWS = 2;

#| a terminal shorter than this drops the key hints and keeps the panes
our constant FEWEST-ROWS-WITH-HINTS = 10;

#| a key hint narrower than this says too little, so fewer are shown
our constant NARROWEST-HINT = 13;

#| the screen is shared out for at least this many columns of hints, so a
#| place with few hints lays them out as a place with many does
our constant USUAL-HINT-COLUMNS = 4;

#| the share of the terminal's rows the results pane takes, as a percentage;
#| the preview takes the rest
our constant RESULTS-SHARE = 35;

#| the size a terminal is taken to be when it will not say
our constant USUAL-ROWS    = 24;
our constant USUAL-COLUMNS = 80;

#| a tab runs to the next stop, and the stops are this many columns apart
our constant TAB-WIDTH = 4;

#| what stands in for a control character in a line on show, so that a
#| file or a command's output can never draw on the screen itself
our constant CONTROL-MARK = '·';

#| what goes round a remark on the status line
our constant REMARK-OPENS  = '[ ';
our constant REMARK-CLOSES = ' ]';

#| the gap at each end of the title bar, and between its parts
our constant TITLE-MARGIN = '  ';

#| what the line between the panes is drawn with, and how much of it
#| stands before the name of what is on show
our constant DIVIDER-MARK = '─';
our constant DIVIDER-LEAD = 2;

#| what stands for the start of a name that is too long for its room
our constant CUT-SHORT = '...';

#| what stands where the answer will arrive, while jmp waits for a tool
our constant WAITING-MARK = '···';

# --- other programs ---

#| how a shell says it could not run a command at all: it was found but
#| may not be run, or it was not found
our constant SHELL-COULD-NOT-RUN = (126, 127);

#| what parts the folders of the path a command is looked for along
our constant PATH-SEPARATOR = ':';

#| how a program that was not there to run is said to have ended
our constant NOT-RUN = -1;

# --- updating ---

#| where the files of jmp's latest release are
our constant RELEASES-URL = 'https://github.com/nige123/jmp.nigelhamilton.com/releases/latest/download';

#| the variable that names another place to update from: a mirror, or a
#| folder of files as file:///..., which is how the tests update
our constant UPDATE-VARIABLE = 'JMP_UPDATE_FROM';

#| The file released for each system, by what `uname -s` and `uname -m`
#| say. Every jmp already installed fetches its update by these names:
#| they never change.
our constant RELEASED-FILES = %(
    'Linux x86_64'  => 'jmp-linux-x86_64',
    'Darwin arm64'  => 'jmp-macos-universal',
    'Darwin x86_64' => 'jmp-macos-universal',
);

#| a released file's sha256 is beside it, in a file with this ending
our constant CHECKSUM-ENDING = '.sha256';

#| the new file is fetched to beside the old, with this ending, so that
#| putting it in place is one rename and never half done
our constant NEW-FILE-ENDING = '.new';

#| the programs that say a file's sha256, tried in order: Linux has the
#| first, macOS the second
our constant CHECKSUM-TOOLS = ('sha256sum', 'shasum -a 256');

#| the program that fetches, and how long it may take, in seconds: to
#| reach the release, and in all
our constant FETCHER              = 'curl';
our constant FETCH-CONNECT-WITHIN = 15;
our constant FETCH-WITHIN         = 600;

#| where Linux says which file a running program is
our constant LINUX-OWN-FILE = '/proc/self/exe';

#| a file anyone may run and only its owner may change
our constant RUNS-FOR-ALL = 0o755;

#| back to the start of the line, and wipe it: how one line of progress
#| is written over, and then cleared away
our constant WIPE-THE-LINE = "\r\e[2K";

# --- the keys ---

#| the most bytes read from the keyboard at once: room for a long paste
our constant KEY-CHUNK-BYTES = 4096;

#| how long a read waits for a key, in tenths of a second, before jmp looks
#| up to see whether the terminal has changed size or it was told to stop
our constant IDLE-TENTHS = 1;

#| this many failed reads in a row mean the terminal has gone away
our constant READS-TO-GIVE-UP-AFTER = 50;

#| a paste that pauses on its way is waited for through this many idle
#| waits (two seconds) before what has arrived is taken as all of it
our constant PASTE-WAITS = 20;

# --- the welcome ---

#| The welcome, in milliseconds from its start. The dot of the j is a
#| jumper: it hops in, and each letter of the name appears as the dot
#| lands on it. Then it jumps back to rest on the j. The strapline is
#| typed a character at a time, the keys to know are shown, and the
#| welcome waits for a key until it has run its length.
our constant WELCOME-HOPS-START      = 300;
our constant WELCOME-HOP-TAKES       = 450;
our constant WELCOME-CHARACTER-EVERY = 30;
our constant WELCOME-KEYS-AFTER      = 1400;    # after the dot has landed
our constant WELCOME-ENDS-AT         = 12000;

#| with motion turned down, the whole welcome is shown still for this long
our constant WELCOME-STILL = 6000;

#| how high a hop goes, in rows above where it started
our constant HOP-HEIGHT = 2.5;

#| once it is home the dot beats: lit for this long, then in jmp's green
#| for as long
our constant DOT-BEATS = 500;

#| what is lit in the name, the dot and the arrow, is drawn in this:
#| bold, in the terminal's own bright white
our constant WELCOME-LIT = "\e[1;97m";

#| The greens that run through the name, from the 256 colours every
#| terminal has. Each is a band this many columns wide, and the bands
#| move along a column in this many milliseconds.
our constant SHEEN      = ("\e[38;5;28m", "\e[38;5;34m", "\e[38;5;40m", "\e[38;5;46m", "\e[38;5;40m", "\e[38;5;34m");
our constant SHEEN-BAND = 3;
our constant SHEEN-STEP = 90;

#| the smallest window the welcome is played in
our constant WELCOME-FEWEST-ROWS    = 18;
our constant WELCOME-FEWEST-COLUMNS = 50;

#| the deeds whose keys the welcome shows, two to a row, each in a column this wide
our constant WELCOME-DEEDS      = <move preview ask-in leave>;
our constant WELCOME-KEY-COLUMN = 20;

# --- what the terminal is told ---

our constant REVERSE   = "\e[7m";
our constant UNDERLINE = "\e[4m";
our constant PLAIN     = "\e[0m";

#| jmp's green: the title bar, the keys in the hints, what the status line
#| says and the line the cursor is on are drawn in inverse green, the
#| terminal's own green with the screen's colour for the words. Where
#| colour is not wanted they are drawn in reverse.
our constant GREEN = "\e[7;32m";

#| The cursor's line in a pane that does not have the keys: white on grey,
#| so that the green is only ever where the keys are. Where colour is not
#| wanted it is underlined.
our constant GREY = "\e[97;48;5;240m";

#| the other screen, so the person's shell comes back as they left it; no
#| wrapping at the right edge, so a wide row is cut and never spills; and
#| pasted text arrives marked as a paste, so it is never taken for keys
our constant ENTER-SCREEN = "\e[?1049h\e[?7l\e[?2004h";
our constant LEAVE-SCREEN = "\e[?2004l\e[?7h\e[?1049l";

our constant HIDE-CURSOR  = "\e[?25l";
our constant SHOW-CURSOR  = "\e[?25h";
our constant CLEAR-SCREEN = "\e[2J";
our constant CLEAR-ROW    = "\e[2K";
