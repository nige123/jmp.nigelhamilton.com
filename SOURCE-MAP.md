<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Source map

Where to go to change a thing. Read this before you search the code.
`t/50-source-map.rakutest` keeps it true: every path named here is in the
repo, and every source file in the repo is named here.

## To change...

Keyed by what someone wants to change, in the words they would use.

| To change | Go to | Its tests | Changes with it |
|---|---|---|---|
| a command, or what it takes | `lib/JMP/CLI.rakumod` | `t/30-command-line.rakutest` | the usage in `lib/JMP/Words/English.rakumod`, `README.md` |
| the usage text, an error, a hint, a remark, the help: any sentence jmp says | `lib/JMP/Words/English.rakumod` | `t/02-words.rakutest`, `t/20-interface.rakutest`, `t/30-command-line.rakutest` | `README.md` when a command or key is named |
| a number jmp limits itself by, a colour, or a mark it draws: the history cap, the results pane's share, jmp's green, the welcome's timing | `lib/JMP/Settings.rakumod` | `t/07-memory.rakutest`, `t/10-screen-parts.rakutest`, `t/12-welcome.rakutest` | `CHANGES.md`; the recording when the look changes |
| the config file a first run writes | `lib/JMP/Config/Defaults.rakumod` | `t/04-config.rakutest` | `README.md` |
| how the config file is read | `lib/JMP/Config.rakumod` | `t/04-config.rakutest` | |
| how a command template's slots are filled | `lib/JMP/Template.rakumod` | `t/01-template.rakutest` | |
| how the editor is run, and when a jmp is remembered | `lib/JMP/Editor.rakumod` | `t/invariant-5.rakutest`, `t/08-editor.rakutest` | |
| how search results are read (`jmp in`) or files are located (`jmp to`) | `lib/JMP/Finder.rakumod` | `t/05-finder.rakutest` | |
| how a file and line are found in a command's output (`jmp on`) | `lib/JMP/File/HitLater.rakumod` | `t/06-hit-later.rakutest` | |
| how a result reads in the results pane | `lib/JMP/File/Hit.rakumod`, `lib/JMP/Memory/Hit.rakumod`, `lib/JMP/Memory/Command.rakumod` | `t/05-finder.rakutest`, `t/20-interface.rakutest` | |
| what is remembered, and how much | `lib/JMP/Memory.rakumod` | `t/07-memory.rakutest` | |
| how the history file is read and written as JSON | `lib/JMP/JSON.rakumod`, `lib/JMP/JSON/Reader.rakumod` | `t/03-json.rakutest` | |
| which key does what in each place, and which hints a place shows | `lib/JMP/UI/Keymap.rakumod` | `t/20-interface.rakutest` | the key labels, hints and help in `lib/JMP/Words/English.rakumod`, `README.md` |
| what a key's deed does: moving, going in, going back, asking for another jmp | `lib/JMP/UI.rakumod` | `t/20-interface.rakutest` | |
| how the rows are shared between the panes | `lib/JMP/UI/Layout.rakumod` | `t/10-screen-parts.rakutest` | |
| how the screen is put together, and what shows which pane has the keys | `lib/JMP/UI/Screen.rakumod` | `t/20-interface.rakutest` | |
| the title bar, the line between the panes, or the key hints at the foot | `lib/JMP/UI/Title.rakumod`, `lib/JMP/UI/Divider.rakumod`, `lib/JMP/UI/Hints.rakumod` | `t/10-screen-parts.rakutest` | |
| how a line of a file is made safe to show | `lib/JMP/UI/Row.rakumod` | `t/10-screen-parts.rakutest` | |
| what the preview shows, and the place the editor is sent to | `lib/JMP/UI/Preview.rakumod` | `t/11-preview.rakutest` | |
| the line typed after `i`, `o` or `t` | `lib/JMP/UI/Prompt.rakumod` | `t/10-screen-parts.rakutest` | |
| which lines the help shows | `lib/JMP/UI/Help.rakumod` | `t/10-screen-parts.rakutest` | |
| what the log of a sitting records | `lib/JMP/UI/Log.rakumod` | `t/13-log.rakutest` | `README.md` |
| the texticon: jmp's name in blocks, or in one row | `lib/JMP/Welcome/Texticon.rakumod` | `t/12-welcome.rakutest` | |
| what the welcome shows, and when | `lib/JMP/Welcome.rakumod` | `t/12-welcome.rakutest` | its timing in `lib/JMP/Settings.rakumod` |
| when the welcome plays, and what ends it | `lib/JMP/Welcome/Once.rakumod`, `lib/JMP/Welcome/Player.rakumod` | `t/12-welcome.rakutest`, `t/40-in-a-terminal.rakutest` | `README.md` |
| how the terminal is taken, drawn on, read and given back | `lib/JMP/Terminal.rakumod` | `t/40-in-a-terminal.rakutest` | |
| how bytes from the keyboard become keys | `lib/JMP/Terminal/Decoder.rakumod` | `t/09-decoder.rakutest` | |
| what `jmp update` does, and in what order it proves the new file | `lib/JMP/Update.rakumod` | `t/31-update.rakutest` | `README.md`; the same recipe is in the 321-cli skill |
| what `jmp update` shows | `lib/JMP/CLI/Update.rakumod`; its words are in `lib/JMP/Words/English.rakumod` | `t/31-update.rakutest` | `README.md` |
| where an update comes from, and which file is for which system | `lib/JMP/Update/Release.rakumod`; the URL, `JMP_UPDATE_FROM` and the table of files are in `lib/JMP/Settings.rakumod` | `t/31-update.rakutest` | the names of the files in `.github/workflows/binaries.yml` |
| the version | `lib/JMP/Version.rakumod` | `t/30-command-line.rakutest`, `t/52-meta.rakutest` | `META6.json`, `CHANGES.md` |
| how the standalone binary is built | `rakupp/build.sh` here; `.github/workflows/binaries.yml` for a release | the suite with `JMP_TEST_BIN` | `README.md` |
| the one line that says what jmp is | the usage in `lib/JMP/Words/English.rakumod` | `t/30-command-line.rakutest` | the doc on `lib/JMP.rakumod`, the description in `META6.json`, the top of `README.md` |
| the recording at the top of the README | `images/demo.gif` | none: look at it | record it again when the interface's look changes: it is a capture of jmp itself, welcome included |

