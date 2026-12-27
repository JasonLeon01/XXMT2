"""Import independent XXMT2 drawings and author native Ludork UI tracks.

Times below are offsets from the first displayed frame of each Flash scene.
The UI runtime interpolates in seconds, independently of the render rate.
"""
import shutil
from pathlib import Path

from animation_layers import Layers, PLAIN, ROOT

BOOK_ROWS = {'Share': (159, 212), 'Rescue': (155, 177, 198, 228)}
GUIDE_ROWS = (145, 168, 190, 212, 237)


def export_symbols(jar, xml, temp):
    # Render one untransformed drawing per control. No baked positions, tint
    # variants or numbered strips are needed for native UI animations.
    symbols = {
        'Title/Forest': 3999, 'Title/Dusk': 4001, 'Title/Shadow': 4003, 'Title/Ink': 4004,
        'Title/Footer': 4022, 'Title/Version': 4024, 'Title/StoryShadow': 4057,
        'Title/StoryFrame': 4059, 'Title/StoryText': 4060,
        'Ending/Palace': 4167, 'Ending/Cracks': 4171, 'Ending/Bolt': 4174,
        'Ending/Tableau': 4180, 'Ending/Credits': 4181,
        'Award/Flash': 2859, 'Award/Spark': 2856, 'Award/Caption': 2863,
        'Award/Flare': 2966, 'Award/Ring': 2968, 'Award/Glow': 2971, 'Award/Halo': 2972,
        'Trial/BoxGlow': 3106, 'Trial/BoxRing': 3110, 'Trial/SuccessStar': 3124,
        'Trial/SuccessFill': 3126,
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


def damage_digits():
    # damagetxt places successive digits two source ticks apart. The digit
    # grows from white to red, overshoots and settles before all digits retire.
    tracks = []
    for i in range(6):
        start = i * 2
        colour = opacity((0, 0), (start - .05, 0)) if start else []
        colour.extend([(start, [255]*4), (start+3, [255, 0, 0, 255])])
        tracks.append(animation('Hit', 'Digit'+str(i+1), 15, pivot=(0, 0),
                                colour=colour,
                                translation=[(start, [1.8*i, 0]), (start+3, [0, 0])],
                                scale=[(start, [.25]*2), (start+3, [1.51]*2),
                                       (start+4, [1.51]*2), (start+5, [1.31]*2)]))
    return tracks


def combat():
    # wgameover 3–29 rises into view, pauses through 54, then drifts away.
    tracks = [animation('Defeat', 'Death', 2, colour=opacity((0, 0), (1.95, 0), (2, 255))),
              animation('Defeat', 'Over', 211,
                        translation=[(0, [0, 27]), (2, [0, 27]), (28, [0, 0]), (53, [0, 0]), (210, [0, -41])],
                        colour=opacity((0, 0), (2, 0), (28, 255), (53, 255), (210, 0)))]
    for name in ('MonsterHeal', 'HeroHeal', 'PartyHeal'):
        tracks.append(animation('Recover', name, 25, translation=[(0, [0, 0]), (24, [0, -15])],
                                colour=[(0, [0, 255, 0, 255]), (24, [0, 153, 153, 255])]))
    for lane in range(1, 4):
        tracks.append(animation('Recover', 'RoadHeal'+str(lane), 15,
                                translation=[(0, [0, 0]), (14, [0, -50])],
                                colour=[(0, [0, 255, 0, 255]), (14, [52, 14, 15, 255])]))
    return tracks


def timing_box():
    # All three timing buttons share the same reveal, outline and success.
    # The square used for the timing check stays independent of these tracks.
    tracks = [
        animation('Open', 'Glow', 8, scale=[(0, [1, 1]), (4, [2.25, 2.25]), (7, [2.5, 2.5])],
                  colour=opacity((0, 255), (4, 230), (7, 0))),
        animation('Open', 'Ring', 8, scale=[(0, [.4, .4]), (4, [.9, .9]), (7, [1, 1])],
                  colour=opacity((0, 0), (4, 128), (7, 255), (8, 0))),
        animation('Trace', 'Fill', 24, colour=[(15.95, [255]*3+[0])] +
                  [(i, [102, 205, 255, 102] if i%2==0 else [255]*3+[102]) for i in range(16,24)] +
                  [(24, [255]*3+[0])]),
        animation('Success', 'Star', 6,
                  scale=[(0, [1, 1]), (2, [3.2, 3.2]), (4, [4.55, 4.55]), (6, [5, 5])],
                  colour=opacity((0, 255), (2, 113), (4, 28), (6, 0))),
        animation('Success', 'Square', 6, scale=[(0, [1, 1]), (6, [2, 2])],
                  colour=[(0, [255]*4), (6, [102, 204, 255, 0])]),
    ]
    for i, edge in enumerate(('Top','Right','Bottom','Left')):
        start=i*2
        pivot=[int(i==2),int(i==3)]
        spread=[(start+t, [s, 1] if i%2==0 else [1, s])
                for t,s in [(0,9/81),(2,38/81),(4,59/81),(6,73/81),(9,1)]]
        colour=[(start, [255,0,0,255]),(start+4,[255,141,0,255]),
                (start+9,[255,204,0,255]),(23.95,[255,204,0,255]),(24,[255,204,0,0])]
        if start:colour.insert(0,(start-.05,[255,0,0,0]))
        tracks.append(animation('Trace',edge,24,pivot=pivot,scale=spread,colour=colour))
    return tracks


def trial_prompts():
    tracks = [
        animation('Countdown','ClockShine',31,colour=opacity((24,0),(27,255),(30,0))),
        animation('Caster','MageActors',1,colour=opacity((0,205))),
        animation('Aim','AimGlow',9,colour=opacity((0,0),(4,255),(8,0))),
        animation('Synthesis','GemSweep',7,
                  translation=[(0,[-76,0]), (3,[0,0]), (6,[76,0])],
                  colour=opacity((0,205), (3,255), (6,205), (7,0))),
    ]
    for i,tint in enumerate(([238,0,0], [0,255,0], [0,0,255]),1):
        tracks.append(animation('Pulse','WaveCue'+str(i),8,
                                colour=[(0,tint+[255]),(4,[255]*4),(8,tint+[255])]))
        tracks.append(animation('Press','BombCue'+str(i),10,
                                colour=opacity((0,255),(3,161),(6,104),(9,85),(10,0))))
        tracks.append(animation('Insert','SlotShine'+str(i),4,colour=opacity((0,255),(4,0))))
        tracks.append(animation('Target','Target'+str(i),10,
                                colour=[(0,[255,255,255,102]),(3,[255,170,113,102]),
                                        (6,[255,119,28,102]),(9,[255,102,0,102])]))
    return tracks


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
    # Flash replaces the gradient and shows the wall on frame 36. The
    # wordmark then eases in over 23 intervals, at 1/20 pixel precision.
    slide = [(29 + i, (1 - i / 23) ** 2) for i in range(24)]
    reveal = opacity((0, 0), (28.95, 0), (29, 255))
    return [
        *(animation('Focus', 'Label'+str(i), 1, colour=[(0,[44,255,147,255])]) for i in (2,3)),
        animation('Opening', 'Sky', 28, colour=opacity((0, 255), (28, 0))),
        animation('Opening', 'Dusk', 29, pivot=(.5, 1),
                  scale=[(0, [1, 255 / 65]), (28, [1, 1])],
                  colour=opacity((0, 255), (28.95, 255), (29, 0))),
        animation('Opening', 'OpeningWall', 29, colour=reveal),
        animation('Opening', 'Horizon', 29, colour=reveal),
        animation('Opening', 'Ink', 53,
                  translation=[(t, [round(-246 * 20 * f) / 20, 0]) for t, f in slide],
                  colour=opacity(*[(t, min(255, round(256 * (1 - f)))) for t, f in slide])),
        animation('Prologue', 'StoryForest', 27, translation=[(0, [0, 0]), (27, [0, -354])]),
        animation('Prologue', 'StoryShadow', 27, translation=[(0, [0, 0]), (27, [0, -365])]),
        animation('Prologue', 'StoryWall', 28, colour=opacity((27.95, 255), (28, 0))),
        animation('Prologue', 'StoryShade', 57, colour=opacity((28, 255), (57, 0))),
    ]


def menu_states():
    # One key at time zero holds the selected pose without delaying input.
    states = [
        animation('Above', 'VaultNotice', 1, translation=[(0, [0, -262])]),
        animation('Locked', 'MedalIcon', 1, colour=opacity((0, 26))),
        *(animation('EndPage', name, 1, colour=opacity((0, 128))) for name in ('PrevArrow', 'NextArrow')),
        animation('No', 'ChoiceArrow', 1, translation=[(0, [143, 0])]),
        *(animation('Focus', key, 1, colour=[(0,[255,243,83,255])]) for key in ('Yes','No')),
    ]
    def positions(target, prefix, offsets):
        for i, offset in enumerate(offsets, 1):
            states.append(animation(prefix+str(i), target, 1, translation=[(0, offset)]))
    positions('GuideCursor','Row',([0, y-GUIDE_ROWS[0]] for y in GUIDE_ROWS))
    for mode, rows in BOOK_ROWS.items():
        positions('BookCursor', mode, ([0, y-BOOK_ROWS['Share'][0]] for y in rows))
    for mode in ('Blade', 'Guard'):
        for control in ('Cursor','Equipped'):
            positions(mode+control, 'Slot', ([40*i,0] for i in range(5)))
    for control, count in [('BagArrow',2), ('BagTarget',3)]:
        positions(control, 'Row', ([0,32*i] for i in range(count)))
    return states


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
