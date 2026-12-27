#!/usr/bin/env bash
# Copyright Nige Ltd. Author: Nigel Hamilton.
# Build a standalone jmp with Raku++ (rakupp): one file that needs no Raku
# on the machine it runs on. jmp uses no module but its own, so there is
# nothing to install first: bin/jmp is compiled with --aot --standalone.
#
# Raku++ does not cross-compile: the file is for the system it is built on.
#
# Usage: rakupp/build.sh [output]      (default: build/jmp)
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${1:-$repo_root/build/jmp}"

command -v rakupp >/dev/null || { echo "rakupp not found on PATH: https://github.com/ash/rakupp" >&2; exit 1; }
echo "using $(rakupp --version | head -1)"

# static libstdc++ on Linux, so the file needs only libc and libm; both
# kinds of Mac in one file on macOS
mkdir -p "$(dirname "$out")"
case "$(uname -s)" in
    Linux)  export CXX="${CXX:-c++ -static-libstdc++ -static-libgcc}" ;;
    Darwin) export CXX="${CXX:-c++ -arch arm64 -arch x86_64 -mmacosx-version-min=11.0}" ;;
esac
rakupp -I "$repo_root/lib" --aot --standalone "$repo_root/bin/jmp" -o "$out"
"$out" version
