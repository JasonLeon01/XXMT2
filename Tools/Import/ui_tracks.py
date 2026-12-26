"""Import independent XXMT2 drawings and author native Ludork UI tracks.

Times below are offsets from the first displayed frame of each Flash scene.
The UI runtime interpolates in seconds, independently of the render rate.
"""
import shutil
from pathlib import Path

from animation_layers import Layers, PLAIN, ROOT


def export_symbols(jar, xml, temp):
    # Render one untransformed drawing per control. No baked positions, tint
    # variants or numbered strips are needed for native UI animations.
    symbols = {
        'Title/Forest': 3999, 'Title/Dusk': 4001, 'Title/Shadow': 4003, 'Title/Ink': 4004,
        'Title/StoryFrame': 4059, 'Title/StoryText': 4060,
        'Ending/Palace': 4167, 'Ending/Cracks': 4171, 'Ending/Bolt': 4174,
        'Ending/Tableau': 4180, 'Ending/Credits': 4181,
        'Award/Flash': 2859, 'Award/Spark': 2856, 'Award/Caption': 2863,
        'Award/Flare': 2966, 'Award/Ring': 2968, 'Award/Glow': 2971, 'Award/Halo': 2972,
    }
    layers = Layers(xml)
    files = {}
    for name, shape in symbols.items():
        (part,) = layers.leaf(shape, 0, PLAIN)
        files[name] = part[0]
    temp.mkdir()
    layers.export(jar, temp, temp)
    target = Path('Assets/System/XX2')
    for name, file in files.items():
        path = target / (name + '.png')
        path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(temp / file, path)
    shutil.copyfile(ROOT / 'images/103.png', target / 'Title/Brick.png')
    shutil.copyfile(ROOT / 'buttons/DefineButton2_4062/1_up.png', target / 'Title/Enter.png')


def animation(name, target, ticks, *, pivot=(.5, .5), **tracks):
    return dict(name=name, target=target, duration=ticks / 26, pivot=list(pivot), tracks={
        key: [dict(time=at / 26, value=value) for at, value in points]
        for key, points in tracks.items()
    })


def opacity(*points):
    return [(t, [255, 255, 255, alpha]) for t, alpha in points]


def trial_flash():
    # Sprites 3155, 3208, 3237, 3253, 3298, 3346 and 3411 use the same
    # eased colour transform. The caster's cooldown uses its blue variant.
    tracks = []
    for name, end in [('Hurt', [153, 0, 51, 26]), ('Delay', [0, 123, 153, 26])]:
        start = [255, 255, 255, 179]
        keys = [(i, [round(b + (a - b) * (1 - i / 9) ** 2) for a, b in zip(start, end)])
                for i in (0, 1, 3, 5, 7, 9)]
        keys.append((10, end[:3] + [0]))
        tracks.append(animation(name, None, 10, colour=keys))
    return tracks


def title():
    # The gradient on the lower edge of the forest narrows as the sky clears.
    # Its bottom registration point stays fixed. The wordmark eases to x=24.
    slide = [(29 + i, (1 - i / 23) ** 2) for i in (*range(0, 23, 2), 23)]
    return [
        animation('Opening', 'Sky', 28, colour=opacity((0, 255), (28, 0))),
        animation('Opening', 'Dusk', 29, pivot=(.5, 1),
                  scale=[(0, [1, 255 / 65]), (28, [1, 1])],
                  colour=opacity((28, 255), (29, 0))),
        animation('Opening', 'OpeningWall', 29, colour=opacity((28, 0), (29, 255))),
        animation('Opening', 'Horizon', 29, colour=opacity((28, 0), (29, 255))),
        animation('Opening', 'Ink', 53,
                  translation=[(t, [round(-246 * f, 2), 0]) for t, f in slide],
                  colour=opacity(*[(t, round(255 * (1 - f))) for t, f in slide])),
        animation('Prologue', 'StoryForest', 27, translation=[(0, [0, 0]), (27, [0, -354])]),
        animation('Prologue', 'StoryShadow', 27, translation=[(0, [0, 0]), (27, [0, -365])]),
        animation('Prologue', 'StoryWall', 28, colour=opacity((27.95, 255), (28, 0))),
        animation('Prologue', 'StoryShade', 57, colour=opacity((28, 255), (57, 0))),
    ]