## Every module

One line each: the one idea it holds.

| Module | Holds |
|---|---|
| `bin/jmp` | the command: hands its words to `JMP::CLI` |
| `dev/jmp-dev` | runs jmp from this checkout, past any installed copy |
| `dev/use-jmp-dev` | sourced into a shell, makes `jmp` mean `dev/jmp-dev` there |
| `lib/JMP.rakumod` | the program as a whole: find places, show them, hand the chosen one to the editor |
| `lib/JMP/CLI.rakumod` | which command was asked for, and what answers it |
| `lib/JMP/CLI/Update.rakumod` | `jmp update` on the command line: the screen it shows |
| `lib/JMP/Config.rakumod` | the person's own tools, read from `~/.jmp` |
| `lib/JMP/Config/Defaults.rakumod` | the config file a first run writes |
| `lib/JMP/Editor.rakumod` | hands a place to the person's editor and remembers the jmp |
| `lib/JMP/File/Hit.rakumod` | a place to jump to: a file, a line, the text that matched |
| `lib/JMP/File/HitLater.rakumod` | a line of output that may name a file, looked for when it is chosen |
| `lib/JMP/Finder.rakumod` | finds places: in files, on the filesystem, in a command's output |
| `lib/JMP/JSON.rakumod` | JSON text read into data, and data written as JSON text |
| `lib/JMP/JSON/Reader.rakumod` | reads the tokens of some JSON into a value |
| `lib/JMP/Memory.rakumod` | the history in `~/.jmp.hist`: every jmp, most recent first |
| `lib/JMP/Memory/Command.rakumod` | a remembered command and where it was run |
| `lib/JMP/Memory/Hit.rakumod` | a remembered place |
| `lib/JMP/Programs.rakumod` | the other programs jmp runs for an answer: where one is, what it said |
| `lib/JMP/Settings.rakumod` | every number jmp limits itself by, every colour and every fixed mark it draws |
| `lib/JMP/State.rakumod` | where jmp keeps what it remembers about a machine: the welcome played, the log |
| `lib/JMP/Template.rakumod` | fills the `[-slots-]` of a template |
| `lib/JMP/Terminal.rakumod` | the terminal: taken over, drawn on, read from, given back |
| `lib/JMP/Terminal/Decoder.rakumod` | the bytes a terminal sends, turned into keys |
| `lib/JMP/Terminal/Key.rakumod` | one press at the keyboard, typed text, or a paste |
| `lib/JMP/UI.rakumod` | the interface: takes each key and has its deed done |
| `lib/JMP/UI/Divider.rakumod` | the line between the panes: what the preview shows, and where in it |
| `lib/JMP/UI/Help.rakumod` | which lines the help shows |
| `lib/JMP/UI/Hints.rakumod` | the two rows of key hints at the foot of the screen |
| `lib/JMP/UI/Keymap.rakumod` | which key does what in each place, and each place's hints |
| `lib/JMP/UI/Keys.rakumod` | the keys waiting to be acted on; draws the screen before waiting for more |
| `lib/JMP/UI/Layout.rakumod` | how the terminal's rows are shared out |
| `lib/JMP/UI/Log.rakumod` | the log of a sitting: each key and where it went, never what was typed |
| `lib/JMP/UI/Pane.rakumod` | lines, the line the cursor is on, and the stretch on show |
| `lib/JMP/UI/Preview.rakumod` | the preview: the chosen file with the cursor on its line, or the help |
| `lib/JMP/UI/Prompt.rakumod` | the line being typed in the title bar |
| `lib/JMP/UI/Row.rakumod` | a line made safe to show, and fitted to its width |
| `lib/JMP/UI/Screen.rakumod` | what is on show, turned into rows for the terminal |
| `lib/JMP/UI/Title.rakumod` | the title bar: the texticon, the jmp on show, the results counter |
| `lib/JMP/Update.rakumod` | `jmp update`: jmp replaces its own file with the latest release's, once the new file is proven |
| `lib/JMP/Update/Checksum.rakumod` | a file's sha256, as the system's own program says it |
| `lib/JMP/Update/Outcome.rakumod` | how an update ended: what happened, the versions, what went wrong |
| `lib/JMP/Update/OwnFile.rakumod` | jmp's own file: whether jmp runs as one, and where it is |
| `lib/JMP/Update/Release.rakumod` | jmp's latest release: the file for this system, its sha256, the fetching of it |
| `lib/JMP/Version.rakumod` | the version, and whether one version is newer than another |
| `lib/JMP/Welcome.rakumod` | the welcome: each frame worked out from the time since it began |
| `lib/JMP/Welcome/Canvas.rakumod` | a canvas the size of the screen that text is put on |
| `lib/JMP/Welcome/Once.rakumod` | the welcome, once on a machine |
| `lib/JMP/Welcome/Player.rakumod` | plays the welcome until a key is pressed |
| `lib/JMP/Welcome/Texticon.rakumod` | jmp's name in letters built of blocks, and in one row |
| `lib/JMP/Words.rakumod` | how the code asks for one of jmp's sentences |
| `lib/JMP/Words/English.rakumod` | jmp's sentences, in English |
| `rakupp/build.sh` | builds the standalone `build/jmp` with Raku++ |

