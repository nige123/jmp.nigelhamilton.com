---
applyTo: "lib/JMP/UI.rakumod,lib/JMP/UI/*.rakumod,lib/JMP/Terminal.rakumod,lib/JMP/Welcome.rakumod"
---

# The interface: rules for JMP::UI

jmp draws its own interface on its own terminal layer (`lib/JMP/Terminal.rakumod`).
It uses no terminal module from outside. `SOURCE-MAP.md` says which module
holds what. These are the rules the interface keeps; each is pinned by a
test in `t/20-interface.rakutest`.

## Keys

- Up and Down move within the pane that has the keys. Right or Enter goes
  in: a result to its preview, a line of the preview to the editor. Left or
  Esc goes back exactly one level; Esc from the results leaves jmp.
- Every place (`results`, `preview`, `help`, `typing`) answers two questions
  in a test: where does Up go, and where does Esc go.
- `lib/JMP/UI/Keymap.rakumod` is the one table of keys. A key that does
  nothing in a place is answered with a remark, never ignored.
- A line being typed takes every key. A paste goes into it whole, and
  outside it is never taken for keys.

## The screen

- The two rows of hints at the foot are the one place the keys are taught,
  and they are always there. The help is the reference behind them.
- Nothing moves up or down between places: every row keeps its place.
- The pane with the keys shows it by colour: its cursor line is green, the
  other pane's grey (reverse and underline where `NO_COLOR` is set).
- Echo before a round trip: the title and a waiting mark are drawn before
  a search or a command runs.
- What a file or a command says never reaches the terminal raw:
  `lib/JMP/UI/Row.rakumod` makes each line safe.
- Measure at 80 columns and 24 rows first, then a large terminal.

## Testing and debugging

- Test at the screen: `jmp-with` in `t/lib/JMPTest.rakumod` runs the whole
  interface on a script of keys and hands back every screen it drew.
- `t/40-in-a-terminal.rakutest` drives the real program in a pseudo-terminal.
- The log (`~/.local/state/jmp/log`) says where each key went. Read it first
  when the interface did something unexpected. It never holds what was typed.
