"""Import the supplied display lists as editable Ludork animation timelines."""
from functools import lru_cache
from pathlib import Path
import json, re, shutil, subprocess, sys, tempfile
from animation_layers import Layers
from tower import root, script, frames, sprites, syms, codes, u, write

SOURCE_RATE = 26
OUTPUT = Path('Assets/Animations/XX2')


@lru_cache(None)
def duration(sound):
    path = root / 'sounds' / f'{sound}.mp3'
    info = json.loads(subprocess.check_output([
        'ffprobe','-v','fatal','-select_streams','a:0','-show_entries',
        'stream=sample_rate:frame=nb_samples','-of','json',str(path)]))
    return sum(f['nb_samples'] for f in info['frames']) / int(info['streams'][0]['sample_rate'])


def copy(source, target):
    target.parent.mkdir(parents=True, exist_ok=True)
    if not target.exists() or target.read_bytes()!=source.read_bytes():
        shutil.copyfile(source, target)
    return '/Game/'+target.as_posix()


def clip(name, source, first, last, *, offset=(0,0), sounds=None, tags=None, hold=0, repeats=1, depths=None):
    """Build one timeline per source depth, merging static holds."""
    # Quantize absolute source timestamps once. Rounding each individual
    # hold would shift the later cues and speed up long sequences.
    fps = 30 if name in ("Opening", "Prologue") else 60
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
    for tick,sound in sorted((sounds or {}).items()):
        path=copy(root/f'sounds/{sound}.mp3',Path('Assets/Sounds/XX2')/f'{sound}.mp3')
        start=stamp(tick)
        length=duration(sound)
        seg=dict(type='sound',asset=index(path),startFrame=key(start),endFrame=key(start+length),originalDuration=length)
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
    effects.update(['g3','g15','g16','g17','g18','g27','miss','gcanthit',
                    *[f'gsw{i}' for i in range(1,6)], *[f'gsh{i}' for i in range(1,6)]])
    for code in sorted(effects):
        if code.startswith('gspecial'):continue
        count=sum(kind==1 for kind,_ in sprites[syms[code]])
        critical=count
        sounds={}
        for n,k,d in frames(sprites[syms[code]]):
            if k==43 and d.startswith(b'cri'):critical=n
            if k==15 and (root/f'sounds/{u(d)}.mp3').exists():sounds[n]=u(d)
        timeline=root/'scripts'/f'DefineSprite_{syms[code]}_{code}'
        stops=[int(f.parent.name.split('_')[-1]) for f in timeline.glob('frame_*/DoAction.as')
               if 'gotoAndStop("dis")' in f.read_text() or 'this.removeMovieClip()' in f.read_text()]
        # The original return and removal frames are never displayed.
        spans=[('',1,min([critical,*stops]))]
        if critical<count:spans.append(('Critical',critical,count))
        for suffix,start,stop in spans:
            clip('Battle_'+code+suffix,code,start,stop-1,
                 sounds={n-start:s for n,s in sounds.items() if start<=n<stop})


def special():
    for n,symbol in enumerate((3180,3183,3186),1):
        clip(f'KingWave{n}',symbol,1,2,repeats=52)
        clip(f'KingPulse{n}',3165+4*(n-1),2,9,repeats=10)
    clip('KingIntro',3177,1,10,offset=(0,58))
    clip('KingBurst','special3ball',4,11,offset=(-20,-20),sounds={0:842})
    clip('KingFlash',3208,2,11,offset=(-112,-64))
    clip('KingTimer',3204,1,31,offset=(-98.45,0))
    clip('BoxTrace',3121,1,24)
    clip('BoxTarget',3109,1,10,hold=22)
    clip('BoxWin',3129,41,47,sounds={0:3128})
    clip('BoxFlash',3155,2,11,offset=(-128,-64))
    clip('SwordJoin','sword_effect',1,6,sounds={0:875})
    clip('SwordFlash',3237,2,11,offset=(-80,-128))
    clip('SwordAim',3235,1,9,offset=(0,95))
    clip('SwordBreak',3229,4,9,offset=(-.5,109.5))
    clip('SwordShoot',3229,10,23,offset=(-.5,109.5),sounds={0:1419},tags={'impact':14})
    for i in range(5):
        clip('BreakPart'+str(i),'sword_p'+str(i) if i else 'sword_rubbish',4,9)
    clip('FieldFire','gfire',1,13,sounds={2:2114})
    clip('FieldIce','gice',1,13,sounds={2:1275})
    clip('Opening',0,7,59,offset=(-285,-230))
    clip('Prologue',0,63,119,offset=(-285,-230))
    clip('KingMiss',3195,23,40,offset=(-112.5,-4),depths={56,57},sounds={0:3190},tags={'impact':12})
    clip('KingReturn',3195,42,58,offset=(-112.5,-4),depths={56,57},sounds={0:2129},tags={'impact':12})
    clip('BoxOpen',3129,5,12,depths={3},sounds={0:1275})
    # Depth 3 is the caption through 92, then the departing medal halo.
    clip('UnlockBack',2976,1,103,depths=lambda f: {1,4} if f<93 else {1,3},offset=(-.5,-21),sounds={3:2858,19:2967},
         tags={'show':18,'hide':92})
    clip('UnlockCaption',2976,1,92,depths={3},offset=(0,-22))
    clip('UnlockFront',2976,1,39,depths={7,8},offset=(0,-22))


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
        layers.export(jar,temp)
