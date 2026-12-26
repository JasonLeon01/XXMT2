"""Import the supplied display lists as editable Ludork animation timelines."""
from functools import lru_cache
from pathlib import Path
import json, re, subprocess, sys, tempfile
from animation_layers import Layers
import sounds as effects_audio
from tower import root, script, frames, sprites, syms, codes, write

SOURCE_RATE = 26
OUTPUT = Path('Assets/Animations/XX2')


@lru_cache(None)
def duration(sound):
    path = Path(effects_audio.path(sound).removeprefix('/Game/'))
    info = json.loads(subprocess.check_output([
        'ffprobe','-v','fatal','-select_streams','a:0','-show_entries',
        'stream=sample_rate:frame=nb_samples','-of','json',str(path)]))
    return sum(f['nb_samples'] for f in info['frames']) / int(info['streams'][0]['sample_rate'])


def clip(name, source, first, last, *, offset=(0,0), audio_cues=False, sound_track=None, tags=None, hold=0, repeats=1, depths=None):
    """Build one timeline per source depth, merging static holds."""
    # Quantize absolute source timestamps once. Rounding each individual
    # hold would shift the later cues and speed up long sequences.
    fps = 30 if name in ("Opening", "Prologue", "Finale") else 60
    def stamp(tick):
        return round(tick * fps / SOURCE_RATE) / fps

    assets, tracks, audio = [], {}, []
    def index(path):
        if path not in assets:assets.append(path)
        return assets.index(path)
    def key(time, pose=(0,0,0,1,1)):
        x,y,r,sx,sy=pose
        return dict(time=time,position=[round(x,4),round(y,4)],rotation=round(r,4),scale=[round(sx,6),round(sy,6)])
    idx=source if isinstance(source,int) else syms[source]
    total=(last-first+1)*repeats
    for i in range(total):
        source_frame=first-1+i%(last-first+1)
        selected=depths(source_frame+1) if callable(depths) else depths
        for depth,asset,pose in layers.visit(idx,source_frame,selected):
            x,y,angle,sx,sy,flip=pose
            path='/Game/'+(OUTPUT/asset).as_posix()
            track=tracks.setdefault(depth,[])
            # Ludork samples both endpoints inclusively. Separate successive
            # keys by a fraction of a frame so that opacity is applied once.
            end=stamp(i+1+(hold if i==total-1 else 0))-.0001/fps
            start=key(stamp(i),(x+offset[0],y+offset[1],angle,sx,sy))
            seg=dict(type='frame',asset=index(path),startFrame=start,endFrame=dict(start,time=end))
            if flip:seg['flipX']=True
            if track and abs(track[-1]['endFrame']['time']-stamp(i))<.00001 and track[-1]['asset']==seg['asset'] and bool(track[-1].get('flipX'))==flip and dict(start,time=0)==dict(track[-1]['startFrame'],time=0):
                track[-1]['endFrame']['time']=end
            else:
                track.append(seg)
    if not tracks:raise ValueError(name)
    # Import the source StartSound on the same frame as its visual effect.
    # Only one owner plays sound when several canvases share a source sprite.
    cues=effects_audio.timeline(idx) if audio_cues else {}
    events=sound_track or [(stamp(frame-first),sound,None) for frame,sound in sorted(cues.items()) if first<=frame<=last]
    for start,sound,cut in events:
        path=effects_audio.export(sound)
        length=duration(sound)
        end=min(cut,start+length) if cut is not None else start+length
        seg=dict(type='sound',asset=index(path),startFrame=key(start),endFrame=key(end),originalDuration=length)
        track=next((t for t in audio if t[-1]['endFrame']['time']<=start),None)
        if track is None:
            track=[]
            audio.append(track)
        track.append(seg)
    picture=[tracks[k] for k in sorted(tracks)]
    write(f'Data/Animations/{name}.json',dict(type='animation',name=name,frameRate=fps,assets=assets,
          timeLines=[dict(timeSegments=track) for track in [*picture,*audio]],
          timeTags=[dict(tag=key,time=stamp(n)) for key,n in (tags or {}).items()]))


