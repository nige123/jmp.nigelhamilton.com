# Copyright Nige Ltd. Author: Nigel Hamilton.

#| jmp's sentences in English. Each is a template: a [-slot-] is filled in by
#| whoever asks for the sentence. The keys are grouped by the part of the
#| program that says them.
unit module JMP::Words::English;

my constant USAGE = q:to"USAGE";

    jmp - jump to files in your workflow

    Usage:

        jmp                                         -- show most recent jmps
        jmp in '[<search-terms> ...]'               -- search in files for matching lines
        jmp to <filename>                           -- locate a file anywhere in the filesystem
        jmp to <filename> <line-number>             -- jump to a specific line in a file
        jmp on '<command ...>'                      -- jump on files in command output

        # jmp on examples:
        jmp on tail /some.log                       -- files mentioned in log files
        jmp on ls                                   -- files in a directory
        jmp on find .                               -- files returned from find
        jmp on git status                           -- files in git
        jmp on perl test.pl                         -- Perl output and errors
        jmp on raku test.raku                       -- Raku output and errors

        jmp config                                  -- edit ~/.jmp config
        jmp help                                    -- show this help

        jmp edit <filename> [<line-number>]         -- start editing at a line number
        jmp edit <filename> '[<search-terms> ...]'  -- start editing at a matching line

    USAGE

my constant SENTENCES = %(

    # the command line
    'cli.usage'             => USAGE,
    'cli.version'           => 'jmp - version [-version-]',
    'cli.bad-count'         => 'invalid count for back: [-count-]',
    'cli.edit-needs-a-file' => 'edit requires at least a filename',
    'cli.to-needs-a-file'   => 'jmp to requires a filename',

    # a jmp as it is titled in the interface and remembered in the history
    'command.recent'        => 'jmp',
    'command.in'            => 'jmp in [-text-]',
    'command.on'            => 'jmp on [-text-]',
    'command.to'            => 'jmp to [-text-]',

    # the config file
    'config.no-such-key'    => 'key [-key-] does not exist in config file. Please add a value for [-key-] to [-config-file-]',

    # the footer: its key hints, then the version
    'footer.select'         => '[↑][↓] [←][→] select',
    'footer.in'             => '  [i]n search',
    'footer.on'             => '  [o]n cmd',
    'footer.to'             => '  [t]o file',
    'footer.help-and-quit'  => '  [h]elp  [q]uit',
    'footer.version'        => 'jmp v[-version-]',

    # the results and preview panes when there is nothing to show
    'results.none'          => '(no output lines)',
    'preview.none'          => 'No preview available for this entry.',

    # the preview pane before anything is previewed
    'welcome.preview'       => 'Press Right Arrow on a result to preview the file here.',
    'welcome.edit'          => 'Press Right Arrow again in this pane to open the editor.',
    'welcome.in'            => 'Press [i] to search in files for keywords.',
    'welcome.on'            => 'Press [o] to run a command and jump on its output.',
    'welcome.to'            => 'Press [t] to locate a file on the filesystem.',

    # the help shown in the preview pane
    'help.title'            => 'jmp help',
    'help.blank'            => '',
    'help.intro'            => 'Use arrow keys to move between results and preview, then open what is selected.',
    'help.open'             => 'Right / Enter  Open selected result or preview line',
    'help.back'             => 'Left           Return focus from preview to results',
    'help.move'             => 'Up / Down      Move selection',
    'help.page'             => 'PageUp / l     Page through content',
    'help.in'               => 'i              Search in files (jmp in ...)',
    'help.on'               => 'o              Jump on files in command output (jmp on ...)',
    'help.to'               => 't              Locate a file on the filesystem (jmp to ...)',
    'help.quit'             => 'q / x          Quit jmp',
    'help.help'             => 'h / ?          Show this help',
);

#| the sentence kept under a key, or nothing when there is none
our sub sentence-for (Str $key) {
    return SENTENCES{$key};
}
