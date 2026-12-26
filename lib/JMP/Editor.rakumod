# Copyright Nige Ltd. Author: Nigel Hamilton.

use JMP::Config;
use JMP::File::Hit;
use JMP::Memory;

#| Hands a place to the person's own editor and remembers the jmp. The editor
#| does the editing: jmp never changes a file itself.
unit class JMP::Editor;

has JMP::Config $.config;
has JMP::Memory $.memory;

#| open the editor at a hit, and remember the jmp that led there.
#| A hit whose file is not there opens nothing and is not remembered.
method edit ($jmp-command, JMP::File::Hit $hit) {
    return unless $hit.file-exists;

    self.edit-at-line($hit.absolute-path, $hit.line-number);
    $!memory.save($jmp-command, $hit);
}

#| run the person's editor command on a file, at a line
method edit-at-line ($filename, $line-number = 1) {

    # jmp puts the double quotes round the filename, so a template in the
    # config file never has to (and a value there has its quotes taken off)
    my $editor-command = $!config.get('editor.command.template', {
        filename    => '"' ~ $filename ~ '"',
        line-number => $line-number,
    });

    # the interface has given the terminal back by now, so the editor is
    # run as it is and inherits a clean terminal
    shell($editor-command);
}

#| run the person's editor command on a file, from its first line
method edit-file ($filename) {
    self.edit-at-line($filename, 1);
}
