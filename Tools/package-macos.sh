#!/bin/sh
# Stage only the client and exclude the isolated playthrough and timing harness.
set -eu
cd "$(dirname "$0")/.."
LUDORK="${LUDORK:-$HOME/Development/Ludork}"
tools="$LUDORK/.tools/Toolchain"
target="${1:-$PWD/dist}"
mkdir -p "$target"
target=$(cd "$target" && pwd -P)
"$tools/ludork-pack" content validate-exports "$PWD"
stage=$(mktemp -d "${TMPDIR:-/tmp}/XXMT2-client.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
rsync -a --exclude .DS_Store --exclude 'XX2/bench.lua' --exclude 'XX2/Review.lua' \
  --exclude 'XX2/Scenarios.lua' --exclude 'XX2/systems.lua' --exclude 'XX2/play.lua' \
  --exclude 'XX2/route.lua' --exclude 'XX2/Walk.lua' --exclude 'XX2/Test*.lua' \
  Application Assets Data Engine Scripts Licenses EditorCache "$stage/"
cp Main.proj Main.rc CMakeLists.txt LICENSE.md THIRD_PARTY*.md .emmyrc.json "$stage/"
mkdir -p "$stage/bin"
rsync -a bin/Debug "$stage/bin/"
python3 - "$stage" <<'PY'
import pathlib,sys
scripts=pathlib.Path(sys.argv[1])/'Scripts'
entry=scripts/'Entry.lua'
entry.write_text(entry.read_text().replace('os.getenv("XX2_TEST") and "XXMT2_Review" or APP_NAME','APP_NAME'))
title=scripts/'Source/Scenes/SceneTitle.lua'
s=title.read_text().replace('local reviewStarted = false\n','')
a=s.index('    if os.getenv("XX2_TEST")')
b=s.index('\nend\n\nfunction Scene:onCreate()',a)
title.write_text(s[:a].rstrip()+s[b:])
if any('XX2_TEST' in p.read_text() for p in scripts.rglob('*.lua')):
    raise RuntimeError('Unexpected test entry in build staging area')
PY
sh "$LUDORK/tools/pack_project.sh" --ignore-environment --release --version 0.1.0 "$stage" "$target"
