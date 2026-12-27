"""Separate static Flash art from live gameplay controls.
Run from project root with the path to ffdec.jar. The input SWF stays intact.
"""
import struct, subprocess, sys, tempfile, shutil
from pathlib import Path
from PIL import Image
from swf import body, data, main, sprites, u

def tag(kind, payload):
    return struct.pack('<HI', (kind << 6) | 63, len(payload)) + payload

def isolate(sprite, depths, path):
    # Preserve the ShowFrame tags and every transform of the selected objects.
    stream = bytearray(body[:(5+4*(body[0]>>3)+7)//8+4])
    # Runtime controls supply the charge, trial timer fill and moving hero.
    # Remove the nested instances while keeping their original frames.
    live = {3574:1, 3206:1}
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
    for name, sprite, depths in [('Timer',3209,set(range(61))),('Road',3301,set(range(78))-{62}),
                                ('RoadFrame',3301,{77}),
                                ('Mage',3370,set(range(102))-{69,71,94,99}),
                                ('Help',3814,set(range(89))-{72,85}),
                                ('Cave',3972,{61,63,64,65,66,67}),
                                ('Advice',3983,{61,63,64,65,66,67}),
                                ('Award',3663,{32,35,48}),('Bag',3679,set(range(70))-{56,64}),
                                ('Battle',3645,set(range(300))-{123,129,135,140})]:
        swf = out/(name+'.swf')
        isolate(sprite, depths, swf)
        subprocess.run(['java','-Djava.awt.headless=true','-jar',jar,'-selectid',str(sprite),
            '-export','sprite',str(out/name),str(swf)],check=True)

    subprocess.run(['java','-Djava.awt.headless=true','-jar',jar,'-select','150',
        '-export','frame',str(out/'Hud'),str(out/'Battle.swf')],check=True)

def pack(out):
    src = Path('Reference/xxmt2_output')
    dst = Path('Assets/System/XX2')
    # Bounds from each exported DefineSprite, in twips relative to (368,208).
    # The last empty frame is a real part of the playback cycle.
    shutil.copyfile(out/'Battle/DefineSprite_3645_battlewin/7.png',dst/'Fight.png')
    shutil.copyfile(out/'Hud/150.png',dst/'HUD.png')
    # The h11 portrait and cursor are native controls.
    shutil.copyfile(out/'Help/DefineSprite_3814_wfbsaveme/1.png',dst/'BookHelp.png')
    # Keep the original lettering. The tile background, controls and portrait
    # are independent of the SWF cursor and the seams in the exported panel.
    shutil.copyfile(out/'Cave/DefineSprite_3972_wsilvertalk/1.png',dst/'CaveLabels.png')
    shutil.copyfile(out/'Advice/DefineSprite_3983_wsilvertalk2/1.png',dst/'AdviceLabels.png')
    # Only the stone, Enter label and frame (including the page separator)
    # belong on the backing. The badge and both arrows change on each page.
    shutil.copyfile(out/'Award/DefineSprite_3663_wachievement/1.png',dst/'Award.png')
    shutil.copyfile(out/'Bag/DefineSprite_3679_wbag/1.png',dst/'Bag.png')
    shutil.copyfile(out/'Timer/DefineSprite_3209_gspecial3/2.png',dst/'TrialArt3.png')
    shutil.copyfile(out/'Road/DefineSprite_3301_gspecial6/2.png',dst/'TrialArt6.png')
    shutil.copyfile(out/'RoadFrame/DefineSprite_3301_gspecial6/2.png',dst/'RoadFrame.png')
    shutil.copyfile(out/'Mage/DefineSprite_3370_gspecial7/2.png',dst/'TrialArt7.png')
    shutil.copyfile(src/'sprites/DefineSprite_3572/1.png',dst/'Charge.png')
    # Sprite 2965 has an empty dispatch frame then the same icons as the gallery.
    for i in range(1,51):
        with Image.open(src/'sprites/DefineSprite_2965'/f'{i+1}.png') as a, Image.open(dst/f'Achievement{i}.png') as b:
            assert a.convert('RGBA').tobytes()==b.convert('RGBA').tobytes()
if __name__=='__main__':
    with tempfile.TemporaryDirectory() as temp:
        export(sys.argv[1],Path(temp))
        pack(Path(temp))
