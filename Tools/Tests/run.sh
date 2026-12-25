#!/bin/sh
# Always use a separate application profile for automated runs.
set -eu
cd "$(dirname "$0")/../.."
OUT="${XX2_OUT:-$PWD/Intermediate/XXMT2Tests}"
mkdir -p "$OUT"
export XX2_OUT="$OUT"
if [ "$#" -eq 0 ]; then
    set -- smoke TestAudio TestLava TestCamera TestFaceBook TestKeys TestUnlock TestLayout TestMagicRoute TestMagic TestLayers TestDragon TestArrival TestWalls TestStairs TestMain TestStory TestUpper TestPointer TestDetails TestDoors TestFeedback story systems route TestRegions play TestSaves bench
fi
for mode in "$@"; do
    case "$mode" in
        smoke) check='XX2 smoke OK' ;;
        TestAudio) check='XX2 audio, 10 side falls and saved telepoints passed' ;;
        TestKeys) check='XX2 injected shortcuts passed' ;;
        TestDetails) check='XX2 portrait and short messages passed' ;;
        TestCheckpoints) check='XX2 main tower review saves passed' ;;
        TestStairs) check='XX2 individual stair points passed' ;;
        TestLayout) check='XX2 layout, gauges and merchants passed' ;;
        TestLava) check="XX2 lava speed, overlap, poison, ice, persistence and death passed" ;;
        TestCamera) check="XX2 camera bounds and movement passed" ;;
        TestFaceBook) check="XX2 book windows, decline, host failure, three rescues and cap passed" ;;
        TestRooms) check="XX2 room routes and world saves passed" ;;
        TestSilver) check="XX2 silver battles passed" ;;
        TestSideSaves) check="XX2 side saves passed" ;;
        TestMagicRoute) check='XX2 all 25 magic floors passed' ;;
        TestMagic) check='XX2 magic events passed' ;;
        TestMagicSaves) check='XX2 magic review saves passed' ;;
        TestLayers) check='XX2 shop and flight locks, mage switch and legacy saves passed' ;;
        TestDragon) check='XX2 golden dragon branch passed' ;;
        TestMain) check='XX2 all main floors and upper routes passed' ;;
        TestStory) check='XX2 main tower finale passed' ;;
        TestUpper) check='XX2 upper tower events passed' ;;
        TestUnlock) check='XX2 achievement timeline passed' ;;
        TestPointer) check='XX2 native button checks passed' ;;
        TestArrival) check='XX2 player-only floor events, forge and transformation passed' ;;
        TestWalls) check='XX2 wall layers, facing, AutoTiles and animated portrait passed' ;;
        TestDoors) check='XX2 animated doors passed' ;;
        TestFeedback) check='XX2 pickup and battle transitions passed' ;;
        story) check='XX2 play through M2 OK' ;;
        systems) check='XX2 systems passed' ;;
        TestRegions) check='XX2 same-floor flight and save visibility passed' ;;
        route) check='Lower tower stair chains OK' ;;
        play) check='XX2 natural main route complete' ;;
        TestSaves) check='XX2 review saves with thumbnails verified' ;;
        bench) check='XX2 benchmark passed' ;;
        *) echo "Unknown test: $mode" >&2; exit 2 ;;
    esac
    echo "XXMT2 / $mode"
    XX2_TEST="$mode" ./bin/Debug/Main > "$OUT/$mode.log" 2>&1 || { tail -35 "$OUT/$mode.log"; exit 1; }
    grep -F "$check" "$OUT/$mode.log" || { tail -35 "$OUT/$mode.log"; exit 1; }
done
