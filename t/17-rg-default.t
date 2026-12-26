# Copyright Nige Ltd. Author: Nigel Hamilton.

use v6;
use lib 'lib';

use Test;
use JMP::Config;
use JMP::Finder;

plan 10;

my $test-home = $*TMPDIR.add("jmp-config-test-$*PID");
$test-home.mkdir unless $test-home.IO.e;

temp $*HOME = $test-home;

my $config = JMP::Config.new;
my $find-template = $config.get('find.command.template');

is(
    $find-template,
    q[rg --line-number --with-filename --no-heading --color never '[-search-terms-]'],
    'default config uses ripgrep with stable file:line:text output'
);

my $rendered = $config.get('find.command.template', { 'search-terms' => 'needle' });
ok($rendered.starts-with('rg '), 'rendered search command uses rg');
like($rendered, /'--line-number'/, 'rendered search command keeps line numbers');
like($rendered, /'--with-filename'/, 'rendered search command keeps filenames');
like($rendered, /'--no-heading'/, 'rendered search command disables headings');
like($rendered, /'--color never'/, 'rendered search command disables ANSI color');

class FakeConfig {
    method get ($key, %params) {
        return q[printf '%s\n' 't/data/1.txt' '1:wrong-heading-style-match' 't/data/1.txt:1:the real match'];
    }
}

my @hits = JMP::Finder.new(config => FakeConfig.new).find-in-files('ignored');

is(@hits.elems, 2, 'finder ignores ripgrep heading-style lines without filenames');
is-deeply(
    @hits.map({ .relative-path, .line-number, .matching-text }).Array,
    [('t/data/1.txt', 1, ''), ('t/data/1.txt', 1, 'the real match')],
    'finder keeps only valid file:line:text results'
);

# a matching line may hold colons and numbers of its own, such as a time
class ClockConfig {
    method get ($key, %params) {
        return q[printf '%s\n' 't/data/1.txt:4:[Sun Dec  9 02:01:26 2018] worker started'];
    }
}

my @timed = JMP::Finder.new(config => ClockConfig.new).find-in-files('ignored');

is @timed.elems, 2, 'a matching line with a time in it is still one line under its file';
is-deeply(
    @timed.map({ .relative-path, .line-number, .matching-text }).Array,
    [('t/data/1.txt', 1, ''), ('t/data/1.txt', 4, '[Sun Dec  9 02:01:26 2018] worker started')],
    'the file and the line number are the first two fields, whatever the text holds'
);
