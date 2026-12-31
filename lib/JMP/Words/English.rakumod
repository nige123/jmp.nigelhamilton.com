# Copyright Nige Ltd. Author: Nigel Hamilton.

#| jmp's sentences in English. Each is a template: a [-slot-] is filled in by
#| whoever asks for the sentence. The keys are grouped by the part of the
#| program that says them.
unit module JMP::Words::English;

my constant USAGE = q:to"USAGE";

    jmp - find it, jump to it, edit it, with the tools you already use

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
        jmp welcome                                 -- play the welcome again
        jmp update                                  -- replace jmp with its latest release
        jmp version                                 -- show the version
        jmp help                                    -- show this help

        jmp edit <filename> [<line-number>]         -- start editing at a line number
        jmp edit <filename> '[<search-terms> ...]'  -- start editing at a matching line

    USAGE

my constant SENTENCES = %(

    # the command line
    'cli.usage'               => USAGE,
    'cli.version'             => 'jmp - version [-version-]',
    'cli.bad-count'           => 'invalid count for back: [-count-]',
    'cli.edit-needs-a-file'   => 'edit requires at least a filename',
    'cli.to-needs-a-file'     => 'jmp to requires a filename',
    'cli.no-such-file'        => 'There is no file named [-filename-] here. To locate one, run: jmp to [-filename-]',
    'cli.editor-failed'       => 'The editor command could not be run. To change it, run: jmp config',
    'cli.editor-ended-badly'  => 'The editor ended with status [-status-]. To change its command, run: jmp config',
    'cli.needs-a-terminal'    => 'The welcome plays in a terminal. Run it there: jmp welcome',
    'cli.welcome-needs-room'  => 'The welcome needs a window of [-rows-] rows and [-columns-] columns. Make this one bigger, then run: jmp welcome',

    # `jmp update`: the screen, and then what can go wrong, each with what to do
    'update.title'            => 'jmp update: this is version [-version-]',
    'update.fetching'         => 'fetching [-name-] ...',
    'update.row.was'          => 'was        version [-version-]',
    'update.row.now'          => 'now        version [-version-]',
    'update.row.file'         => 'file       [-file-]',
    'update.row.checked'      => 'checked    it is the file released, by its sha256, and it runs here',
    'update.updated'          => 'jmp is now version [-version-]. Find it. Jump to it. Edit it.',
    'update.already-latest'   => 'jmp is already its latest release, version [-version-]. Nothing to do.',
    'update.kept'             => 'Left as it is: this jmp is version [-version-] and not the file released, and the latest release, version [-latest-], is no newer.',
    'update.failed'           => 'jmp update: [-complaint-]',
    'update.runs-from-source'   => 'this jmp runs from its source, so there is no file to replace: update it the way it was installed, with zef or git pull',
    'update.needs-curl'         => 'curl is not on the path: install curl, then jmp update',
    'update.needs-sha256'       => 'neither sha256sum nor shasum is on the path: install one, then jmp update',
    'update.no-file-for-system' => 'no file of jmp is released for [-system-]: build it from its source, as the README says',
    'update.cannot-write'       => 'jmp may not write in [-folder-]: run it with the right to, as in sudo jmp update',
    'update.cannot-reach'       => 'the latest release could not be read at [-from-]: check the network, then jmp update',
    'update.cannot-fetch'       => '[-name-] could not be fetched, so jmp is as it was: check the network, then jmp update',
    'update.checksum-differs'   => 'the file fetched is not the file released (its sha256 differs), so jmp is as it was: jmp update tries again',
    'update.does-not-run'       => 'the latest release does not run on this system, so jmp is as it was: build it from its source, as the README says',
    'update.cannot-replace'     => 'the new file could not be put at [-file-], so jmp is as it was',

    # a jmp as it is titled in the interface and remembered in the history
    'command.recent'          => 'jmp',
    'command.in'              => 'jmp in [-text-]',
    'command.on'              => 'jmp on [-text-]',
    'command.to'              => 'jmp to [-text-]',

    # the config file
    'config.no-such-key'      => 'key [-key-] does not exist in config file. Please add a value for [-key-] to [-config-file-]',

    # the key hints at the foot of the screen: each key as it is labelled...
    'key.move'                => '↑↓',
    'key.preview'             => '→',
    'key.edit'                => '→',
    'key.go-back'             => '←',
    'key.ask-in'              => 'i',
    'key.ask-on'              => 'o',
    'key.ask-to'              => 't',
    'key.show-help'           => '?',
    'key.leave'               => 'q',
    'key.run-in'              => 'Enter',
    'key.run-on'              => 'Enter',
    'key.run-to'              => 'Enter',
    'key.stop-typing'         => 'Esc',

    # ...and a word or two for what it does
    'hint.move'               => 'Move',
    'hint.preview'            => 'Preview',
    'hint.edit'               => 'Edit',
    'hint.go-back'            => 'Results',
    'hint.ask-in'             => 'In files',
    'hint.ask-on'             => 'On output',
    'hint.ask-to'             => 'To a file',
    'hint.show-help'          => 'Help',
    'hint.leave'              => 'Quit',
    'hint.run-in'             => 'Search',
    'hint.run-on'             => 'Run',
    'hint.run-to'             => 'Locate',
    'hint.stop-typing'        => 'Cancel',

    # the line between the panes: what the preview shows, and where in it
    'preview.help'            => 'jmp [-version-] help',
    'preview.where'           => 'line [-line-] of [-lines-]',

    # what jmp remarks on the status line
    'remark.no-jmps-yet'      => 'No jmps to show yet',
    'remark.nothing-found'    => 'Nothing found',
    'remark.waiting-in'       => 'Searching in files',
    'remark.waiting-on'       => 'Running the command',
    'remark.waiting-to'       => 'Locating files',
    'remark.does-nothing'     => '[-key-] does nothing here',
    'remark.nothing-to-preview' => 'There is nothing here to preview',
    'remark.names-no-file'    => 'That line names no file to preview',
    'remark.cannot-ask-again' => 'That jmp cannot be asked for again from here',
    'remark.file-has-gone'    => 'That file is no longer there',
    'remark.editor-failed'    => 'The editor command could not be run. To change it, run: jmp config',
    'remark.editor-ended-badly' => 'The editor ended with status [-status-]. To change its command, run: jmp config',
    'remark.not-on-offer'     => 'jmp [-verb-] is not on offer here',
    'remark.paste-needs-a-line' => 'Nothing was pasted: a paste goes into a line being typed',

    # the welcome, shown the first time jmp opens its interface
    'welcome.strapline'       => 'Find it. Jump to it. Edit it.',
    'welcome.first-step'      => 'Press any key to start',

    # the help shown in the preview pane
    'help.intro'              => 'Choose a result, preview its file, and open it in your editor at a line.',
    'help.blank'              => '',
    'help.move'               => 'Up / Down           Move the cursor',
    'help.page'               => 'PageUp / PageDown   Move a page; Home and End go to the first and last line',
    'help.go-in'              => 'Right / Enter       Go in: preview a result, then edit at the line chosen',
    'help.go-back'            => 'Left / Esc          Go back to the results; Esc from the results leaves jmp',
    'help.in'                 => 'i                   Search in files (jmp in ...)',
    'help.on'                 => 'o                   Jump on files in command output (jmp on ...)',
    'help.to'                 => 't                   Locate a file on the filesystem (jmp to ...)',
    'help.help'               => 'h / ?               Show this help',
    'help.leave'              => 'q / x / Ctrl-C      Leave jmp',
    'help.redraw'             => 'Ctrl-L              Draw the screen again',
);

#| the sentence kept under a key, or nothing when there is none
our sub sentence-for (Str $key) {
    return SENTENCES{$key};
}
