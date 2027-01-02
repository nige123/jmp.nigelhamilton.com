<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Changes

Date: 2027-01-02

## Release 60 (2027-01-02)

### Summary

jmp behaves as it did in 59. The files to download are built with Raku++ 6.0.0, where 59's were built with 5.12.0.

### Highlights

- The compiler is Raku++ 6.0.0. Nothing in jmp had to change for it.
- Bumped project version to `60` in code and metadata.

### Validation Notes

- `prove --ext .rakutest -e 'raku -Ilib' t/` passed under Rakudo 2026.09 (22 files, 563 tests).
- `prove --ext .rakutest -e 'rakupp -Ilib' t/` passed under Raku++ 6.0.0 (the same 563).
- `JMP_TEST_BIN=build/jmp prove --ext .rakutest -e 'rakupp -Ilib' t/` passed against the compiled file (the same 563).

## Release 59 (2026-12-31)

### Summary

jmp behaves as it did in 58, but for the first line of `jmp help`. This release is about what jmp says of itself: a short README with a recording of jmp in action, and one description of jmp everywhere it is described.

### Highlights

- The README is a quarter of its length. It says what jmp is, shows it, and gives the four ways it is used: `jmp in`, `jmp on`, `jmp to` and bare `jmp`. It says plainly that jmp is a meta-tool: the searching and the editing are done by the tools you already like, and jmp joins them up.
- The README opens with a recording of jmp itself: the welcome, a search in files, the preview, the editor opening at the line, `jmp on git status`, and bare `jmp` going back to a place it remembers. `images/demo.gif` showed the interface as it was before release 56, and is replaced.
- jmp is described in one way wherever it is described. The first line of `jmp help` is now `jmp - find it, jump to it, edit it, with the tools you already use`, where it was `jmp - jump to files in your workflow`. The description in `META6.json`, which raku.land shows, and the doc on `JMP` say the same.
- The README no longer lists every key and command: the foot of jmp's screen shows the keys, and `jmp help` lists the commands. It still says where the log is kept and how to turn it off.
- Bumped project version to `59` in code and metadata.

### Validation Notes

- `prove --ext .rakutest -e 'raku -Ilib' t/` passed under Rakudo 2026.09 (22 files, 563 tests).
- `prove --ext .rakutest -e 'rakupp -Ilib' t/` passed under Raku++ 5.12.0 (the same 563).
- `JMP_TEST_BIN=build/jmp prove --ext .rakutest -e 'rakupp -Ilib' t/` passed against the compiled file (the same 563).
- `zef test .` passed in a clean copy, and `zef install .` put a working `jmp` in a scratch location.
- The recording is of the real jmp, built from this source, run in a sample project with `rg`, `git` and `nano` as its tools and jmp's own first-run config. Its frames were looked at one by one: the welcome, the results, the preview, the editor at line 21, the output of `git status`, and the remembered jmp.

## Release 58 (2026-12-29)

### Summary

jmp itself is as it was in 56 and 57. This release leaves out of the repository, and so out of what zef installs from, the files that tell coding agents how to work here.

### Highlights

- The files that tell coding agents how to work here (`AGENTS.md`, `agents/` and the agent instructions under `.github/`) are no longer in the repository. Like the agent settings before them, they are kept on a developer's machine, so release 57's note that they stay no longer holds.
- Bumped project version to `58` in code and metadata.

### Validation Notes

- `prove --ext .rakutest -e 'raku -Ilib' t/` passed under Rakudo 2026.09 (22 files, 563 tests).
- `prove --ext .rakutest -e 'rakupp -Ilib' t/` passed under Raku++ 5.12.0 (the same 563).
- `JMP_TEST_BIN=build/jmp prove --ext .rakutest -e 'rakupp -Ilib' t/` passed against the compiled file (the same 563). The file ran alone with an empty environment, and links only libc and libm.
- `zef test .` passed in a clean copy, and `zef install .` put a working `jmp` in a scratch location. The clean copy holds no file written for a coding agent.
- The interface was not driven by hand for this release: no code that draws it changed. `t/40-in-a-terminal.rakutest` drove it in a pseudo-terminal in each run of the suite.

## Release 57 (2026-12-28)

### Summary

jmp itself is as it was in 56. This release leaves out of the repository, and so out of what zef installs from, the agent settings that belong on a developer's machine.

### Highlights