def flicker(start, stop, period, bright, dim, alpha):
    # The cracks alternate white and grey. The discharge pulses every three
    # source ticks. Reuse each drawing and modulate its RGBA channels in place.
    def point(t, value, a):
        return t, [value, value, value, a]
    points = [point(start - 1, bright, 0)]
    for i, t in enumerate(range(start, stop, period)):
        points.append(point(t, bright if i % 2 == 0 else dim, alpha))
    points.append(point(stop, dim, 0))
    return points


def ending():
    # The ends of the first four tracks cue the crack, the electrical loop,
    # its cutoff and the title music on source frames 98, 168, 283 and 305.
    return [
        animation('Finale', 'Veil', 97, colour=opacity((19, 255), (60, 0))),
        animation('Finale', 'Cracks', 167, colour=flicker(19, 120, 1, 255, 102, 204)),
        animation('Finale', 'Bolt', 282, colour=flicker(167, 282, 2, 255, 204, 204)),
        animation('Finale', 'Palace', 304, colour=opacity((281, 255), (282, 0))),
        animation('Finale', 'Pulse', 282,
                  colour=opacity((166, 0), *[(t, 26 if (t - 167) % 6 == 0 else 77)
                                              for t in range(167, 282, 3)], (282, 0))),
        animation('Finale', 'Whiteout', 181,
                  colour=opacity(*[(99 + i, round(255 * (1 - (1 - i / 20) ** 2)))
                                    for i in range(0, 21, 2)], (167, 255), (181, 0))),
        animation('Finale', 'Tableau', 304, colour=opacity((303, 0), (304, 255))),
        animation('Finale', 'Blackout', 319, colour=opacity((241, 0), (281, 255), (304, 255), (319, 0))),
        animation('Finale', 'Shade', 340, colour=opacity((329, 0), (339, 102))),
        animation('Roll', 'Credits', 1200, translation=[(0, [0, 0]), (1200, [0, -892])]),
        animation('Close', 'Fade', 20, colour=opacity((0, 0), (20, 255))),
    ]


def victory():
    # battlewin 13–17 grows the outline downwards, with constant stroke width.
    # Frame 18 reveals both amounts. Retain the automatic 0.3-second hold.
    return [
        *(animation('Victory', side, 4, pivot=(.5, 0), scale=[(0, [1, 5 / 32]), (4, [1, 1])])
          for side in ('WinLeft', 'WinRight')),
        animation('Victory', 'WinBottom', 4, translation=[(0, [0, -27]), (4, [0, 0])]),
        animation('Victory', 'WinRewards', 5 + 26 * .3, colour=opacity((4.95, 0), (5, 255))),
    ]


def award():
    # gachievement. The light is intentionally softer than the opaque Flash
    # mask. The badge, name and caption keep their own unmodulated colours.
    spin = [(i + 3, (i / 29) ** 2) for i in (*range(0, 29, 3), 29)]
    return [
        animation('Award', 'Unlock', 3, colour=opacity((2.95, 0), (3, 255))),
        animation('Award', 'UnlockFlash', 19,
                  scale=[(3, [.09, .09]), (10, [1, 1])],
                  colour=opacity((10, 166), (18, 0))),
        animation('Award', 'UnlockSpark', 33,
                  scale=[(t, [round(1 + 6.856 * f, 3)] * 2) for t, f in spin],
                  rotation=[(t, round(-60.2 * f, 2)) for t, f in spin],
                  colour=opacity(*[(t, round(128 - 115 * f)) for t, f in spin], (33, 0))),
        animation('Award', 'UnlockFlare', 28,
                  colour=opacity((10, 0), (17, 166), (18, 128), (28, 0))),
        animation('Award', 'UnlockRing', 38,
                  scale=[(18, [.94, .94]), (28, [1, 1])],
                  colour=opacity((18, 0), (28, 128), (38, 0))),
        animation('Award', 'UnlockGlow', 103,
                  scale=[(18, [.7, .7]), (35, [1, .9]), (63, [1, 1]), (92, [1, 1]),
                         (96, [1.26, .38]), (101, [1.39, .06])],
                  colour=opacity((17, 0), (18, 133), (63, 166), (92, 166), (101, 83), (102, 0))),
        animation('Award', 'UnlockHalo', 102,
                  scale=[(18, [1, 1]), (32, [.77, .77]), (63, [1, 1]), (92, [1, 1]), (101, [1.96, .14])],
                  colour=opacity((17, 0), (18, 166), (32, 133), (63, 166), (92, 166), (101, 83), (102, 0))),
        animation('Award', 'UnlockContent', 92, colour=opacity((17.95, 0), (18, 255), (91.95, 255), (92, 0))),
    ]
