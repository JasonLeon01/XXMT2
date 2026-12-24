"""Import the supplied mting.swf export into Ludork authoring files. Run from project root."""
import csv, json, re, shutil, math, os, sys
from pathlib import Path as P
from PIL import Image
from openpyxl import load_workbook
from swf import sprites,frames,u
root=P('Reference/xxmt2_output')
def read(p):return json.loads(P(p).read_text())
def write(p,d):
    p=P(p);p.parent.mkdir(exist_ok=True,parents=True)
    if p.exists() and (d.get('type')=='blueprint' or 'graph' in d):
        old=read(p)
        if {k:v for k,v in old.items() if k!='compiledContent'}==d:return
    p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n')
def patch(p,**vals):
    d=read(p)
    for k,v in vals.items():d[k]['value']=v
    write(p,d)
def luastr(x):return json.dumps(x,ensure_ascii=False)
def lua(x):
    if isinstance(x,dict):return '{'+','.join('['+luastr(k)+']='+lua(v) for k,v in x.items())+'}'
    if isinstance(x,list):return '{'+','.join(map(lua,x))+'}'
    return luastr(x)
def script(c):
    p=next((root/'scripts').glob('DefineSprite_*_'+c+'/frame_1/DoAction.as'),None)
    return p.read_text() if p else ''
def spr(c,n=1):
    a=next((root/'sprites').glob('DefineSprite_'+(str(c) if isinstance(c,int) else '*_'+c)))
    return a/(str(n)+'.png')