## Seams and traps

What reads this repo from outside, and what must not move without telling its reader.

- `~/.jmp` is the person's own file. Its keys (`editor.command.template`, `find.command.template`, `locate.command.template`, `browser.command.template`) and its `[-slots-]` are read from files people already have: a key or a slot is never renamed.
- `~/.jmp.hist` is read back by every later jmp: the names in its records (`jmp-command`, `current-directory`, `relative-path`, `absolute-path`, `line-number`, `matching-text`) do not move.
- `$XDG_STATE_HOME/jmp` (`~/.local/state/jmp` where that is not set) holds `welcomed` and `log`. A test points `XDG_STATE_HOME` at a scratch folder (`scratch-home` in `t/lib/JMPTest.rakumod` does), or it uses up the person's first welcome and writes in their log.
- jmp uses no module but its own. That is what lets it run under Raku++ with nothing installed and build into one file: a `use` of a module from outside is a decision, not a convenience. `t/52-meta.rakutest` pins it.
- Raku++ reads a full name such as `JMP::Settings::PLAIN` as a call when an operator follows it. Each module gives the settings it uses short names in `my constant`s at its top.
- Every jmp already installed reads the latest release by the names of its files: `jmp-linux-x86_64`, `jmp-macos-universal`, and `.sha256` beside each, as `.github/workflows/binaries.yml` builds them and `RELEASED-FILES` in `lib/JMP/Settings.rakumod` lists them. Rename one and `jmp update` stops working for everyone who has it. `jmp version` says `jmp - version <n>`, and an update reads the last word of it from the new file.
- `META6.json` lists every module under `provides`: a module added, moved or removed changes its line there too, or zef will not install it.
- zef installs every file in `bin/` as a Raku command. Only `bin/jmp` lives there: a shell script goes in `dev/`, or it lands on people's `PATH` as a command that cannot run.
- nx1 runs the `jmp` on the `PATH` with no arguments when its jump key is pressed, and takes the terminal back when jmp exits 0. Leaving jmp with `q` or Esc exits 0.
- With no person at a terminal (standard input or output is a pipe) jmp prints the hits as lines and opens no interface. Scripts may also call `jmp version`, `jmp help`, `jmp edit` and `jmp to <file> <line>`: their output, their errors on standard error and their exit codes are pinned by `t/30-command-line.rakutest`.
- The log never holds what was typed or the name of a file: a line being typed is where a password in a command would be. `t/13-log.rakutest` pins it.
- `t/invariant-5.rakutest` protects the promise `editor-is-the-destination.jmp.nigelhamilton.com` in the `IZ4`. Its second line is the owner's review mark: an agent does not remove it, and a change to its assertions needs the owner's yes.
