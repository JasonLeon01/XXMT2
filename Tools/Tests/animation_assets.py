"""Check native battle clips against the unpacked symbols, including timing and asset reuse."""
import json
import math
import re
from pathlib import Path

project = Path(__file__).resolve().parents[2]
source = project / "Reference/xxmt2_output/images"
art = project / "Assets/Animations/XX2"


def check():
    assets = set()
    clips = {}
    for file in sorted((project / "Data/Animations").glob("*.json")):
        clip = json.loads(file.read_bytes())
        rate = clip["frameRate"]
        assert rate in (30, 60), (file, rate)
        if not any(path.startswith("/Game/Assets/Animations/XX2/") for path in clip["assets"]):
            continue
        assert clip["name"] == file.stem and rate == (30 if file.stem in ("Opening", "Prologue") else 60)
        clips[file.stem] = clip
        for track in clip["timeLines"]:
            previous = -1
            for row in track["timeSegments"]:
                start, end = (row[key]["time"] for key in ("startFrame", "endFrame"))
                assert 0 <= start < end and start >= previous, (file.stem, start, end, previous)
                path = project / clip["assets"][row["asset"]].removeprefix("/Game/")
                assert path.is_file(), path
                if row["type"] == "frame":
                    # Both endpoints are inclusive in AnimationFrameEncoderImpl.
                    assert start > previous, (file.stem, "overlap at frame boundary")
                    assert math.ceil(start * rate - 1e-6) <= end * rate + 1e-6
                    assert path.parent.parent == art
                    if path.parent.name == "Images":
                        assert path.read_bytes() == (source / path.name).read_bytes(), path
                    else:
                        assert path.parent.name == "Shapes" and re.fullmatch(r"\d+_\d+\.png", path.name), path
                    assets.add(path)
                else:
                    assert row["type"] == "sound" and row["originalDuration"] > 0
                previous = end
    assert set(art.rglob("*.png")) == assets
    for name, minimum in {"Battle_g3": 2, "Battle_g17": 8, "KingReturn": 2, "KingMiss": 2,
                          "SwordShoot": 3, "UnlockBack": 4, "UnlockCaption": 1, "UnlockFront": 2}.items():
        count = sum(t["timeSegments"][0]["type"] == "frame" for t in clips[name]["timeLines"])
        assert count >= minimum, name
        print(name, count, "visual tracks")
    for name, frame in [("KingReturn", 12), ("KingMiss", 12), ("SwordShoot", 14)]:
        tags = {k["tag"]: k["time"] for k in clips[name]["timeTags"]}
        assert abs(tags["impact"] - frame / 26) <= .5 / clips[name]["frameRate"]
    originals = sum(p.parent.name == "Images" for p in assets)
    print(len(clips), "native clips,", originals, "original bitmaps matched byte for byte,",
          len(assets) - originals, "shape variants. No overlapping visual segments or orphan textures.")


if __name__ == "__main__":
    check()
