"""Build Ludork tracks directly from the SWF display list and unpacked shape fills.

Never read a rendered sprite or stage frame. A track is a placement depth,
including nested depths and the fill index for a multi-bitmap shape. FFDec
rasterizes only individual vectors, morph ratios and tinted shape variants
which cannot be represented by Ludork's position/rotation/scale keys.
"""
import math
import re
import shutil
import struct
import subprocess
from collections import defaultdict
from functools import lru_cache
from pathlib import Path
from xml.etree import ElementTree as ET
from swf import body, data, main, u
from achievement import tag

ROOT=Path('Reference/xxmt2_output')
DEST=Path('Assets/Animations/XX2')
IDENTITY=(1,0,0,1,0,0)
PLAIN=(256,256,256,256,0,0,0,0)


def compose(a,b):
    x,y,c,d,tx,ty=a
    i,j,k,l,u,v=b
    return (x*i+c*j,y*i+d*j,x*k+c*l,y*k+d*l,x*u+c*v+tx,y*u+d*v+ty)


def matrix(node):
    if node is None:return IDENTITY
    return (float(node.get('scaleX',1)),float(node.get('rotateSkew0',0)),
            float(node.get('rotateSkew1',0)),float(node.get('scaleY',1)),
            int(node.get('translateX',0))/20,int(node.get('translateY',0))/20)


def color(node):
    if node is None:return PLAIN
    return tuple(int(node.get(c+key,default)) for key,default in [('MultTerm',256),('AddTerm',0)]
                 for c in ('red','green','blue','alpha'))


def tint(a,b):
    return tuple(round(a[i%4]*b[i]/256)+(a[i] if i>=4 else 0) for i in range(8))


