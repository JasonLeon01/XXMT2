"""Import the supplied display lists as editable Ludork animation timelines."""
from functools import lru_cache
from pathlib import Path
import json, re, subprocess, sys, tempfile
from animation_layers import Layers, PLAIN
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


def clip(name, source, first, last, *, offset=(0,0), audio_cues=False, sound_track=None, tags=None, hold=0, repeats=1, depths=None, sustain=0, symbols=None, tint=PLAIN):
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
    # A stopped Flash parent can contain running child clips. Keep their
    # original depth tracks moving without replaying the parent's intro.
    assert not sustain or repeats==1
    total=(last-first+1)*repeats+sustain
    for i in range(total):
        child_age=max(0,i-(last-first)) if sustain else 0
        source_frame=first-1+(i-child_age)%(last-first+1)
        selected=depths(source_frame+1) if callable(depths) else depths
        for depth,asset,pose in layers.visit(idx,source_frame,selected,cx=tint,child_age=child_age,symbols=symbols):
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


def silver_trials():
    # The four opponents exclusive to the title challenge. Keep the moving
    # objects independent of the window, with the source registration points.
    for code,last in [('g45',15),('g46',9),('g47',9)]:
        clip('Battle_'+code,code,1,last,audio_cues=True)
    for name,symbol in [('Bomb',3253),('Road',3298),('Mage',3346),('Gem',3411)]:
        clip(name+'Flash',symbol,2,11)
    for i,colour in enumerate(('red','green','blue'),1):
        bomb=colour+'_bomb'
        blast=colour+'_blast'
        clip(f'BombSpawn{i}',bomb,1,11,depths={1},audio_cues=True,offset=(-16,-16))
        clip(f'BombReady{i}',(1149,1133,1087)[i-1],1,20)
        clip(f'BombPulse{i}',3269+(i-1)*3,2,11)
        clip(f'BombShot{i}',blast,1,3,repeats=2)
        clip(f'BombContact{i}',blast,4,7,audio_cues=True)
    clip('BombBurst','bomb_me',1,4,offset=(-16,-16),audio_cues=True)
    clip('BombSpark',1101,1,4,repeats=5)
    clip('RoadRun',3295,1,7,repeats=4)
    clip('RoadLeft',3295,9,10,audio_cues=True)
    clip('RoadRight',3295,12,13,audio_cues=True)
    clip('RoadShield',1269,1,7,depths=lambda frame: {1} if frame<7 else {7},sustain=25,audio_cues=True)
    clip('RoadShieldEnd',1269,8,16,audio_cues=True)
    clip('RoadFire','special6beam',1,1,sustain=59)
    clip('MageDelay',3346,13,22)
    clip('MageStand',3368,1,8,repeats=4)
    clip('MageHero',3363,1,1,hold=60)
    for i,colour,first,last,delay in [(1,'fire',12,21,2),(2,'magic',23,37,3),(3,'ice',2,10,2)]:
        clip(f'MageCast{i}',3363,first,last,audio_cues=True,tags={'shoot':delay})
        for who,prefix in [('mon','Mage'),('my','Hero')]:
            symbol='special7'+who+colour+'ball'
            end=sum(kind==1 for kind,_ in sprites[syms[symbol]])
            dis=next(n for n,k,d in frames(sprites[syms[symbol]]) if k==43 and d.startswith(b'dis'))
            # Travel begins after four launch frames for an enemy orb and
            # the hero's fireball, after one for the ice and arcane shots.
            clip(f'{prefix}Shot{i}',symbol,1,dis-2,sustain=80 if who=='mon' else 32,
                 tags={'travel':dis-3},audio_cues=True)
            clip(f'{prefix}Contact{i}',symbol,dis,end-1,audio_cues=True)
    for colour,start in [(1,3),(3,10)]:
        clip(f'MageRaise{colour}',3342,start,start+1)
        clip(f'MageWall{colour}',3342,start+2,start+2,sustain=23)
        clip(f'MageDrop{colour}',3342,start+3,start+5)
    for i,body in enumerate((1436,1440,1444,1448,1452,1456,1460),1):
        # Sprite 1511 sets the body and glow by separate gotoAndStop calls.
        clip(f'GemStone{i}',1511,1,1,sustain=24,symbols={1461:body,1497:1461+5*i})
        clip(f'GemThrown{i}',body,1,12)
    for i in range(3):
        clip(f'GemSlot{i+1}',(3385,3388,3390)[i],1,25)
        clip(f'GemLight{i+1}',3397,2+8*i,8+8*i,audio_cues=True,tags={'release':7})
    clip('GemReady',3405,2,8)
    clip('GemFail',3405,10,15,audio_cues=True)
    clip('GemShoot','s8_shoot',1,7,audio_cues=True)
    clip('GemBreak','s8_gem',4,9,audio_cues=True)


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
        silver_trials()
        # Reuse the Battle_gpoison morph, without the hit sound. A warm
        # ivory centre fades into a pale gold rim at 80% of its source alpha.
        clip('VaultUnlock','gpoison',1,12,tint=(30,140,142,205,242,112,97,0))
        layers.export(jar,temp)