- The agent settings kept on a developer's machine are no longer in the repository: they are that person's own, and each machine writes its own. `AGENTS.md` and `agents/` stay, and say how any coding agent should work here.
- `AGENTS.md` names the foundation's fifth invariant as the `IZ4` does: the binding.
- Bumped project version to `57` in code and metadata.

### Validation Notes

- `prove --ext .rakutest -e 'raku -Ilib' t/` passed under Rakudo 2026.09 (22 files, 563 tests).
- `prove --ext .rakutest -e 'rakupp -Ilib' t/` passed under Raku++ 5.12.0 (the same 563).
- `JMP_TEST_BIN=build/jmp prove --ext .rakutest -e 'rakupp -Ilib' t/` passed against the compiled file (the same 563). The file ran alone with an empty environment, and links only libc and libm.
- `zef test .` passed in a clean copy, and `zef install .` put a working `jmp` in a scratch location. The clean copy holds no agent settings.
- The interface was not driven by hand for this release: no code that draws it changed. `t/40-in-a-terminal.rakutest` drove it in a pseudo-terminal in each run of the suite.

## Release 56 (2026-12-27)

### Summary

jmp has a new interface, drawn by jmp itself, and now needs no module but its own. That lets it run under Raku++ as it is, and ship as one standalone file for Linux and for macOS. It gains a texticon, a welcome on its first run, and `jmp update`.

### Highlights

- **No dependencies.** Terminal::UI and JSON::Tiny are gone. jmp has its own small terminal layer (`JMP::Terminal`) and reads and writes its history as JSON itself (`JMP::JSON`). The patches that Terminal::UI needed for Raku++ are gone with it: `rakupp/build.sh` compiles `bin/jmp` and nothing else.
- **Standalone files for each release.** `.github/workflows/binaries.yml` builds `jmp-linux-x86_64` and `jmp-macos-universal` with Raku++ 5.12.0 on a `v*` tag, proves each runs alone and passes the whole suite, and attaches them to the release with a `.sha256` beside each.
- **`jmp update`** replaces jmp's own file with the latest release's, once the new file is proven: it is the file released (by its sha256), it runs here, and it is newer. Until then, and if anything fails, jmp is as it was. This is the first release with it, so an earlier jmp is replaced by hand, once.
- **The interface.** The outer border is gone. The title bar is in inverse green, with the texticon `jmp►`, the jmp on show and a `current/total` counter. Two rows of key hints are always at the foot, and say what the keys do where you are. The line between the panes names the file on show and the cursor's line in it.
- **One grammar for the keys.** Up and Down move within a pane; Right or Enter goes in (a result to its preview, a line of the preview to the editor); Left or Esc goes back one level, and Esc from the results leaves jmp. `PageUp`, `PageDown`, `Home` and `End` work in both panes. A key that does nothing where you are is answered on the status line.
- **Focus is visible.** The cursor's line is green in the pane that has the keys and grey in the other.
- **The whole file is previewed**, not a window of 400 lines round the hit, and the hit's line is shown in the middle of the pane.
- **A search or command says it is running** before it runs: the title bar shows what was asked and the status line says what jmp is waiting for.
- **jmp opens even with nothing to show**, and says so (`No jmps to show yet`, `Nothing found`), where it used to exit without a word.
- **Choosing a remembered command** (a line such as `~/project> jmp in parser`) puts it in the title bar to run again with Enter. Nothing is run until Enter is pressed.
- **A paste** goes into the line being typed, whole. Outside one it is never taken for keys.
- **What a file or a command says cannot draw on the screen**: control characters, colour codes included, are shown as `·`.
- **A welcome** plays the first time jmp opens its interface on a machine: the dot of the j hops along the name and comes to rest. Any key ends it; `jmp welcome` plays it again; `JMP_MOTION=off` shows it still; `NO_COLOR` is honoured throughout.
- **A log of each sitting** is kept in `~/.local/state/jmp/log`: each key with where it went. It never holds what was typed or the name of a file. `JMP_LOG=off` turns it off.
- **With no terminal to draw on**, jmp prints the hits as lines and leaves, so `jmp in words | less` and scripts work.
- **Errors say what to do.** `jmp edit` on a file that is not there, an editor command that cannot be run, and an editor that ends with a non-zero status each end with 1 and one line that names the next step. An editor that ended badly used to end jmp with a stack trace.
- **A history file that cannot be read** is set aside as `~/.jmp.hist.unreadable` and a new one started; it used to stop jmp from running at all.
- `--help`, `-h` and `--version` are answered. An option jmp does not have prints the usage on standard error and ends with 2, as before.
- The tests are now `t/*.rakutest`, share `t/lib/JMPTest.rakumod`, and test the interface at the screen: a script of keys goes in, and what is asserted is what the screen shows, what the editor was sent and what was remembered.
- Bumped project version to `56` in code and metadata.

