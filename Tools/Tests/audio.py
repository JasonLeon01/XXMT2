"""Check XXMT2 sound files, trigger assignments and animation cues against the supplied SWF."""
from collections import Counter
from pathlib import Path
import csv
import json
import re
import sys
import wave

sys.path.insert(0, str(Path('Tools/Import').resolve()))
import sounds
from swf import frames, sprites

root = Path('Reference/xxmt2_output')
symbols = {name: int(n) for n, name in csv.reader((root/'symbolClass/symbols.csv').open(), delimiter=';')}
used = set()


def read(path):
    return json.loads(Path(path).read_bytes())


def check_file(effect):
    path = sounds.path(effect)
    if path in used:
        return path
    disk = Path(path.removeprefix('/Game/'))
    number, first, last = effect
    source = sounds.definitions[number]
    assert source[9:] == (root/f'sounds/{number}.mp3').read_bytes(), number
    if disk.suffix == '.mp3':
        assert disk.read_bytes() == source[9:], disk
    else:
        with wave.open(str(disk), 'rb') as track:
            channels = 1 + (source[2] & 1)
            rate = 44100 >> (3 - (source[2] >> 2 & 3))
            assert (track.getnchannels(), track.getframerate(), track.getsampwidth()) == (channels, rate, 2), disk
            assert track.getnframes() == last - first, disk
            width = 2 * channels
            samples = track.readframes(track.getnframes())
            assert any(samples) and samples == sounds.decoded(number)[first*width:last*width], disk
    used.add(path)
    return path


def settings():
    c = sounds.cues
    assert c['message'] == (157, 0, 7488) and c['ok'] == (157, 75, 4825)
    assert [c[k][0] for k in ('step', 'tele', 'fall')] == [3914, 3916, 3920]
    assert c['regen'][0] == 2785 and c['error'][0] == 3919
    catalog = Path('Scripts/Source/XX2/Catalog.lua').read_text()
    for label, effect in c.items():
        assert f'["{label}"]="{check_file(effect)}"' in catalog, label
    config = read('Data/Configs/Audio.json')
    fields = {'saveSE': 'message', 'loadSE': 'ok', 'getSE': 'message', 'cursorSE': 'option',
              'decisionSE': 'select', 'buzzerSE': 'error', 'shopSE': 'buy', 'stairSE': 'step',
              'cancelSE': 'cancel', 'equipSE': 'cancel'}
    for field, label in fields.items():
        assert config[field]['value'] == check_file(c[label]), field
    for i in range(1, 6):
        gate = read(f'Data/Blueprints/XX2/Doors/BP_d{i}.json')
        sound = check_file(sounds.timeline(symbols[f'd{i}'])[2])
        assert gate['attrs']['gateSE'] == sound
        if i == 1:
            assert config['gateSE']['value'] == sound
    items = read('Data/General/Item.json')['members']
    rescue = read('Data/Blueprints/XX2/Events/BP_R25_8_10_h11.json')
    for graph in (items['Herb']['_graph'], items['StrongHerb']['_graph'], rescue):
        compiled = '\n'.join(graph['compiledContent']['lua'])
        assert compiled.count(f'Audio.PlaySound("{sounds.paths["regen"]}", false)') == 1
    print(f'{len(c)} named effects, title, save/load, 5 doors, herbs and rescue verified.')


def transfers():
    counts = Counter()
    for bp in Path('Data/Blueprints/XX2/Events').glob('BP_*.json'):
        data = read(bp)
        attrs = data.get('attrs', {})
        if 'stairSE' not in attrs:
            continue
        code = Path(attrs['texturePath']).stem
        script = root/f'scripts/DefineSprite_{symbols[code]}_{code}/frame_1/DoAction.as'
        label, = re.findall(r'sfx\.gotoAndPlay\("(\w+)"\)', script.read_text())
        audio = check_file(sounds.cues[label])
        assert attrs['stairSE'] == audio, bp
        compiled = '\n'.join(data['compiledContent']['lua'])
        assert f'stairSE = "{audio}"' in compiled, bp
        if code not in ('f1', 'f2', 'f38', 'f39'):
            step, = [n for n in data['graph']['nodeGraph']['onOverlap']['nodes'] if n['nodeFunction'] == 'goToMap']
            record = label != 'fall'
            assert step['params'][-1] is record, bp
            assert re.search(r'self:goToMap\(.*?, ' + str(record).lower() + r'\)', compiled), bp
        counts[label] += 1
    assert counts['fall'] == 10 and counts['step'] >= 4 and counts['tele'] > 0
    print(f"{counts['tele']} portals, {counts['fall']} falls and {counts['step']} stair/passage blueprints verified with compiled Lua.")


def animation_cues():
    cuts = {'FieldIce': (symbols['gice'], 1), 'FieldFire': (symbols['gfire'], 1),
            'BoxOpen': (3129, 5), 'BoxWin': (3129, 41), 'KingReturn': (3195, 42),
            'KingMiss': (3195, 23), 'KingBurst': (symbols['special3ball'], 4),
            'SwordJoin': (symbols['sword_effect'], 1), 'SwordShoot': (3229, 10), 'UnlockBack': (2976, 1)}
    total = count = 0
    for file in sorted(Path('Data/Animations').glob('*.json')):
        data = read(file)
        if not any(p.startswith('/Game/Assets/Animations/XX2/') for p in data['assets']):
            continue
        total += 1
        name = file.stem
        if name.startswith('Battle_'):
            sprite = symbols[name.removeprefix('Battle_').removesuffix('Critical')]
            first = 1
            if name.endswith('Critical'):
                first = next(n for n, k, d in frames(sprites[sprite]) if k == 43 and d.startswith(b'cri'))
            cuts[name] = sprite, first
        rows = [row for track in data['timeLines'] for row in track['timeSegments']]
        actual = [(row['startFrame']['time'], data['assets'][row['asset']]) for row in rows if row['type'] == 'sound']
        expected = []
        if name in cuts:
            sprite, first = cuts[name]
            rate = data['frameRate']
            duration = max(row['endFrame']['time'] for row in rows if row['type'] == 'frame')
            for n, effect in sounds.timeline(sprite).items():
                if 0 <= n - first < round(duration * 26):
                    expected.append((round((n-first) * rate / 26) / rate, check_file(effect)))
        assert sorted(actual) == sorted(expected), (name, actual, expected)
        count += len(actual)
    print(f'{total} native clips checked, {count} sound cues matched the source frames.')


if __name__ == '__main__':
    settings()
    transfers()
    animation_cues()
    unused = [p for p in Path('Assets/Sounds/XX2').iterdir()
              if p.suffix in ('.wav', '.mp3') and '/Game/' + str(p) not in used]
    assert not unused, unused
    print(f'{len(used)} distinct source effects/cuts verified.')
