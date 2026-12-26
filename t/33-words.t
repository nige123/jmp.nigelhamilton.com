# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::Words;

plan 7;

is phrase('cli.to-needs-a-file'), 'jmp to requires a filename', 'a sentence is asked for by its key';
is phrase('cli.bad-count', count => 'lots'), 'invalid count for back: lots', 'a slot is filled in';
is phrase('cli.version', version => '54'), 'jmp - version 54', 'the version line names the version';
is phrase('command.in', text => 'parser grammar'), 'jmp in parser grammar', 'a jmp is titled by its verb and what was typed';
is phrase('command.on', text => 'echo [-text-]'), 'jmp on echo [-text-]', 'what fills a slot is not read as a template again';

ok phrase('cli.usage').contains('jmp to <filename> <line-number>'), 'the usage is a sentence too';

throws-like { phrase('no.such-key') }, Exception,
    message => /'no words for' .* 'no.such-key'/,
    'a key with no sentence names itself';
