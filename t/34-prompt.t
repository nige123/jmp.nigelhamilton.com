# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::Settings;
use JMP::UI::Prompt;

plan 11;

my $cursor = JMP::Settings::PROMPT-CURSOR;
my $prompt = JMP::UI::Prompt.new;

nok $prompt.is-open, 'nothing is being typed to begin with';

$prompt.open('in');
ok $prompt.is-open, 'opening the prompt starts a line';
is $prompt.verb, 'in', 'the line is for the verb it was opened with';
is $prompt.line, 'jmp in ' ~ $cursor, 'an empty line shows the verb and the cursor';

$prompt.type($_) for <p a r s e x>;
is $prompt.text, 'parsex', 'typed characters are added to the line';

$prompt.rub-out;
is $prompt.text, 'parse', 'rubbing out takes the last character off';
is $prompt.line, 'jmp in parse' ~ $cursor, 'the line shows what was typed';

$prompt.rub-out for 1..10;
is $prompt.text, '', 'rubbing out an empty line leaves it empty';

$prompt.open('to');
$prompt.type('x');
$prompt.open('on');
is $prompt.line, 'jmp on ' ~ $cursor, 'opening again starts a fresh line';

$prompt.type('l');
$prompt.close;
nok $prompt.is-open, 'closing the prompt stops the typing';
is $prompt.text, '', 'and forgets what was typed';
