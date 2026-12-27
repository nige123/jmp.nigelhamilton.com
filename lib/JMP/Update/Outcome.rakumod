# Copyright Nige Ltd. Author: Nigel Hamilton.

#| How an update ended: what happened, the versions on either side of it,
#| the file it was about, and what went wrong when something did.
unit class JMP::Update::Outcome;

#| 'updated', 'already-latest', 'kept' (the release is no newer than this
#| jmp) or 'failed'
has Str $.happened;

has Str $.was    = '';      # the version jmp was
has Str $.latest = '';      # the version of the latest release, when it was asked
has Str $.file   = '';      # jmp's own file
has Str $.complaint = '';   # what went wrong, and what to do about it

method has-failed (--> Bool) {
    return $!happened eq 'failed';
}
