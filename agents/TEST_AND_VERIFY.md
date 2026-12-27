# TEST_AND_VERIFY.md

Verification rules for this repo.

## Principle

Do not say the change works unless you ran relevant checks.

## Default order

Prefer the repo's canonical test or task runner if one exists.
Otherwise use the smallest useful set first.

### 1. Compile-check touched files

Examples:

```bash
raku -Ilib -c lib/JMP.rakumod
raku -Ilib -c bin/jmp
```

### 2. Run targeted tests

Examples:

```bash
raku -Ilib t/30-command-line.rakutest
raku -Ilib t/20-interface.rakutest
```

### 3. Run the broader test suite

jmp ships as a Raku++ binary, so the suite runs under both compilers, and
against the compiled file:

```bash
prove --ext .rakutest -e 'raku -Ilib' t/
prove --ext .rakutest -e 'rakupp -Ilib' t/
rakupp/build.sh && JMP_TEST_BIN="$PWD/build/jmp" prove --ext .rakutest -e 'rakupp -Ilib' t/
```

Tests keep jmp's config, history and state in a scratch home (`scratch-home`
in `t/lib/JMPTest.rakumod`): never run jmp's interface from a test without one.

### 4. Run packaging checks if the repo uses them

```bash
zef test .
```

## For CLI verification

Check:

- exit code
- stdout
- stderr
- help text if changed
- machine-readable output if relevant

## For parser work

Add tests for:

- valid inputs
- invalid inputs
- ambiguous-looking inputs
- whitespace and normalization edge cases
- round-trips if they matter

## For filesystem work

- use temp directories
- do not rely on ambient working directory unless the command is specifically about it
- test missing-path and permission-failure cases where relevant

## Verification note format

Summaries should say:

- compile checks run
- tests run
- checks not run
- remaining risk, if any
