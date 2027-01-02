#!/bin/sh
# Stage the client sources for Ludork packaging.
set -eu
cd "$(dirname "$0")/.."
LUDORK="${LUDORK:-$HOME/Development/Ludork}"
toolchain="$LUDORK/.tools/Toolchain/ludork-toolchain"
target="${1:-$PWD/dist}"
mkdir -p "$target"
target=$(cd "$target" && pwd -P)
"$toolchain" pack content validate-exports "$PWD"
stage=$(mktemp -d "${TMPDIR:-/tmp}/XXMT2-client.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
rsync -a --exclude .DS_Store Application Assets Data Engine Scripts Licenses EditorCache "$stage/"
cp Main.proj Main.rc CMakeLists.txt LICENSE.md THIRD_PARTY*.md .emmyrc.json "$stage/"
mkdir -p "$stage/bin"
rsync -a bin/Debug "$stage/bin/"
sh "$LUDORK/tools/pack_project.sh" --ignore-environment --release --version 0.1.0 "$stage" "$target"