def atlas(images,cols,dest):
    pic=Image.new('RGBA',(cols*32,32*math.ceil(len(images)/cols)))
    for i,f in enumerate(images):
        t=Image.open(f).convert('RGBA')
        pic.paste(t,(32*(i%cols),32*(i//cols)))
    pic.save(dest)
def meta(fn,params,ret='none'):
    p=[x.split(':') for x in params.split()]
    r='{}, ExecSplit={"default",default="nil"}'
    if ret=='fork':r='{"result",result="int"},ExecSplit={"Yes","No",Yes={0},No={1}}'
    elif ret=='wait':r='{"result",result={"Engine","AsyncOperation"}},Latent=true,LatentStates={"Continue","Cancel",Continue={true},Cancel={false}}'
    elif ret!='none':r='{"result",result="'+ret+'"},Pure=true'
    return fn+'={type="function",parameters={'+''.join(luastr(k)+',' for k,v in p)+''.join(k+'='+luastr(v)+',' for k,v in p)+'},["return"]='+r+'},\n'
def node(fn,*args):return (fn,list(args))
def link(i,j,outp=0,inp=0,kind='Exec'):
    return dict(left=i,right=j,leftOutPin=outp,rightInPin=inp,linkType=kind)
class Graph:
    def __init__(self):self.nodes=[];self.links=[]
    def add(self,cmd,x,y):
        f,args=cmd
        if '.' not in f:f='GlobalFunctions.Tower.'+f
        self.nodes.append(dict(nodeFunction=f,params=args,pos=[x*480,y*320]))
        return len(self.nodes)-1
    def chain(self,commands,prev=None,x=0,y=0,out=0):
        for cmd in commands:
            if isinstance(cmd,dict):
                self.chain(cmd['yes'],prev,x,y);self.chain(cmd['no'],prev,x,y+1,1);return
            i=self.add(cmd,x,y)
            if prev is not None:self.links.append(link(prev,i,out))
            if cmd[0]=='GlobalFunctions.Utils.IF':
                self.links.append(link(prev,i,0,0,'Params'))
            prev=i;out=0;x+=1
    def graph(self,event='onCollision'):
        return dict(nodeGraph={event:dict(nodes=self.nodes,links=self.links)},startNodes={event:0 if self.nodes else None})
def bp(name,c,cmds,parent='Source.MapActors.ConditionalActor.ConditionalActor',event='onCollision',**extras):
    g=Graph();g.chain(cmds)
    tex=f'/Game/Assets/Characters/XX2/{c}.png'
    attrs=dict(texturePath=tex,defaultRect=[[0,0,32,32]],collisionEnabled=True,animatable=False,**extras)
    if c.startswith(('m','h')) or c in DRAGON or c in ('f4','f7'):
        attrs.update(animatable=True)
    write('Data/Blueprints/XX2/'+name+'.json',dict(type='blueprint',parent=parent,attrs=attrs,graph=g.graph(event)))
words={}
def loc(k,v):
    if k in words:assert words[k]==v,(k,v)
    words[k]=v
    return '{'+k+'}'
def screen(c,x=0,y=0):
    return 'M'+c[1:].replace('_','_')
def read_tower():
    raw=[line for line in (root/'scripts/frame_90/DoAction.as').read_text().splitlines()
         if re.match(r'^m[0-9_]+ = ',line)]
    return {screen(l.split(' ')[0]):l.split('"')[1].strip('$').split('$') for l in raw}
SPLIT={6,7,8,9,21,22,23}
GOLD_PARTS={f'w{i}' for i in range(37,45)}
DRAGON={f'w{i}' for i in range(6,14)} | GOLD_PARTS
def join_routes():
    # Each pair occupies disjoint 4-connected components of the same physical floor.
    original=read_tower()
    for f in sorted(SPLIT):
        a,b=(original.pop(f'M{f}_{branch}') for branch in (0,1))
        for i,x in enumerate(a):
            if x.startswith('w'):continue
            for j in [i,i+1,i-1,i+11,i-11]:
                if 0<=j<121 and abs(j%11-i%11)<=1:
                    assert b[j].startswith('w'), (f,i,j)
        original[f'M{f}']=[second if first==('w1' if f<10 else 'w35') else first for first,second in zip(a,b)]
    return {f'M{f}':original[f'M{f}'] for f in range(1,26)}
maps=join_routes()
# The princess and the demon replace the first and top floors in the same save.
returns={key:re.search(r'_root\.'+key.lower()+r' = "([^"]+)"',script(c))[1].strip('$').split('$')
         for key,c in [('M1','h9'),('M25','m42')]}
codes=sorted(set().union(*maps.values(),*returns.values(),GOLD_PARTS,{'i14','i16','m71'}))
syms={v:int(i) for i,v in csv.reader((root/'symbolClass/symbols.csv').open(),delimiter=';')}
source=(root/'scripts/frame_131/DoAction.as').read_text()
def lines(s,k,face,name=None):
    out=[]
    match=re.search(r'msg.name\[2\] = "([^"]+)"',s)
    name=name or (match[1] if match else '')
    for raw in re.findall(r'msg.msg(?:.push\(|\[0\] = )(.*?)(?:\))?;\s*$',s,re.M):
        if raw.startswith('"8getAchievement-nachieve-'):
            out.append(node('Prize','n'+re.search(r'nachieve-(\d+)',raw)[1]))
            continue
        if raw.startswith('"8'):continue
        raw=re.sub(r'" \+ _root\.(?:machar\.)?(maxcharge|maxtired|criatk|cridef)(?: \+ "|$)',lambda m:'@'+m[1]+('"' if not m[0].endswith('"') else ''),raw)
        text=json.loads(raw)
        who=text[0];v=text[1:].replace('@maxcharge','@charge')
        if face=='h11':
            if 'Facebook' in v:v='我能打开哔哩哔哩的个人空间。想去看看时，再和我说话吧！'
            if '分享' in v:v='往后的冒险中还有我的同伴，记得去找他们聊聊。'
        if k.startswith('m_11_10_11'):
            v=v.replace('按了 D 后再按一次 D','按 D 打开心镜，选中怪物再确认').replace('再确认 。','再确认。')
        key='XX_'+k+'_'+str(sum(cmd[0] in ('Say','MessageBox') for cmd in out))
        if who=='9':
            out.append(node('MessageBox',loc(key,v)))
            continue
        speaker,portrait={'0':('勇者','hero'),'1':('公主','h9')}.get(who,(name,face))
        out.append(node('Say',loc(key+'_Name',speaker),loc(key,v),portrait))
    assert out,(k,s)
    return out
def dialog(c,f,x,y,repeat=False):
    k=f'm_{f}_{x}_{y}'
    s=script(c)
    if c=='h11':s=s.split('if(mapkey == "m_3")')[1].split('else if(mapkey')[0]
    elif c!='h9':s=s.split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0]
    n=re.search(r'msg.name\[2\] = "([^"]+)"',s)
    if c=='h2' and f==25:
        # The other identifications require objects from the later towers.
        s=s.split('if(_root.balleffect')[0]
        s=s.split('else if(_root.checkEvent')[0] if not repeat else s.rsplit('\n      else\n',1)[-1]
    else:
        s=s.split('\n      else\n')[-1 if repeat else 0].split('else if(_root.triggerEvent')[0]
    return lines(s,k+('_Again' if repeat else ''),'m32' if c=='f5' else c,n[1] if n else None)

def dragon_elder():
    s=script('h7').split('mapkey == "m_17_6_1"')[1].split('else if(mapkey')[0]
    def speech(source,mode):return lines(source,'dragon_'+mode,'h7','老人')
    branch,again=s.split('\n      else\n')
    dead,more=branch.split('else if(_root.machar.mylv')
    strong,weak=more.split('\n         else\n')
    once=[node('SetFlag','dragonElder')]
    moved=once+speech(strong,'strong')+[node('Place','Elder17',6,0),node('Remove')]
    return [node('Flag','dragonElder'),dict(yes=speech(again,'again'),no=[
        node('DragonReady'),dict(no=once+speech(dead,'dead'),yes=[
            node('LevelAtLeast',26),dict(yes=moved,no=speech(weak,'weak'))])])]
def defeat(c):
    if c=='m2':return [node('SetFlag','dragonDead'),node('ClearDragon')]
    if c=='m71':return [node('SetFlag','dragonDead'),node('ClearDragon'),node('DragonTiles','loot'),node('Prize','n31')]
    if c=='m24':return [node('SetFlag','mageDead'),node('Place','Down',5,3)]
    if c=='m42':return lines(script(c),'returnKing','m42')+[node('SetFlag','kingDead'),node('Place','Up',5,0),node('Rebuild','M25')]
    return []
def npc(c,f,x,y):
    if c=='h9':return [node('JoinPrincess')]+dialog(c,f,x,y)+[node('Remove')]
    if c=='h2' and f==25:
        once=[node('SetFlag','converter')]+dialog(c,f,x,y)+[node('Place','Elder25',4,1),node('Remove')]
        repeat=dialog(c,f,x,y,True)
        return [node('Flag','princess'),dict(no=repeat,yes=[node('Flag','converter'),dict(no=once,yes=repeat)])]
    if c=='h3' and f==13:
        return [node('Flag','keySeller'),dict(yes=[node('Shop','keys')],no=[node('SetFlag','keySeller')]+dialog(c,f,x,y))]
    if c=='h8' and f==16:return [node('Flag','hpSold'),dict(yes=dialog(c,f,x,y,True),no=[node('Shop','heal')])]
    if c=='h7' and f==17:return dragon_elder()
    if c=='h5':return [node('Shop','xp')]
    if c=='h6':return [node('Shop','gold')]
    if c=='h8' and f==6:return [node('Flag','blueSold'),dict(yes=dialog(c,f,x,y,True),no=[node('Shop','blue')])]
    if c=='h11':
        share=[node('Ask',loc('XX_WEB','打开哔哩哔哩个人空间？')),node('Engine.OpenWebView','https://space.bilibili.com/8183775'),node('GlobalFunctions.Utils.IF',False),node('Prize','n24')]
        if f!=3:return share
        return [node('Flag','facebook'),dict(no=[node('SetFlag','facebook')]+dialog(c,f,x,y),yes=share)]
    if c=='h2' and f in [1,2,5,11]:
        flag='elder'+str(f)
        once=[node('SetFlag',flag)]
        if f==2:once.append(node('Add','door',3))
        if f==5:once.append(node('Give','Teleport',1))
        once.extend(dialog(c,f,x,y))
        return [node('Flag',flag),dict(no=once,yes=[node('Shop','door')] if f==2 else dialog(c,f,x,y,True))]
    return dialog(c,f,x,y)
def dragon_event():
    return script('f5').split('mapkey == "m_17_3_6"')[1].split('else if(mapkey')[0]

def dragon_tiles():
    # Original grid coordinates are one-based. Move the whole 3x3 sprite,
    # including the battle tile, then use the death script's relative drops.
    gold=[(code,int(x)-1,int(y)-1) for code,x,y in re.findall(r'8chgrid-(\w+)-(\d+)-(\d+)',dragon_event())]
    loot=[(re.search(r'changeme = "(\w+)"',script('m71'))[1],2,4)]
    for code,dx,dy in re.findall(r'chgrid\("(\w+)",idx([ +\-0-9]*),idy([ +\-0-9]*)\)',script('m71')):
        loot.append((code,2+int(dx.replace(' ','') or '0'),4+int(dy.replace(' ','') or '0')))
    result={}
    for phase,items in [('gold',gold),('loot',loot)]:
        assert len(items)==9 and {(x,y) for _,x,y in items}=={(x,y) for x in range(1,4) for y in range(2,5)}
        result[phase]=[]
        for code,x,y in items:
            folder={'i':'Items','m':'Enemies','w':'Events'}[code[0]]
            result[phase].append([x,y,f'{folder}/BP_{code}',f'M17_{x+1}_{y+1}_{code}'])
    return result

def entrance_layers(m,ground):
    # Keep the player and switch on permanent layers. The two layouts include
    # their own terrain and actors. Both remain visible in the editor by default.
    import copy
    normal,blank=m['layers']['floor'],m['layers']['default']
    normal['layerName']='normal'
    actors=m['actors']['default']
    m['layerOrder']=['floor','normal','gledi','default']
    m['layers']={name:dict(copy.deepcopy(blank),layerName=name) for name in m['layerOrder']}
    m['layers']['normal']=normal
    m['actors']={'floor':[dict(bp='Data.Blueprints.XX2.Events.BP_Entrance',tag='M1_Switch',position=[0,0])],
                 'normal':actors,'gledi':[],'default':[]}
    for i,code in enumerate(returns['M1']):
        x,y=i%11,i//11
        m['layers']['gledi']['tiles'][y][x]=ground.index(code) if code in ground else 0
        if code in ground:continue
        bpname={'f5':'Events.BP_Return','m42':'Enemies.BP_m42'}.get(code,'Items.BP_'+code)
        m['actors']['gledi'].append(dict(bp='Data.Blueprints.XX2.'+bpname,
            tag=f'M1_return_{x+1}_{y+1}_{code}',position=[x,y]))

def generate_doors():
    # Ludork plays the active frames left to right and removes the actor at the end.
    # Frame 7 of each Flash door is the empty frame that switches the tile to f3.
    parents={'d1':'Y','d2':'B','d3':'R','d4':'General'}
    for code in sorted(c for c in codes if c.startswith('d')):
        path='Assets/Characters/XX2/'+code+'.png'
        atlas([spr(code,i) for i in range(1,7)],6,path)
        gate=next(u(body) for _,kind,body in frames(sprites[syms[code]]) if kind==15)
        sound=f'Assets/Sounds/XX2/{gate}.mp3'
        shutil.copyfile(root/f'sounds/{gate}.mp3',sound)
        attrs=dict(texturePath='/Game/'+path,defaultRect=[[0,0,32,32]],
                   openInterval=1/26,gateSE='/Game/'+sound)
        door=dict(type='blueprint',attrs=attrs)
        if code in parents:
            door['parent']='Data.Blueprints.Doors.BP_Door_'+parents[code]
            attrs['scriptMixin']=True
        else:
            assert code=='d5'
            door['parent']='Source.MapActors.DoorBase.DoorBase'
            graph=Graph()
            graph.add(node('GuardsCleared'),0,0)
            graph.nodes.append(dict(nodeFunction='openDoor',params=['self'],pos=[480,0]))
            graph.links.append(link(0,1))
            door['graph']=graph.graph()
        write('Data/Blueprints/XX2/Doors/BP_'+code+'.json',door)
    # Before the player uses the portable door, s1 is just a collidable wall.
    for c in ['s1','s2']:bp('Doors/BP_'+c,c,[])

def generate():
    patch('Data/Configs/System.json',gameSize=[570,460],titleBackgroundFile='/Game/Assets/System/XX2/Opening/7.png',startMap='M1.json',startPos=[5,10],title=loc('XX_TITLE','新新魔塔2'))
    patch('Data/Configs/Gameplay.json',enemyDamageHintLevel=2,enemyDefeatShatterEffectEnabled=False,maxSaveSlots=500,enableShopRecord=True,hideDisconnectedRegions=True)
    for i in [3680,3681]:shutil.copyfile(root/f'sounds/{i}.mp3',f'Assets/Musics/{i}.mp3')
    sounds={'cursorSE':3917,'decisionSE':3915,'cancelSE':3128,'buzzerSE':3919,'shopSE':3918,'gateSE':3914,'stairSE':3916,'getSE':157,'equipSE':3915}
    for i in set(sounds.values())|{3634,1655,1644,3292,3920,2785,1632,1621,4010,3848}:
        if (root/f'sounds/{i}.mp3').exists():shutil.copyfile(root/f'sounds/{i}.mp3',f'Assets/Sounds/XX2/{i}.mp3')
    patch('Data/Configs/Audio.json',titleBGM='',**{k:f'/Game/Assets/Sounds/XX2/{i}.mp3' for k,i in sounds.items()})
    p=read('Data/General/Player.json');p['members']['Bravor'].update(name=loc('XX_HERO','勇者'),MAXHP=99999999,HP=900,ATK=10,DEF=10,particleKey='')
    write('Data/General/Player.json',p)
    atlas([spr(4140,k+i) for k in [1,12,23,34] for i in [0,2,0,7]],4,'Assets/Characters/XX2/hero.png')
    p=read('Data/Blueprints/Players/BP_Bravor.json');p['attrs']=dict(ID='Bravor',texturePath='/Game/Assets/Characters/XX2/hero.png',speed=160,direction=3);p.pop('compiledContent',None);write('Data/Blueprints/Players/BP_Bravor.json',p)
    # Sprite 4128 follows the hero, but never changes collision or save records.
    atlas([spr(4128,k+i) for k in [1,12,23,34] for i in [0,2,0,7]],4,'Assets/Characters/XX2/princess.png')
    write('Data/Blueprints/XX2/Events/BP_Princess.json',dict(type='blueprint',
        parent='Source.MapActors.ConditionalActor.ConditionalActor',attrs=dict(
            texturePath='/Game/Assets/Characters/XX2/princess.png',defaultRect=[[0,0,32,32]],
            collisionEnabled=False,animatable=False),graph=Graph().graph()))
    generate_doors()
    for c in codes:
        if c.startswith('d'):continue
        dst='Assets/Characters/XX2/'+c+'.png'
        if c in DRAGON or c in ['f4','f7']:
            frameset=syms[c] if c in DRAGON else syms[c]-1
            paths=sorted(spr(c if c in DRAGON else frameset).parent.glob('*.png'),key=lambda p:int(p.stem))
            atlas([paths[i*len(paths)//4] for i in range(4)],4,dst)
        elif c.startswith(('h','m')):
            nested=syms[c]-1
            paths=sorted(spr(nested).parent.glob('*.png')) if nested in sprites else []
            if not paths or Image.open(paths[0]).size!=(32,32):paths=[spr(c)]
            atlas([paths[i*len(paths)//4] for i in range(4)],4,dst)
        else:shutil.copyfile(spr(c),dst)
    ground=['f3','f6','w1','w2','w3','w30','w31','w32','w33','w34','w35']
    assert set(ground[2:]) | DRAGON == {c for c in codes if c.startswith('w')}
    atlas([spr(c) for c in ground],len(ground),'Assets/Tilesets/XX2.png')
    write('Data/Tilesets/XX2.json',dict(type='tileset',name='XX2',dir4=[[True]*4 for c in ground],passable=[not c.startswith('w') for c in ground],fileName='/Game/Assets/Tilesets/XX2.png',materials={},surfaceProperties={},materialParameters={}))
    monsters=read('Data/General/Enemy.json')
    for field,default in [('chargeLimit',40),('strikeEffect','g2'),('stickyHit',False),('criticalPercent',200)]:
        monsters['params'][field]=dict(type={int:'int',str:'string',bool:'bool'}[type(default)],defaultValue=default,comment='XXMT2 '+field)
        for row in monsters['members'].values():row.setdefault(field,default)
    db={'units':{},'stairs':{}}
    for c in codes:
        if c.startswith('m'):
            vals=dict(re.findall(r'^(\w+) = (.*?);',script(c),re.M))
            num=lambda k:int(vals[k])
            name=json.loads(vals['myname']);spec=json.loads(vals.get('special','""'))
            info=dict(hp=num('myhp'),atk=num('myatk'),defense=num('mydef'),gold=num('mygold'),xp=num('myexp'),hits=num('mytimes'),limit=num('maxcharge'),magic='魔法' in spec,fx=vals.get('myatktype','"g2"').strip('"'))
            db['units'][c]=True
            d=dict(name=loc('XX_MON_'+c,name),desc=loc('XX_SPEC_'+c,spec),MAXHP=info['hp'],ATK=info['atk'],DEF=info['defense'],EXP=info['xp'],GOLD=info['gold'],drops={},special={'MultiHit':info['hits']} if info['hits']>1 else ({'Magic':True} if info['magic'] else {}),animationKey='',particleKey='')
            d.update(chargeLimit=info['limit'],strikeEffect=info['fx'],stickyHit=c in ('m14','m56'),criticalPercent=250 if c in ('m29','m30') else 200)
            monsters['members'][c]=d
            after=defeat(c)
            bp('Enemies/BP_'+c,c,after,'Source.MapActors.Enemy',event='onDefeat' if after else 'onCollision',ID=c)
        elif c.startswith('i'):
            effects={'i1':[('Give','KEY_Y',1)],'i2':[('Give','KEY_B',1)],'i3':[('Give','KEY_R',1)],'i4':[('Add','ATK',2)],'i5':[('Add','DEF',2)],'i6':[('Add','maxcharge',-1)],'i7':[('Add','HP',150)],'i8':[('Add','HP',400)],'i9':[('Clear','weak')],'i10':[('Clear','poison')],'i11':[('Add','GOLD',200)],'i18':[('Add','LEVEL',1),('Add','HP',400),('Add','ATK',5),('Add','DEF',5)],'i24':[('Add','EXP',5)],'i35':[('Add','ATK',5),('Add','criatk',6),('SetFlag','book'),('Prize','n26')],'i41':[('Add','regen',2)]}
            effects.update(i14=[('SetFlag','gemPickaxe'),('Prize','n13')],i16=[('SetFlag','swordCharm'),('Prize','n4')])
            effects.update(i12=[('Give','KEY_Y',1),('Give','KEY_B',1),('Give','KEY_R',1)],i42=[('Add','maxtired',2)])
            for book,flag in [('i30','shield'),('i31','crystal'),('i36','drain'),('i37','crimson')]:
                guard=book in ('i30','i31')
                effects[book]=[('Add','DEF' if guard else 'ATK',5),('Add','cridef' if guard else 'criatk',-6 if guard else 6),
                               ('SetFlag',flag),('Prize','n27' if guard else 'n26')]
            label=re.search(r'showMsgBox\("([^"]+)"',script(c))[1]
            bp('Items/BP_'+c,c,[node(*a) for a in effects[c]]+[node('NotifyPickup',c,loc('XX_ITEM_'+c,label)),node('Remove')])
    write('Data/General/Enemy.json',monsters)
    # Keep the template's onOverlap graph and player check on the parent.
    # All four Flash stair symbols use the native MOTA transfer and recording path.
    for code,direction in [('f1','Down'),('f2','Up'),('f38','Down'),('f39','Up')]:
        write(f'Data/Blueprints/XX2/Events/BP_Stair_{code}.json',dict(type='blueprint',
            parent='Data.Blueprints.Teleportations.BP_'+direction+'stair',graph=Graph().graph(),
            attrs=dict(texturePath=f'/Game/Assets/Characters/XX2/{code}.png',
                       defaultRect=[[0,0,32,32]],collisionEnabled=False,animatable=False,
                       stairSE='/Game/Assets/Sounds/XX2/3914.mp3')))
    originals=read_tower()
    db['rebuild']={}
    db['dragon']=dragon_tiles()
    for code in sorted(GOLD_PARTS):bp('Events/BP_'+code,code,[])
    switch=Graph()
    toggle='GlobalFunctions.GameMap.SetLayerVisible'
    switch.chain([node('Flag','mageDead'),dict(
        yes=[node(toggle,'normal',False),node(toggle,'gledi',True)],
        no=[node(toggle,'gledi',False),node(toggle,'normal',True)])])
    write('Data/Blueprints/XX2/Events/BP_Entrance.json',dict(type='blueprint',parent='Engine.Actor',
        attrs=dict(collisionEnabled=False,animatable=False),graph=switch.graph('onCreate')))
    db['spawn']={'Down':'Events/BP_Stair_f1','Up':'Events/BP_Stair_f2','Elder17':'Events/BP_M17_6_1_h7','Elder25':'Events/BP_Elder25'}
    bp('Events/BP_Elder25','h2',npc('h2',25,5,3))
    bp('Events/BP_Exit','f7',[node('MessageBox',loc('XX_END','主塔已完成。魔法阵通往魔塔，本次复刻到此为止。'))])
    s=script('f5').split('else if(_root.triggerEvent("mapevent",1))')[1].split('else if(mapkey')[0]
    bp('Events/BP_Return','f5',[node('EnterTile',5,9)]+lines(s,'returnStart','m42')+[node('Remove')])
    for key,cells in returns.items():
        if key=='M1':continue
        assert len(cells)==121
        changes=dict(remove=[],tiles=[],add=[])
        # Persist only the story changes. Reuse the same map ID and visited floor.
        for i,(before,after) in enumerate(zip(maps[key],cells)):
            x,y=i%11,i//11
            if before==after:continue
            if before not in ground:changes['remove'].append(f'{key}_{x+1}_{y+1}_{before}')
            if before in ground or after in ground:changes['tiles'].append([x,y,ground.index(after) if after in ground else 0])
            if after not in ground:
                if after=='f1':continue # spawned when the mage died
                dest={'h2':'Events/BP_Elder25','f7':'Events/BP_Exit','d5':'Doors/BP_d5'}[after]
                changes['add'].append([x,y,dest,f'{key}_return_{x+1}_{y+1}_{after}'])
        db['rebuild'][key]=changes
    for key,cells in maps.items():
        f=int(key[1:])
        assert len(cells)==121
        name='主塔 '+str(f)+' 层'
        m=read('Tools/Import/MapBase.json');m.update(width=11,height=11,actors={'floor':[],'default':[]},layers={},mapName=loc('XX_'+key,name),layerOrder=['floor','default'],ambientLight=[255]*4,BPClassVarChanged={},bgm='/Game/Assets/Musics/'+('3680' if f==1 else '3681')+'.mp3')
        def empty():return [[None]*11 for _ in range(11)]
        for layer in m['layerOrder']:m['layers'][layer]=dict(layerName=layer,layerTileset='XX2',tiles=empty(),autoTiles=empty(),actors=[])
        db['stairs'][key]=[]
        for pos,c in enumerate(cells):
            x,y=pos%11,pos//11
            m['layers']['floor']['tiles'][y][x]=ground.index(c) if c in ground else 0
            if c in ground:continue
            tag=f'{key}_{x+1}_{y+1}_{c}'
            path={'i':'Items','m':'Enemies','d':'Doors','s':'Doors'}.get(c[0])
            if c in DRAGON:
                bpname='Events/BP_'+c
                bp(bpname,c,[])
            elif c=='f4':
                bpname='Events/BP_Lava'
                bp(bpname,c,[node('Lava')])
            elif c=='f5' and f==17:
                bpname='Events/BP_DragonPath'
                message=lines(dragon_event(),'goldDragon','m2')
                transform=[node('Clear','gemPickaxe'),node('SetFlag','dragonTransformed')]+message+[node('DragonTiles','gold')]
                bp(bpname,c,[node('EnterTile',x,y),node('Flag','gemPickaxe'),dict(no=[],yes=[
                    node('DragonReady'),dict(no=[],yes=transform)])])
            elif path:bpname=path+'/BP_'+c
            elif c in ('f1','f2','f38','f39'):
                up=c in ('f2','f39')
                side=2 if f in SPLIT and originals[key+'_1'][pos]==c else 1
                target='M'+str(f+(1 if up else -1))
                # Legacy saves only identified visited areas, not every staircase.
                other=originals.get(target+'_1')
                targetSide=2 if other and other[pos] in ('f1','f2','f38','f39') else 1
                db['stairs'][key].append(dict(x=x,y=y,target=target,up=up,side=side,targetSide=targetSide,tag=tag))
                bpname='Events/BP_Stair_'+c
            else:
                bpname='Events/BP_'+tag
                if c.startswith('h'):cmd=npc(c,f,x+1,y+1)
                elif c=='f5':cmd=[node('EnterTile',x,y)]+dialog(c,f,x+1,y+1)+[node('Remove')]
                else:raise ValueError(tag)
                bp(bpname,c,cmd)
            m['actors']['default'].append(dict(bp='Data.Blueprints.XX2.'+bpname.replace('/','.'),tag=tag,position=[x,y]))
        if key=='M1':entrance_layers(m,ground)
        write(f'Data/Maps/{key}.json',m)
    write('Data/Maps/_info.json',dict(order=list(maps)))
    P('Scripts/Source/Configs/RegionDict.lua').write_text('return { Mota = '+lua(list(maps))+' }\n')
    for k,i,v in re.findall(r'\b([gn]achievement(?:_desc)?)\[(\d+)\] = "([^"]*)";',source):loc('XX_'+k+'_'+i,v)
    P('Scripts/Source/XX2/Catalog.lua').write_text('-- Source tables from mting.swf. Rebuild via Tools/Import/tower.py.\nreturn '+lua(db).replace('},[','},\n[')+'\n')
def workbook():
    wb=load_workbook('Tools/Import/Base.xlsx')
    for sh in wb:
        for row in sh:
            if row[0].value=='QUICK_SAVE':row[2].value='数据 {slot} 保存成功！'
            row[1].value=row[2].value
        sh.cell(1,2).value='zh_CN';sh.cell(1,3).value='zh_ZHIE'
    words.update(zh_ZHIE='臸娥语')
    sh=wb.create_sheet('XX2');sh.append(['ID','zh_CN','zh_ZHIE'])
    for k,v in sorted(words.items()):
        alt=v
        if k.startswith(('XX_MON_','XX_SPEC_','XX_ITEM_','XX_STATUS_')) or re.fullmatch('XX_M[0-9_]+',k):
            alt=cc.convert(v).encode('cp950','replace').decode('gb18030','replace')
        sh.append((k,v or ' ',alt or ' '))
    wb.save('Data/Locale/Locale.xlsx')
if __name__=='__main__':
    generate()
    from opencc import OpenCC
    cc = OpenCC('s2t')
    if P('Tools/Import/words.json').exists():words.update(read('Tools/Import/words.json'))
    workbook()
