<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# jmp

Find it. Jump to it. Edit it.

`jmp` gets you from "I found something" to "I am editing it" without leaving the terminal: pick a result, preview it, and land in your editor on the exact line.

![jmp plays its welcome, searches in files, previews a hit and opens the editor at its line, then jumps on the output of git status and back to a place it remembers](https://raw.githubusercontent.com/nige123/jmp.nigelhamilton.com/master/images/demo.gif)

jmp is a meta-tool. The searching and the editing are done by the tools you already like, such as `rg`, `git`, `find`, `nano`, `vim` or VS Code. jmp joins them up.

## Use

```bash
jmp in discount        # search in files, and jump to a matching line
jmp on git status      # jump to a file named in the output of any command
jmp to prices.py       # locate a file by its name
jmp                    # go back to a place you jumped to before
```

Up and Down move. Right goes in: to the preview, then to your editor. Left goes back. The foot of the screen shows the keys, and `jmp help` lists every command.

## Your tools

`jmp config` opens `~/.jmp`, where each tool is a command of your own:

```text
editor.command.template = nano +[-line-number-] [-filename-]
find.command.template   = rg --line-number --with-filename --no-heading --color never '[-search-terms-]'
locate.command.template = locate '[-search-terms-]'
```

It is written with working defaults the first time jmp runs, and with lines for vim, VS Code, emacs, helix and others ready to uncomment.

## Install

```bash
curl -L -o jmp https://github.com/nige123/jmp.nigelhamilton.com/releases/latest/download/jmp-linux-x86_64
chmod +x jmp && mv jmp ~/.local/bin/
```

That is one native file with nothing else to install, for Linux on x86_64 (glibc 2.38 or newer, as in Ubuntu 24.04). On macOS 11 or newer fetch `jmp-macos-universal` instead. `jmp update` replaces it with the latest release.

Or `zef install jmp`, which runs jmp under Rakudo. To build the file yourself, run `rakupp/build.sh` with [Raku++](https://github.com/ash/rakupp).

## Good to know

- jmp plays a short welcome the first time it opens. `jmp welcome` plays it again, and `JMP_MOTION=off` shows it still.
- `NO_COLOR=1` turns the colour off.
- jmp keeps a log of the keys pressed at its interface in `~/.local/state/jmp/log`, to send with a bug report. It never holds what you typed or the name of a file. `JMP_LOG=off` turns it off.
- [CHANGES.md](CHANGES.md) has the release notes. Report a problem at <https://github.com/nige123/jmp.nigelhamilton.com/issues>.
