<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# jmp

`jmp` helps you jump from search results, command output, and recent history straight into your editor.

Find it. Jump to it. Edit it. Search across files, inspect a preview, and open the right line without leaving the terminal.

```text
  jmp►  jmp in fox                                                         4/6
./dog.txt
    (2) and a fox too
./fox.txt
    (17) line 17 the quick brown fox
./ink.txt
    (1) red fox ink
── ./fox.txt ─────────────────────────────────────────────────── line 17 of 40 ──
line 15
line 16
line 17 the quick brown fox
line 18
line 19

↑↓ Move             ← Results           i In files          t To a file
→ Edit              q Quit              o On output         ? Help
```

## Install

The quickest way is the standalone file: one native program that needs neither Rakudo nor zef. Download the one for your system from the [latest release](https://github.com/nige123/jmp.nigelhamilton.com/releases/latest), make it executable and put it on your `PATH`:

```bash
curl -L -o jmp https://github.com/nige123/jmp.nigelhamilton.com/releases/latest/download/jmp-linux-x86_64
chmod +x jmp
mv jmp ~/.local/bin/
```

| File | Runs on | Needs |
|---|---|---|
| `jmp-linux-x86_64` | Linux on x86_64 with glibc 2.38 or newer (Ubuntu 24.04, Debian 13, Fedora 41) | libc and libm |
| `jmp-macos-universal` | macOS 11 or newer, Apple silicon and Intel in one file | libSystem and libc++ |

Each file has its sha256 beside it on the release, as `<file>.sha256`.

Or install with zef, which runs jmp under Rakudo:

```bash
zef install jmp
```

jmp uses no module but its own, so there is nothing else to install either way.

### Updating

```bash
jmp update
```

jmp replaces its own file with the latest release's. It fetches the new file to beside the old one, and puts it in place only once it is the file released (by its sha256), runs on this machine, and is newer. If any of that fails, jmp is as it was, and says what to do. It needs `curl`, and `sha256sum` or `shasum`.

A jmp that runs from its source has no file to replace: update that one with zef or `git pull`. Release 56 is the first with `jmp update`, so an earlier jmp is replaced by hand, once.

### Building it yourself

jmp builds into one file with [Raku++](https://github.com/ash/rakupp) (`rakupp`, proven with 5.12.0):

```bash
rakupp/build.sh            # compiles build/jmp
build/jmp version
```

Raku++ does not cross-compile: build on each operating system you ship for. From a checkout, `dev/jmp-dev` runs jmp from its source, under Raku++ where that is installed and under Rakudo otherwise.

## Requirements

- Linux or macOS, and a terminal. jmp asks `stty` for the terminal, so it does not run on Windows outside WSL.
- A text editor command available in your shell
- A search command such as `rg`, and a locate command, configured in `~/.jmp`

## Commands

```text
jmp                                         show most recent jmps
jmp in '[<search-terms> ...]'               search in files for matching lines
jmp to <filename>                           locate a file anywhere in the filesystem
jmp to <filename> <line-number>             jump to a specific line in a file

# jmp on files in command output. For example:
jmp on tail /some.log                       files mentioned in log files
jmp on ls                                   files in a directory
jmp on find .                               files returned from the find command
jmp on git status                           files in git
jmp on perl test.pl                         Perl output and errors
jmp on raku test.raku                       Raku output and errors

jmp config                                  edit ~/.jmp config to set editor and search commands
jmp welcome                                 play the welcome again
jmp update                                  replace jmp with its latest release
jmp version                                 show the version
jmp help                                    show command help

jmp edit <filename> [<line-number>]         start editing at a line number
jmp edit <filename> '[<search-terms> ...]'  start editing at a matching line
```

## Typical Use

Search the codebase and open the right match:

```bash
jmp in parser grammar token
```

Locate a file by name, anywhere on the filesystem:

```bash
jmp to README.md
```

Drive `jmp` from another command:

```bash
jmp on git status
jmp on rg TODO
jmp on prove -e raku t/
```

Open a file directly at a line:

```bash
jmp edit lib/JMP/UI.rakumod 120
```

## Keys

The two rows at the foot of the screen say what the keys do where you are. In short: Up and Down move, Right or Enter goes in, Left or Esc goes back.

- `Up` and `Down` move the cursor in the pane that has the keys; `PageUp`, `PageDown`, `Home` and `End` move further
- `Right` or `Enter` goes in: from a result to a preview of its file, and from a line of the preview to your editor at that line
- `Left` or `Esc` goes back from the preview to the results; `Esc` from the results leaves jmp
- `i` searches in files (`jmp in ...`), `o` runs a command and jumps on its output (`jmp on ...`), `t` locates a file (`jmp to ...`): type the words in the title bar, then `Enter` to run or `Esc` to cancel
- `h` or `?` shows the help in the preview pane
- `q`, `x` or `Ctrl-C` leaves jmp

The green line is where the keys are: in the results, or in the preview. The other pane's cursor is grey.

Choosing a remembered command (a line such as `~/project> jmp in parser`) puts it in the title bar, ready to run again with `Enter`. Nothing is run until you say so.

The results pane takes 35% of the terminal and the preview the rest. The title bar shows where the cursor is among the results, as `current/total`.

With no terminal to draw on (when its output is piped, say) jmp prints the hits as lines and leaves.

## The welcome

The first time jmp opens its interface on a machine it plays a short welcome: its name, what it is for, and the few keys to know. Any key ends it. `jmp welcome` plays it again.

- `JMP_MOTION=off` shows it whole and still
- `NO_COLOR=1` shows it, and the interface, without colour

## The log

jmp keeps a log of each sitting at the interface in `~/.local/state/jmp/log` (or under `$XDG_STATE_HOME`): each key with where it went, and what the screen showed when that changed. It is what to read, or send with a bug report, when jmp did something you did not expect. It never holds what you typed or the name of a file, and it starts again once it reaches 200 KB. `JMP_LOG=off` turns it off.

## Configuration

Run:

```bash
jmp config
```

This opens `~/.jmp`, where you can configure the editor command, the search command used by `jmp in` and the locate command used by `jmp to`. Values need no quotes: `jmp` quotes the filename it hands to the editor itself, and strips any double quotes it finds in a value.

## Release Notes

See [CHANGES.md](CHANGES.md) for release history.

## Support

- Issues: <https://github.com/nige123/jmp.nigelhamilton.com/issues>
- Source: <https://github.com/nige123/jmp.nigelhamilton.com>