def encode_color(cx):
    add,mul=cx[4:]!=PLAIN[4:],cx[:4]!=PLAIN[:4]
    vals=(cx[:4] if mul else ())+ (cx[4:] if add else ())
    bits=max(abs(v).bit_length()+1 for v in vals)
    s=f'{int(add):01b}{int(mul):01b}{bits:04b}'+''.join(format(v%(1<<bits),f'0{bits}b') for v in vals)
    return int(s.ljust((len(s)+7)//8*8,'0'),2).to_bytes((len(s)+7)//8,'big')


def state(stream):
    active={}
    result=[]
    for item in stream:
        kind=item.get('type')
        if kind=='ShowFrameTag':
            result.append(active.copy())
        elif kind=='PlaceObject2Tag':
            depth=int(item.get('depth'))
            prev=active.get(depth) if item.get('placeFlagMove')=='true' else None
            symbol,placed,mat,cx,ratio=prev or (None,0,IDENTITY,PLAIN,0)
            if item.get('placeFlagHasCharacter')=='true':
                symbol=int(item.get('characterId'))
                placed=len(result)
            if item.find('matrix') is not None:mat=matrix(item.find('matrix'))
            if item.find('colorTransform') is not None:cx=color(item.find('colorTransform'))
            if item.get('placeFlagHasRatio')=='true':ratio=int(item.get('ratio'))
            active[depth]=symbol,placed,mat,cx,ratio
        elif kind=='RemoveObject2Tag':
            active.pop(int(item.get('depth')),None)
    return result


class Layers:
    def __init__(self,xml):
        tags=ET.parse(xml).getroot().find('tags')
        self.frames={0:state(tags)}
        self.shapes={}
        self.variants=defaultdict(dict)
        self.originals=set()
        for t in tags:
            kind=t.get('type')
            if kind=='DefineSpriteTag':
                self.frames[int(t.get('spriteId'))]=state(t.find('subTags'))
            elif kind.startswith(('DefineShape','DefineMorphShape','DefineText')):
                key=t.get('shapeId') or t.get('characterId') or t.get('characterID')
                if key:self.shapes[int(key)]=t

    @lru_cache(None)
    def fills(self,idx):
        file=ROOT/f'shapes/{idx}.svg'
        if not file.exists():return []
        group=ET.parse(file).getroot()
        paths=group.findall('.//{*}path')
        matrices={item.get('id'):item.get('patternTransform') for item in group.findall('.//{*}pattern')}
        found=[]
        for path in paths:
            bitmap=path.get('{https://www.free-decompiler.com/flash}fill-bitmapId')
            style=re.search(r'url\(#([^)]+)',path.get('style',''))
            if not bitmap or not style:return []
            tr=matrices[style[1]]
            m=tuple(map(float,tr[7:-1].split(',')))
            source=ROOT/f'images/{bitmap}.png'
            if not source.exists():return []
            # Tiled and clipped fills need their vector outline as a mask.
            w,h=struct.unpack('>II',source.read_bytes()[16:24])
            numbers=list(map(float,re.findall(r'-?\d+(?:\.\d+)?',path.get('d'))))
            rect=(min(numbers[::2]),min(numbers[1::2]),max(numbers[::2]),max(numbers[1::2]))
            corners=[compose(m,(1,0,0,1,x,y))[4:] for x in (0,w) for y in (0,h)]
            bounds=tuple(f(pt[i] for pt in corners) for f in (min,max) for i in (0,1))
            if any(abs(a-b)>.5 for a,b in zip(rect,bounds)):return []
            found.append((bitmap,compose(m,(1,0,0,1,w/2,h/2))))
        return found

    def leaf(self,idx,ratio,cx):
        shape=self.shapes[idx]
        if cx==PLAIN and (fills:=self.fills(idx)):
            for bitmap,tr in fills:
                self.originals.add(bitmap)
                yield f'Images/{bitmap}.png',tr
            return
        bounds=[node for node in shape if node.tag in ('shapeBounds','startBounds','endBounds','textBounds')]
        if not bounds:raise ValueError((idx,shape.attrib))
        if 'Morph' not in shape.get('type'):ratio=0
        variants=self.variants[idx]
        path=variants.setdefault((ratio,cx),f'Shapes/{idx}_{len(variants)+1}.png')
        x,y=[(min(float(b.get(axis+'min')) for b in bounds)+max(float(b.get(axis+'max')) for b in bounds))/40
             for axis in ('X','Y')]
        yield path,(1,0,0,1,x,y)

    def visit(self,idx,index,depths=None,transform=IDENTITY,cx=PLAIN,track=(),*,child_age=0,symbols=None):
        display=self.frames[idx]
        if not display:return
        for depth,(child,start,local,mod,ratio) in sorted(display[index%len(display)].items()):
            if depths is not None and depth not in depths:continue
            key=track+(depth,)
            tr=compose(transform,local)
            rgba=tint(cx,mod)
            if rgba[3]==0 and rgba[7]==0:continue
            if symbols:child=symbols.get(child,child)
            if child in self.frames:
                yield from self.visit(child,index-start+child_age,transform=tr,cx=rgba,track=key)
            else:
                for part,(asset,m) in enumerate(self.leaf(child,ratio,rgba)):
                    a,b,c,d,x,y=compose(tr,m)
                    sx,sy=math.hypot(a,b),math.hypot(c,d)
                    if min(sx,sy)<.001:continue
                    flip=a*d-b*c<0
                    angle=math.degrees(math.atan2(-b if flip else b,-a if flip else a))
                    yield key+(part,),asset,(x,y,angle,sx,sy,flip)

    def export(self,jar,temp,destination=DEST):
        # Each temporary sprite contains exactly one shape, at identity
        # transform. Its frames are variants of that shape, never scene frames.
        for bitmap in self.originals:
            dest=destination/f'Images/{bitmap}.png'
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(ROOT/f'images/{bitmap}.png',dest)
        stream=bytearray(body[:(5+4*(body[0]>>3)+7)//8+4])
        end=next(i for i,(kind,_) in enumerate(main) if kind==0)
        for kind,payload in main[:end]:stream.extend(tag(kind,payload))
        first=5000
        for tmp,(idx,variants) in enumerate(self.variants.items(),first):
            payload=bytearray(struct.pack('<HH',tmp,len(variants)))
            for ratio,cx in variants:
                flags=6+(8 if cx!=PLAIN else 0)+(16 if ratio else 0)
                obj=struct.pack('<BHHB',flags,1,idx,0)
                if cx!=PLAIN:obj+=encode_color(cx)
                if ratio:obj+=struct.pack('<H',ratio)
                payload+=tag(26,obj)+tag(1,b'')+tag(28,struct.pack('<H',1))
            stream+=tag(39,payload+tag(0,b''))
        stream+=tag(0,b'')
        swf=temp/'symbols.swf'
        swf.write_bytes(b'FWS'+data[3:4]+struct.pack('<I',len(stream)+8)+stream)
        subprocess.run(['java','-Djava.awt.headless=true','-jar',str(jar),'-selectid',
            f'{first}-{first+len(self.variants)-1}','-export','sprite',str(temp/'out'),str(swf)],check=True)
        (destination/'Shapes').mkdir(parents=True,exist_ok=True)
        for tmp,variants in enumerate(self.variants.values(),first):
            for n,path in enumerate(variants.values(),1):
                shutil.copyfile(temp/f'out/DefineSprite_{tmp}/{n}.png',destination/path)
        print(len(self.originals),'original bitmaps,',len(self.variants),'vector/tinted symbols,',
              sum(map(len,self.variants.values())),'variants')