### Changes to be aware of

- `l` still pages down. The footer's version is gone: `jmp version` says it, and the help's heading shows it.
- A jmp is remembered whenever the editor ran, however the editor ended. It is not remembered when the shell could not run the editor command at all (status 126 or 127).
- `jmp welcome` and `jmp update` are now commands; before, each would have been run as a shell command by `jmp on`.
- Lone Esc is acted on after a tenth of a second, which is how a terminal tells it from the start of an arrow key.

### Validation Notes

- `prove --ext .rakutest -e 'raku -Ilib' t/` passed under Rakudo 2026.09 (22 files, 563 tests).
- `prove --ext .rakutest -e 'rakupp -Ilib' t/` passed under Raku++ 5.12.0 (the same 563).
- `JMP_TEST_BIN=build/jmp prove --ext .rakutest -e 'rakupp -Ilib' t/` passed against the compiled file (the same 563). The file ran alone with an empty environment, and links only libc and libm.
- `zef test .` passed in a clean copy, and `zef install .` put a working `jmp` in a scratch location.
- The compiled file was driven in a pseudo-terminal at 80x24: search, preview, editor, typing a search, the help, the welcome with motion and colour, and leaving. `t/40-in-a-terminal.rakutest` repeats the essentials on every run.
- Seventeen deliberate breakages of the code were each caught by the tests meant to catch them.
- The workflow built both files on GitHub: on Linux and on macOS the suite passed under Raku++ and again against the compiled file (563 tests each time). The macOS file holds both arm64 and x86_64. Nobody has yet used the macOS file at a real terminal.
- The Linux file ran in bare ubuntu:24.04, debian:trixie and fedora:41 containers. It needs glibc 2.38 or newer, so it does not run on ubuntu:22.04 or debian:bookworm.
- The suite also passes with the temporary folder behind a link and deep in the filesystem, as macOS has it.

## Release 55 (2026-12-26)

### Summary

This release fixes two bugs in the interface and brings the Raku code into the 321 coding style. Apart from the two fixes, jmp behaves as it did in 54.

### Highlights

- Fixed `jmp in`: a matching line with colons and numbers of its own, such as the time `02:01:26` in a log, was split at the last `:number:`. Part of the text became the file's name, so the hit could not be previewed or opened. The first `:number:` now ends the file's name.
- Fixed the preview: a result that is not a file shows "No preview available", but the preview still held the file shown before it, so choosing that line opened the earlier file at line 1. The earlier file is now forgotten.
- `JMP::UI` was one 624-line module with a 190-line `display` routine. It now holds what the interface shows and what each key does; the screen, layout, footer, preview, prompt and help each have a module of their own under `JMP::UI`.
- `JMP::Settings` holds every number jmp limits itself by, `JMP::Words` and `JMP::Words::English` hold every sentence it says, and `JMP::Config::Defaults` holds the config file a first run writes. The usage text, the errors and the first-run config are the same, byte for byte.
- No routine is longer than a page or nests more than one level, conditions read as sentences, and every file starts with its copyright notice.
- `SOURCE-MAP.md` says where to go to change a thing. `t/31-source-map.t` keeps it true and `t/32-copyright.t` keeps the notices true.
- The distribution's `auth` is now `zef:nige123`, which the zef ecosystem behind raku.land requires; earlier releases were `github:nige123`.
- The two shell scripts for running jmp from a checkout moved from `bin/` to `dev/` (`source dev/use-jmp-dev`). zef installs everything in `bin/` as a Raku command, so they were landing on people's `PATH` as `jmp-dev` and `use-jmp-dev`, which could not run.
- Removed an editor backup and a swap file that had been committed, and an unused `MAIN` in `JMP::Memory`.
- Bumped project version to `55` in code and metadata.

### Validation Notes