def attacks():
    effects={json.loads(re.search(r'^myatktype = (.*?);',script(m),re.M)[1])
             for m in codes if m.startswith('m')}
    effects.update(['g3','g15','g16','g17','g18','g27','miss','gcanthit','gpoison','gweak','gupstat','gprin1','gprin2','gprin3',
                    *[f'gsw{i}' for i in range(1,6)], *[f'gsh{i}' for i in range(1,6)]])
    for code in sorted(effects):
        if code.startswith('gspecial'):continue
        count=sum(kind==1 for kind,_ in sprites[syms[code]])
        critical=count
        for n,k,d in frames(sprites[syms[code]]):
            if k==43 and d.startswith(b'cri'):critical=n
        timeline=root/'scripts'/f'DefineSprite_{syms[code]}_{code}'
        stops=[int(f.parent.name.split('_')[-1]) for f in timeline.glob('frame_*/DoAction.as')
               if 'gotoAndStop("dis")' in f.read_text() or 'this.removeMovieClip()' in f.read_text()]
        # The original return and removal frames are never displayed.
        spans=[('',1,min([critical,*stops]))]
        if critical<count:spans.append(('Critical',critical,count))
        for suffix,start,stop in spans:
            tags={}
            if code=='g48':
                # Damage after the opening hit is applied by these three timeline
                # actions, in princess / hero / princess order.
                for action in timeline.glob('frame_*/DoAction.as'):
                    n=int(action.parent.name[6:])
                    if start<=n<stop and 'takeDamage(damage,' in action.read_text():
                        tags[n-start]=action.read_text()
                assert len(tags)==3
                tags={f'bounce{i}':tick for i,tick in enumerate(sorted(tags),1)}
                if not suffix:stop=30
            clip('Battle_'+code+suffix,code,start,stop-1,audio_cues=True,tags=tags)


def special():
    for n,symbol in enumerate((3180,3183,3186),1):
        clip(f'KingWave{n}',symbol,1,2,repeats=52)
        clip(f'KingPulse{n}',3165+4*(n-1),2,9,repeats=10)
    clip('KingIntro',3177,1,10,offset=(0,58))
    clip('KingBurst','special3ball',4,11,offset=(-20,-20),audio_cues=True)
    clip('KingFlash',3208,2,11,offset=(-112,-64))
    clip('KingTimer',3204,1,31,offset=(-98.45,0))
    clip('BoxTrace',3121,1,24)
    clip('BoxTarget',3109,1,10,hold=22)
    clip('BoxWin',3129,41,47,audio_cues=True)
    clip('BoxFlash',3155,2,11,offset=(-128,-64))
    clip('SwordJoin','sword_effect',1,6,audio_cues=True)
    clip('SwordFlash',3237,2,11,offset=(-80,-128))
    clip('SwordAim',3235,1,9,offset=(0,95))
    clip('SwordBreak',3229,4,9,offset=(-.5,109.5))
    clip('SwordShoot',3229,10,23,offset=(-.5,109.5),audio_cues=True,tags={'impact':14})
    for i in range(5):
        clip('BreakPart'+str(i),'sword_p'+str(i) if i else 'sword_rubbish',4,9)
    clip('FieldFire','gfire',1,13,audio_cues=True)
    clip('FieldIce','gice',1,13,audio_cues=True)
    clip('Opening',0,7,59,offset=(-285,-230))
    clip('Prologue',0,63,119,offset=(-285,-230))
    clip('KingMiss',3195,23,40,offset=(-112.5,-4),depths={56,57},audio_cues=True,tags={'impact':12})
    clip('KingReturn',3195,42,58,offset=(-112.5,-4),depths={56,57},audio_cues=True,tags={'impact':12})
    clip('BoxOpen',3129,5,12,depths={3},audio_cues=True)
    # Depth 3 is the caption through 92, then the departing medal halo.
    clip('UnlockBack',2976,1,103,depths=lambda f: {1,4} if f<93 else {1,3},offset=(-.5,-21),audio_cues=True,
         tags={'show':18,'hide':92})
    clip('UnlockCaption',2976,1,92,depths={3},offset=(0,-22))
    clip('UnlockFront',2976,1,39,depths={7,8},offset=(0,-22))


def finale():
    # Frame 283 stops the discharge loop; the title music returns at frame 305.
    # Depth 8 is a real Skip button in the UI. Scrolling the credits as a UI
    # track avoids baking a full-screen texture for every frame of text.
    info={n:d for n,k,d in frames(sprites[4183]) if k==15}
    assert set(info)=={98,168,305}
    events=[(97/26,effects_audio.clip(info[98]),None)]
    loop=info[168]
    assert loop[2]==6
    sample=effects_audio.clip(loop[:2]+bytes([2])+loop[3:7])
    effects_audio.export(sample)
    for index in range(int.from_bytes(loop[7:9],'little')):
        start=167/26+index*duration(sample)
        if start>=282/26:break
        events.append((start,sample,282/26))
    clip('Finale',4183,1,340,depths={1,2,4,6},sound_track=events,tags={'music':304})
    # Export these unflattened source drawings for the UI tableau.
    for shape in (4180,4181):
        asset,=layers.leaf(shape,0,(256,256,256,256,0,0,0,0))
        assert asset[0]==f'Shapes/{shape}_1.png'

if __name__=='__main__':
    jar=Path(sys.argv[1])
    with tempfile.TemporaryDirectory() as d:
        temp=Path(d)
        xml=temp/'source.xml'
        subprocess.run(['java','-Djava.awt.headless=true','-jar',str(jar),'-swf2xml',
                        'Reference/xxmt2/mting.swf',str(xml)],check=True)
        layers=Layers(xml)
        attacks()
        special()
        finale()
        layers.export(jar,temp)
