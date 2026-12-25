"""Separate static Flash art from live gameplay controls.
Run from project root with the path to ffdec.jar. The input SWF stays intact.
"""
import struct, subprocess, sys, tempfile, shutil
from pathlib import Path
from PIL import Image
from swf import body, data, main, sprites, frames, u

def tag(kind, payload):
    return struct.pack('<HI', (kind << 6) | 63, len(payload)) + payload

def isolate(sprite, depths, path):
    # Preserve the ShowFrame tags and every transform of the selected objects.
    stream = bytearray(body[:(5+4*(body[0]>>3)+7)//8+4])
    # Runtime controls supply the charge, trial timer fill and moving hero.
    # Remove the nested instances while keeping their original frames.
    live = {3574:1, 3206:1, 3300:5}
    for kind, payload in main:
        if kind==39 and u(payload) in live:
            symbol=u(payload)
            payload=payload[:4]+b''.join(tag(k,d) for k,d in sprites[symbol] if k!=26 or u(d,1)!=live[symbol])
        if kind == 39 and u(payload) == sprite:
            payload = payload[:4] + b''.join(tag(k,d) for k,d in sprites[sprite]
                if k in (0,1) or k==26 and u(d,1) in depths or k==28 and u(d) in depths)
        stream.extend(tag(kind,payload))
    path.write_bytes(b'FWS'+data[3:4]+struct.pack('<I', len(stream)+8)+stream)

def export(jar, out):
    for name, sprite, depths in [('Back',2976,{1,3,4}),('Front',2976,{7,8}),
                                ('Box',3129,{3}),('Timer',3209,set(range(61))),('Road',3301,set(range(78))),
                                ('Help',3814,set(range(89))-{72,85}),
                                ('Bag',3679,set(range(70))-{56,64}),('Battle',3645,set(range(300))-{123,129,135,140})]:
        swf = out/(name+'.swf')
        isolate(sprite, depths, swf)
        subprocess.run(['java','-Djava.awt.headless=true','-jar',jar,'-selectid',str(sprite),
            '-export','sprite',str(out/name),str(swf)],check=True)

    subprocess.run(['java','-Djava.awt.headless=true','-jar',jar,'-select','150',
        '-export','frame',str(out/'Hud'),str(out/'Battle.swf')],check=True)

def box_opening(out):
    # Only depth three of sprite 3129 is the opening ring. The target on
    # depth one is independently sized on each roll by the minigame.
    sheet=Image.new('RGBA',(8*115,115))
    for n in range(8):
        with Image.open(out/'Box/DefineSprite_3129'/f'{5+n}.png') as frame:
            sheet.paste(frame,(115*n,0))
    sheet.save('Assets/System/XX2/BoxOpen.png')

def pack(out):
    box_opening(out)
    src = Path('Reference/xxmt2_output')
    dst = Path('Assets/System/XX2')
    # Bounds from each exported DefineSprite, in twips relative to (368,208).
    # The last empty frame is a real part of the playback cycle.
    shutil.copyfile(out/'Battle/DefineSprite_3645_battlewin/7.png',dst/'Fight.png')
    shutil.copyfile(out/'Hud/150.png',dst/'HUD.png')
    # The h11 portrait and cursor are native controls.
    shutil.copyfile(out/'Help/DefineSprite_3814_wfbsaveme/1.png',dst/'BookHelp.png')
    shutil.copyfile(out/'Bag/DefineSprite_3679_wbag/1.png',dst/'Bag.png')
    shutil.copyfile(out/'Timer/DefineSprite_3209_gspecial3/2.png',dst/'TrialArt3.png')
    shutil.copyfile(out/'Road/DefineSprite_3301_gspecial6/2.png',dst/'TrialArt6.png')
    shutil.copyfile(src/'sprites/DefineSprite_3572/1.png',dst/'Charge.png')
    layers = {}
    for name, count, cols, x, y in [('Back',103,10,-2268,-973),('Front',39,6,-4115,-3235)]:
        path = out / name / 'DefineSprite_2976_gachievement'
        w,h = Image.open(path/'1.png').size
        sheet = Image.new('RGBA',(cols*w,((count+cols-1)//cols)*h))
        for i in range(count):
            with Image.open(path/f'{i+1}.png') as im:
                sheet.paste(im.convert('RGBA'),(i%cols*w,i//cols*h))
        sheet.save(dst/f'Unlock{name}.png')
        layers[name]=dict(cols=cols,w=w,h=h,count=count,x=round(368+x/20),y=round(208+y/20))
    sounds = {}
    for n,k,d in frames(sprites[2976]):
        if k==15:
            sounds[str(n)]=u(d)
            shutil.copyfile(src/'sounds'/f'{u(d)}.mp3',Path('Assets/Sounds/XX2')/f'{u(d)}.mp3')
    # Sprite 2965 has an empty dispatch frame then the same icons as the gallery.
    for i in range(1,46):
        with Image.open(src/'sprites/DefineSprite_2965'/f'{i+1}.png') as a, Image.open(dst/f'Achievement{i}.png') as b:
            assert a.convert('RGBA').tobytes()==b.convert('RGBA').tobytes()
    from tower import write
    write('Tools/Import/unlock.json',dict(layers=layers,sounds=sounds))

if __name__=='__main__':
    with tempfile.TemporaryDirectory() as temp:
        export(sys.argv[1],Path(temp))
        pack(Path(temp))
