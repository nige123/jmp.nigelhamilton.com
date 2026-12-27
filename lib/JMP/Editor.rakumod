# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Config;
use JMP::File::Hit;
use JMP::Memory;
use JMP::Settings;

#| Hands a place to the person's own editor and remembers the jmp. The editor
#| does the editing: jmp never changes a file itself.
unit class JMP::Editor;

# Settings get short names of their own here. Raku++ reads a full name such
# as JMP::Settings::PLAIN as a call when an operator follows it.
my constant SHELL-COULD-NOT-RUN = JMP::Settings::SHELL-COULD-NOT-RUN;

has JMP::Config $.config;
has JMP::Memory $.memory;

has Int $.last-status = 0;      # how the editor command last ended: 0 is well

#| Open the editor at a hit, and remember the jmp that led there. A hit
#| whose file is not there opens nothing and is not remembered; nor is a
#| jmp whose editor command could not be run. True when the editor opened.
#| An editor that opened and then ended badly still opened: that jmp is
#| remembered, and `ended-well` says how it went.
method edit ($jmp-command, JMP::File::Hit $hit --> Bool) {
    return False unless $hit.file-exists;
    return False unless self.edit-at-line($hit.absolute-path, $hit.line-number);

    $!memory.save($jmp-command, $hit);
    return True;
}

#| did the editor command last run end well?
method ended-well (--> Bool) {
    return $!last-status == 0;
}

#| run the person's editor command on a file, at a line; True unless the
#| shell could not run the command at all
method edit-at-line ($filename, $line-number = 1 --> Bool) {

    # jmp puts the double quotes round the filename, so a template in the
    # config file never has to (and a value there has its quotes taken off)
    my $editor-command = $!config.get('editor.command.template', {
        filename    => '"' ~ $filename ~ '"',
        line-number => $line-number,
    });

    # the interface has given the terminal back by now, so the editor is
    # run as it is and inherits a clean terminal
    my $ran = shell($editor-command);
    $!last-status = $ran.exitcode;
    return not so $!last-status == any(SHELL-COULD-NOT-RUN);
}

#| run the person's editor command on a file, from its first line
method edit-file ($filename --> Bool) {
    return self.edit-at-line($filename, 1);
}