- `TERM=dumb prove -e "raku -Ilib" t/` passed under Rakudo 2026.09 (21 files, 207 tests).
- `TERM=dumb prove -e "rakupp -Ilib" t/` passed under Raku++ 5.12.0 (one `use-ok` skipped, because Raku++ runs an imported MAIN inside `use-ok`).
- `JMP_TEST_BIN=build/jmp prove -e "rakupp -Ilib" t/22-version.t t/30-cli-errors.t` passed against the compiled file, which also ran alone in an empty directory with only the system `PATH`.
- `zef test .` passed in a clean export of the release, and `zef install .` put a working `jmp` in a scratch location.
- To prove the restyling changed nothing, a scripted session of 26 keys was driven in a pseudo-terminal before and after it: results, preview, editing, help, `i`, `o`, `t` and quitting. Every screen, the editor's arguments and the history file were the same, under Rakudo and as the compiled file. `jmp help`, `jmp version` and the first-run `~/.jmp` were compared byte for byte.
- Each bug fix has a test that failed before it, and each was driven in a pseudo-terminal against the release 54 binary and this one: 54 could not open the hit with a time in it and opened the earlier file from "No preview available"; 55 opens the hit at its line and opens nothing from "No preview available".

## Release 54 (2026-09-30)

### Summary

This release brings the Raku implementation level with go-jmp v70, and adds a reproducible standalone build with Raku++.

### Highlights

- `[t]o file` in the interface: press `t`, type a filename and press Enter to locate it on the filesystem, alongside `[i]n search` and `[o]n cmd`.
- The footer has three zones: a `current/total` cursor counter for the focused pane at the left, the actions centred, and the version at the right. The actions give way first when the terminal is narrow.
- The results pane takes 35% of the terminal height and the preview the rest, instead of a fixed 15 rows.
- The preview shows the file's lines without line-number prefixes; an empty file previews as one empty line.
- Config values have double quotes stripped, indented comments are skipped, and `jmp` quotes the filename it passes to the editor itself, so the default editor template is now `nano +[-line-number-] [-filename-]`. Unknown `[-tokens-]` in a template are left as they are.
- `jmp edit <file>` opens at line 1; `jmp edit` and `jmp to` without a filename, and `jmp back` with a count that is not a number, fail with a one-line error and exit 1; `jmp version` and `jmp help` ignore extra arguments; `jmp to <file> <not-a-number>` locates the file.
- Titles and history entries are normalised to `jmp`, `jmp in ...`, `jmp on ...` and `jmp to ...`.
- `jmp on` interleaves standard output and standard error as they happen, and file references in error output match with flexible spacing (`at FILE (Module):N`, `at FILE (Module) line N`); a line number below 1 opens line 1; tabs survive control-character stripping. `jmp in` and `jmp to` no longer let the search tool's standard error write over the interface.
- `rakupp/build.sh` builds a standalone `build/jmp` with Raku++ (4.0.1 and 5.1.0), applying the `Terminal::UI` patches Raku++ needs; the test suite has a `JMP_TEST_BIN` seam to run the CLI tests against the compiled file.
- The preview pane loads its window without scrolling the terminal once per line, so it lands on the selected line in a fraction of the time (about five times faster under Raku++).
- The interface builds its panes through Terminal::UI's array path: Rakudo 2026.07 reads the callback candidate's `Callable :&heights!` as `Callable[Callable]`, which left the interface unable to start under Rakudo.
- Bumped project version to `54` in code and metadata.

### Validation Notes

- `TERM=dumb prove -e "raku -Ilib" t/` passed (15 files, 109 tests).
- `TERM=dumb prove -e "rakupp -Ilib" t/` passed under Raku++ 4.0.1 and 5.1.0 (one `use-ok` skipped, because Raku++ runs an imported MAIN inside `use-ok`).
- `JMP_TEST_BIN=build/jmp prove -e "rakupp -Ilib" t/22-version.t t/30-cli-errors.t` passed against the compiled file, which also ran alone in an empty directory with only the system `PATH`.
- The interface was driven in a pseudo-terminal under both Rakudo and the compiled file: results, preview at the selected line, the cursor counter and quitting all work.

## Release 53 (2026-08-31)

### Summary

This release backports the three clean command verbs from the Go implementation and grows the jmp history so more destinations stay one keypress away.

### Highlights

