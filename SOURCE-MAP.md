<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Source map

Where to go to change a thing. Read this before you search the code.
`t/31-source-map.t` keeps it true: every path named here is in the
repo, and every source file in the repo is named here.

## To change...

Keyed by what someone wants to change, in the words they would use.

| To change | Go to | Its tests | Changes with it |
|---|---|---|---|
| a command, or what it takes | `lib/JMP/CLI.rakumod` | `t/30-cli-errors.t` | the usage in `lib/JMP/Words/English.rakumod`, `README.md` |
| the usage text, an error, a hint, the help: any sentence jmp says | `lib/JMP/Words/English.rakumod` | `t/33-words.t`, `t/35-help.t`, `t/30-cli-errors.t` | `README.md` when a command or key is named |
| a number jmp limits itself by: the history cap, the results pane's share, the preview window, the tab width | `lib/JMP/Settings.rakumod` | `t/25-history-cap.t`, `t/19-footer-pane.t`, `t/24-preview-window.t` | `README.md`, `CHANGES.md` |
| the config file a first run writes | `lib/JMP/Config/Defaults.rakumod` | `t/17-rg-default.t`, `t/27-config-quotes.t` | `README.md` |
| how the config file is read | `lib/JMP/Config.rakumod` | `t/27-config-quotes.t` | |
| how a command template's slots are filled | `lib/JMP/Template.rakumod` | `t/26-template.t` | |
| how the editor is run | `lib/JMP/Editor.rakumod` | `t/invariant-5.rakutest`, `t/21-editor-input.t` | |
| how search results are read (`jmp in`) or files are located (`jmp to`) | `lib/JMP/Finder.rakumod` | `t/17-rg-default.t` | |
| how a file and line are found in a command's output (`jmp on`) | `lib/JMP/File/HitLater.rakumod` | `t/28-hit-later.t` | |
| how a result reads in the results pane | `lib/JMP/File/Hit.rakumod`, `lib/JMP/Memory/Hit.rakumod`, `lib/JMP/Memory/Command.rakumod` | `t/17-rg-default.t` | |
| what is remembered, and how much | `lib/JMP/Memory.rakumod` | `t/25-history-cap.t` | |
| which key does what | `lib/JMP/UI.rakumod` | `t/23-output-action.t`, `t/29-locate-action.t` | the footer hints and help in `lib/JMP/Words/English.rakumod`, `README.md` |
| how the rows are shared between the panes | `lib/JMP/UI/Layout.rakumod` | `t/19-footer-pane.t` | |
| the footer line | `lib/JMP/UI/Footer.rakumod` | `t/19-footer-pane.t` | |
| what the preview shows, and how much of a file it loads | `lib/JMP/UI/Preview.rakumod` | `t/18-preview-pane.t`, `t/24-preview-window.t`, `t/36-preview-forgets.t` | |
| the line typed after `i`, `o` or `t` | `lib/JMP/UI/Prompt.rakumod` | `t/34-prompt.t` | |
| which lines the help and the opening hints show | `lib/JMP/UI/Help.rakumod` | `t/35-help.t` | |
| how the terminal is opened, drawn and given back | `lib/JMP/UI/Screen.rakumod` | none: drive jmp in a terminal | `rakupp/patch-terminal-ui.py` |
| the version | `lib/JMP/Version.rakumod` | `t/22-version.t` | `META6.json`, `CHANGES.md` |
| how the standalone binary is built | `rakupp/build.sh` | `t/22-version.t` and `t/30-cli-errors.t` with `JMP_TEST_BIN` | `README.md` |

## Every module

One line each: the one idea it holds.

| Module | Holds |
|---|---|
| `bin/jmp` | the command: hands over to `JMP::CLI` |
| `dev/jmp-dev` | runs jmp from this checkout, past any installed copy |
| `dev/use-jmp-dev` | sourced into a shell, makes `jmp` mean `dev/jmp-dev` there |
| `lib/JMP.rakumod` | the program as a whole: find places, show them, hand the chosen one to the editor |
| `lib/JMP/CLI.rakumod` | which command was asked for, and what answers it |
| `lib/JMP/Config.rakumod` | the person's own tools, read from `~/.jmp` |
| `lib/JMP/Config/Defaults.rakumod` | the config file a first run writes |
| `lib/JMP/Editor.rakumod` | hands a place to the person's editor and remembers the jmp |
| `lib/JMP/File/Hit.rakumod` | a place to jump to: a file, a line, the text that matched |
| `lib/JMP/File/HitLater.rakumod` | a line of output that may name a file, looked for when it is chosen |
| `lib/JMP/Finder.rakumod` | finds places: in files, on the filesystem, in a command's output |
| `lib/JMP/Memory.rakumod` | the history in `~/.jmp.hist`: every jmp, most recent first |
| `lib/JMP/Memory/Command.rakumod` | a remembered command and where it was run |
| `lib/JMP/Memory/Hit.rakumod` | a remembered place |
| `lib/JMP/Settings.rakumod` | every number jmp limits itself by, and every fixed mark it draws |
| `lib/JMP/Template.rakumod` | fills the `[-slots-]` of a template |
| `lib/JMP/UI.rakumod` | the interface: what it shows and what each key does |
| `lib/JMP/UI/Footer.rakumod` | the footer line: cursor counter, key hints, version |
| `lib/JMP/UI/Help.rakumod` | which lines the help and the opening hints show |
| `lib/JMP/UI/Layout.rakumod` | how the terminal's rows are shared between the panes |
| `lib/JMP/UI/Preview.rakumod` | the preview pane: a window of the chosen file round its line |
| `lib/JMP/UI/Prompt.rakumod` | the line being typed in the title |
| `lib/JMP/UI/Screen.rakumod` | the screen: Terminal::UI's frame of four panes, and the terminal |
| `lib/JMP/Version.rakumod` | the version |
| `lib/JMP/Words.rakumod` | how the code asks for one of jmp's sentences |
| `lib/JMP/Words/English.rakumod` | jmp's sentences, in English |
| `rakupp/build.sh` | builds the standalone `build/jmp` with Raku++ |
| `rakupp/patch-terminal-ui.py` | the changes Terminal::UI needs to run under Raku++ |
| `rakupp/Input.rakumod` | Terminal::UI's key reader, as replaced for Raku++ |

## Seams and traps

What reads this repo from outside, and what must not move without telling its reader.

- `~/.jmp` is the person's own file. Its keys (`editor.command.template`, `find.command.template`, `locate.command.template`, `browser.command.template`) and its `[-slots-]` are read from files people already have: a key or a slot is never renamed.
- `~/.jmp.hist` is read back by every later jmp, and by go-jmp: the names in its records (`jmp-command`, `current-directory`, `relative-path`, `absolute-path`, `line-number`, `matching-text`) do not move.
- `META6.json` lists every module under `provides`: a module added, moved or removed changes its line there too, or zef will not install it.
- zef installs every file in `bin/` as a Raku command. Only `bin/jmp` lives there: a shell script goes in `dev/`, or it lands on people's `PATH` as a command that cannot run.
- `rakupp/Input.rakumod` is Terminal::UI's own file with one change, kept in that module's style. It is not jmp's code and does not follow jmp's.
- `t/invariant-5.rakutest` protects the promise `editor-is-the-destination.jmp.nigelhamilton.com` in the `IZ4`. Its second line is the owner's review mark: an agent does not remove it, and a change to its assertions needs the owner's yes.
- Scripts may call `jmp version`, `jmp help`, `jmp edit` and `jmp to <file> <line>`: their output, their errors on standard error and their exit codes are pinned by `t/22-version.t` and `t/30-cli-errors.t`.
