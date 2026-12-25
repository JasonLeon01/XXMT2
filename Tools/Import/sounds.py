"""Import the supplied Flash sound effects, including the in/out points of each use."""
from functools import lru_cache
from pathlib import Path
import io
import re
import subprocess
import wave

from swf import frames, main, sprites, u

SOURCE = Path('Reference/xxmt2_output/sounds')
TARGET = Path('Assets/Sounds/XX2')
definitions = {u(data): data for kind, data in main if kind == 14}


def clip(info):
    """Return (DefineSound id, first sample, exclusive end sample)."""
    sound = u(info)
    data = definitions[sound]
    assert data[2] >> 4 == 2, sound  # MP3
    rate = 44100 >> (3 - (data[2] >> 2 & 3))
    count = int.from_bytes(data[3:7], 'little')
    delay = int.from_bytes(data[7:9], 'little', signed=True)
    # SOUNDINFO offsets are always in 44.1 kHz units, even in an 11 kHz sound.
    flags = info[2]
    assert not flags & ~11, (sound, flags)
    offset = 3
    first, last = 0, count
    if flags & 1:
        first = int.from_bytes(info[offset:offset+4], 'little') * rate // 44100
        offset += 4
    if flags & 2:
        last = min(count, int.from_bytes(info[offset:offset+4], 'little') * rate // 44100)
        offset += 4
    if flags & 8:
        # These source envelopes have unity gain throughout. Reject any actual
        # fade or pan instead of silently flattening it during a future import.
        for i in range(info[offset]):
            point = offset + 1 + i * 8
            assert all(u(info, point+j) in (32768, 32769) for j in (4, 6)), sound
    assert 0 <= first < last and delay >= 0, (sound, first, last)
    return sound, first + delay, last + delay


def timeline(sprite):
    effects = {}
    for frame, kind, data in frames(sprites[sprite]):
        if kind == 15:
            assert frame not in effects, (sprite, frame)
            effects[frame] = clip(data)
    return effects


def source_cues():
    labels = {n: data.rstrip(b'\0').decode() for n, kind, data in frames(sprites[3921]) if kind == 43}
    cues = {labels[n]: effect for n, effect in timeline(3921).items()}
    # The save/pickup message plays all of 157. Loading uses its shorter "ok" cut.
    cues['message'] = timeline(158)[1]
    cues['victory'] = timeline(3645)[13]
    cues['defeat'] = timeline(3849)[3]
    # Script-driven effects without their own Ludork timeline. The other
    # strike, achievement and special-battle cues live on their animations.
    for name, sprite, frame in [
        ('ailment', 2991, 3), ('wave', 3195, 3), ('pulse', 3195, 20),
        ('shatter', 857, 4), ('bomb', 1111, 1), ('explode', 1111, 16), ('blast', 1129, 4),
        ('shieldOn', 1269, 1), ('shieldOff', 1269, 8), ('runner', 3295, 9),
        ('strike', 2803, 3), ('burn', 2980, 3), ('gemHit', 2810, 3),
        ('slot', 3397, 2), ('shoot', 1432, 1), ('breakGem', 1511, 4),
        ('spell1', 3363, 15), ('spell2', 3363, 28), ('spell3', 3363, 3),
    ]:
        cues[name] = timeline(sprite)[frame]
    for color, own, enemy, frame in [(1, 1360, 1301, 7), (2, 1343, 1416, 4), (3, 1322, 1388, 4)]:
        cues[f'cast{color}'] = timeline(enemy)[1]
        cues[f'impact{color}'] = timeline(enemy)[7]
        cues[f'counter{color}'] = timeline(own)[frame]
    for name, effect in zip(('down', 'left', 'right', 'up'), timeline(4140).values(), strict=True):
        cues[name] = effect
    cues['princess'] = timeline(4128)[6]
    # DefineButtonSound for the title's start button, hover and press transitions.
    button = next(d for k, d in main if k == 17 and u(d) == 4011)
    assert u(button, 2) == 0 and button[6] == 1 and button[13] == 0
    cues['hover'], cues['start'] = clip(button[4:11]), clip(button[11:14])
    return cues


def path(effect):
    sound, first, last = effect
    count = int.from_bytes(definitions[sound][3:7], 'little')
    name = f'{sound}.mp3' if (first, last) == (0, count) else f'{sound}_{first}_{last}.wav'
    return '/Game/' + (TARGET / name).as_posix()


@lru_cache(None)
def decoded(sound):
    return subprocess.check_output(['ffmpeg', '-v', 'fatal', '-i', str(SOURCE / f'{sound}.mp3'),
                                    '-f', 's16le', '-'])


@lru_cache(None)
def export(effect):
    sound, first, last = effect
    target = Path(path(effect).removeprefix('/Game/'))
    if target.suffix == '.mp3':
        content = (SOURCE / target.name).read_bytes()
    else:
        # Bake the cut once. No per-frame Lua timers, playback offsets or re-encoding to MP3.
        channels = (definitions[sound][2] & 1) + 1
        rate = 44100 >> (3 - (definitions[sound][2] >> 2 & 3))
        pcm = decoded(sound)
        assert len(pcm) >= last * channels * 2, (sound, last)
        buf = io.BytesIO()
        with wave.open(buf, 'wb') as dest:
            dest.setparams((channels, 2, rate, 0, 'NONE', ''))
            dest.writeframes(pcm[first*channels*2:last*channels*2])
        content = buf.getvalue()
    if not target.exists() or target.read_bytes() != content:
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(content)
    return path(effect)


cues = source_cues()
paths = {name: path(effect) for name, effect in cues.items()}


def transfer_sound(script):
    label, = re.findall(r'sfx\.gotoAndPlay\("(\w+)"\)', script)
    return paths[label]


def generate(patch, door):
    for effect in set(cues.values()):
        export(effect)
    fields = dict(cursorSE='option', decisionSE='select', cancelSE='cancel', buzzerSE='error',
                  shopSE='buy', stairSE='step', getSE='message', equipSE='cancel',
                  saveSE='message', loadSE='ok')
    patch('Data/Configs/Audio.json', titleBGM='', gateSE=export(door),
          **{key: paths[label] for key, label in fields.items()})