- `jmp on <command>` jumps on files found in any command's output, `jmp in` searches in files, and `jmp to` locates files (optionally at a line number).
- The config file gains `locate.command.template` and cross-platform alternatives for all tools.
- The `~/.jmp.hist` history is now capped at the last 500 entries (previously 100), per the `every-jmp-is-remembered` invariant (since 53) in `IZ4`; bare `jmp` replays up to 500 recent entries.
- Bumped project version to `53` in code and metadata.

### Validation Notes

- `TERM=dumb prove -e "raku -Ilib" t/` passed (10 files, 48 tests), including the new `t/25-history-cap.t` covering the 500-entry cap.

## Release 52 (2026-03-29)

### Summary

This release finishes the raku.land and zef metadata cleanup by making the repository source URL fully ecosystem-compliant.

### Highlights

- Updated `support.source` to the Git repository URL ending in `.git` to satisfy `Test::META` expectations.
- Bumped project version to `52` in code and metadata.

### Validation Notes

- `TERM=dumb prove -e raku t/meta.t t/00-load.t t/22-version.t` passed after the metadata cleanup.

## Release 51 (2026-03-29)

### Summary

This release prepares `jmp` for the Raku ecosystem with a fuller package README and corrected distribution metadata for zef and raku.land.

### Highlights

- Expanded the README with install instructions, command overview, workflow examples, TUI keys, and configuration notes.
- Moved `Test::META` from runtime dependencies to `test-depends`.
- Switched the distribution `source-url` to HTTPS and added the repository URL under `support.source`.
- Bumped project version to `51` in code and metadata.

### Validation Notes

- Packaging metadata and README were updated for release consumption.
- Targeted packaging checks were run after these changes.

## Release 50 (2026-03-28)

### Summary

This release replaces popup help with preview-pane help content and simplifies help text so actions are listed once with short explanations.

### Highlights

- `h` now routes to help shown directly in the preview pane.
- Help no longer relies on the popup dialog path for the primary help key.
- Help text is concise and non-repetitive, with single-line action explanations.
- Fixed title and footer pane rendering with line updates for persistent chrome.
- Version bumped to `50` in code and metadata.

### Validation Notes

- `lib/JMP/UI.rakumod` compile check passed.
- CLI version output reports `jmp - version 50`.

## Release 43 (2026-03-28)

### Summary

This release finalizes TUI help dialog behavior and includes the latest preview and versioning updates.

### Highlights

- Help dialog can now be dismissed with Enter on OK.
- Header and footer are restored after closing help, preventing blank chrome after dialog dismissal.
- Added bounded preview-window rendering for faster preview pane updates on large files.
- Added preview-window regression tests.
- Bumped project version to `43` in code and metadata.

### Validation Notes

- Version and load tests were previously run during this change series (`t/00-load.t`, `t/22-version.t`).
- Full suite and targeted pane/output tests were run earlier in this session for the preview/help change set.

## Summary

This commit captures all currently modified files in the working tree.

## Highlights

- Added shared version module and wired version reporting through it.
- Expanded TUI behavior in `JMP::UI`:
  - right/enter selection flow for results and preview
  - left-arrow back behavior from preview
  - context-sensitive escape behavior
  - centered footer with right-aligned version
  - help key support (`h` and `?`)
  - inline `[t]o` search prompt in title area
- Updated CLI wiring to use shared version constant.
- Added version test coverage and editor-input-related test scaffolding.
- Updated repository metadata version.
- Included all additional file additions/deletions present in the current working tree.

## Validation Notes

- Diagnostics for recently touched files were checked in-editor.
- Terminal-mode test output capture was environment-dependent during this session.

## Update: `jmp on` Consistency (2026-03-28)

### Summary

Aligned command usage so command-output mode is documented and surfaced as `jmp on <command>` consistently across CLI help and README examples.

### Highlights

- CLI usage examples now use `jmp on ...` for command-output workflows.
- README command-output examples now use `jmp on ...` consistently.
- TUI footer action hint uses `[o]n cmd` to match the command name and the in-TUI output prompt flow.

### Validation Notes

- Full test suite passed with this update:
  - `t/00-load.t`
  - `t/17-rg-default.t`
  - `t/18-preview-pane.t`
  - `t/19-footer-pane.t`
  - `t/21-editor-input.t`
  - `t/22-version.t`
  - `t/23-output-action.t`
  - `t/meta.t`
