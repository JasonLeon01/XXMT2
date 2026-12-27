"""Import the supplied mting.swf export into Ludork authoring files. Run from project root."""
import csv, json, re, shutil, math, os, sys
from pathlib import Path as P
from PIL import Image
from openpyxl import load_workbook
from swf import sprites,frames,u
import sounds
import inventory
import specials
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
        t=f if isinstance(f,Image.Image) else Image.open(f).convert('RGBA')
        pic.paste(t,(32*(i%cols),32*(i//cols)))
    pic.save(dest)
def active_waypoint_tile():
    # f6 and f29 use the identical rock mask. Only the three warm tones
    # change for the active tile, preserving the original stone background.
    tile=Image.open(spr('f6')).convert('RGBA')
    palette={(118,68,33,255):(189,137,28,255),(152,102,67,255):(242,196,52,255),
             (186,136,101,255):(255,238,134,255)}
    for y in range(tile.height):
        for x in range(tile.width):
            pixel=tile.getpixel((x,y))
            if pixel in palette:tile.putpixel((x,y),palette[pixel])
    return tile
def meta(fn,params,ret='none'):
    p=[x.split(':') for x in params.split()]
    r='{}, ExecSplit={"default",default="nil"}'
    if ret=='fork':r='{"result",result="int"},ExecSplit={"Yes","No",Yes={0},No={1}}'
    elif ret=='guide':
        r='{"result",result={"Engine","AsyncOperation"}},Latent=true,LatentStates={"First","Second","Third","Fourth","Cancel",First={1},Second={2},Third={3},Fourth={4},Cancel={0}}'
    elif ret=='wait':r='{"result",result={"Engine","AsyncOperation"}},Latent=true,LatentStates={"Continue","Cancel",Continue={true},Cancel={false}}'
    elif ret!='none':r='{"result",result="'+ret+'"},Pure=true'
    return fn+'={type="function",parameters={'+''.join(luastr(k)+',' for k,v in p)+''.join(k+'='+luastr(v)+',' for k,v in p)+'},["return"]='+r+'},\n'
def node(fn,*args):return (fn,list(args))
def owned(key):
    return node('HasItem',inventory.BY_FLAG[key])
def grant(key,count=1):
    return node('GlobalFunctions.Player.AddItem',inventory.BY_FLAG[key],count)
def consume(key):
    return node('GlobalFunctions.Player.RemoveItem',inventory.BY_FLAG[key],1)
def link(i,j,outp=0,inp=0,kind='Exec'):
    return dict(left=i,right=j,leftOutPin=outp,rightInPin=inp,linkType=kind)
class Graph:
    def __init__(self):self.nodes=[];self.links=[]
    def add(self,cmd,x,y):
        f,args=cmd
        if f=='HasItem':
            # Keep IF as the execution entry, with the native pure query on its input.
            branch=self.add(node('GlobalFunctions.Utils.IF',False),x,y)
            check=self.add(node('GlobalFunctions.Player.HasItem',*args),x,y+.5)
            self.links.append(link(check,branch,kind='Params'))
            return branch
        if '.' not in f:f='GlobalFunctions.Tower.'+f
        self.nodes.append(dict(nodeFunction=f,params=args,pos=[int(x*480),int(y*320)]))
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
        start=0 if self.nodes else None
        if event=='onOverlap':
            # MOTA arrival guard. Keep a separate execution chain so condition
            # branches and data links stay intact, including the spring query.
            meet=self.add(node('GlobalFunctions.Player.MeetPlayer',[]),-3,1)
            valid=self.add(node('GlobalFunctions.Utils.IsValidValue',None),-2,1)
            start=self.add(node('GlobalFunctions.Utils.IF',False),-1,0)
            self.links.extend([link('default_0',meet,kind='Params'),link(meet,valid,kind='Params'),
                               link(valid,start,kind='Params'),link(start,0)])
        return dict(nodeGraph={event:dict(nodes=self.nodes,links=self.links)},startNodes={event:start})
def bp(name,c,cmds,parent='Source.MapActors.ConditionalActor.ConditionalActor',event='onCollision',**extras):
    if isinstance(cmds,Graph):
        g=cmds
    else:
        g=Graph();g.chain(cmds)
    if c in ('f4','f5','f8','i14'):event='onOverlap'
    tex=f'/Game/Assets/Characters/XX2/{c}.png'
    attrs=dict(texturePath=tex,defaultRect=[[0,0,32,32]],collisionEnabled=event!='onOverlap',animatable=False,**extras)
    if c.startswith(('m','h')) or c in ('f4','f7','i47','i48'):
        attrs.update(animatable=True)
    data=dict(type='blueprint',parent=parent,attrs=attrs,graph=g.graph(event))
    if c in LARGE_ENEMIES:
        attrs['tickable']=True
        data['components']=[body_component(c)]
        sync=Graph()
        sync.chain([node('SyncBody')])
        for key,value in sync.graph('onLateTick').items():
            data['graph'][key].update(value)
    write('Data/Blueprints/XX2/'+name+'.json',data)
words={}
gift_notices=set()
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
BODY_PARTS={f'w{i}' for i in range(6,30)} | GOLD_PARTS
LARGE_ENEMIES={'m2':'M17','m3':'X5','m4':'R11','m71':None}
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
# The second tower is entered at the top. Retain the source floor numbers.
magic={l.split()[0].upper():l.split('"')[1].strip('$').split('$')
       for l in (root/'scripts/frame_90/DoAction.as').read_text().splitlines()
       if re.match(r'^r[0-9]+ = ',l)}
assert list(magic)==[f'R{i}' for i in range(25,0,-1)]
maps.update(magic)
import rooms
side={f'S{n}' for n in range(1,11)}
hidden={f'X{n}' for n in range(1,21)}
challenge={f'X{n}' for n in range(21,25)}
outside={f'O{n}' for n in range(1,4)}
palace={f'P{n}' for n in range(1,16)}
late=outside|palace
passages={'f7','f10','f11','f12','f13','f18','f19','f20','f21','f30'}
late_tiles=[f'w{i}' for i in range(47,53)]+[f'f{i}' for i in range(15,37)]
for line in (root/'scripts/frame_90/DoAction.as').read_text().splitlines():
    key=line.split(' ')[0].upper()
    if key in side|hidden|late|challenge:maps[key]=line.split('"')[1].strip('$').split('$')
assert side|hidden|late|challenge<=maps.keys()
extra={'i15','m86','m87','m88','m89','i13','i40','i45','i46','m21','m22','m67','i23','i43','i44','s4','h14'}
# The princess and the demon replace the first and top floors in the same save.
returns={key:re.search(r'_root\.'+key.lower()+r' = "([^"]+)"',script(c))[1].strip('$').split('$')
         for key,c in [('M1','h9'),('M25','m42')]}
codes=sorted(set().union(*maps.values(),*returns.values(),extra,GOLD_PARTS,{'i14','i16','m71'}))
syms={v:int(i) for i,v in csv.reader((root/'symbolClass/symbols.csv').open(),delimiter=';')}
source=(root/'scripts/frame_131/DoAction.as').read_text()
exits={a:b for a,b in rooms.links(source).items() if a[0] in maps and b[0] in maps}
worlds,owner=rooms.layout(exits)
waypoints=rooms.seam_points(exits,owner)
borders=rooms.boundaries(worlds,maps)
# Do not connect across an unpaired entrance or pad the palace's existing walls.
assert owner.keys() & palace == palace-{'P15'}
assert all(borders[w][0]==0 for w in worlds if w.startswith('Palace'))
def destination(key,x,y):
    if key not in owner:return key,x,y
    world=owner[key]
    col,row=worlds[world][key]
    pad=borders[world][0]
    return world+'/_world',col*(11+pad)+pad+x,row*(11+pad)+pad+y
def lines(s,k,face,name=None):
    out=[]
    match=re.search(r'msg.name\[2\] = "([^"]+)"',s)
    name=name or (match[1] if match else '')
    speakers={'0':('勇者','hero'),'1':('公主','h9'),'2':(name,face)}
    if (third:=re.search(r'msg.name\[3\] = "([^"]+)"',s)):
        speakers['3']=(third[1],re.search(r'msg.id\[3\] = "(\w+)"',s)[1])
    for raw in re.findall(r'msg.msg(?:.push\(|\[0\] = )(.*?)(?:\))?;\s*$',s,re.M):
        if raw.startswith('"8getAchievement-nachieve-'):
            out.append(node('Prize','n'+re.search(r'nachieve-(\d+)',raw)[1]))
            continue
        if raw.startswith('"8'):continue
        raw=re.sub(r'" \+ _root\.(?:machar\.)?(maxcharge|maxtired|criatk|cridef)(?: \+ "|$)',lambda m:'@'+m[1]+('"' if not m[0].endswith('"') else ''),raw)
        text=json.loads(raw)
        who=text[0];v=text[1:].replace('@maxcharge','@charge')
        if k.startswith('m_11_10_11'):
            v=v.replace('按了 D 后再按一次 D','按 D 打开心镜，选中怪物再确认').replace('再确认 。','再确认。')
        key='XX_'+k+'_'+str(sum(cmd[0] in ('Say','MessageBox') for cmd in out))
        if who=='9':
            # These are inventory notices. The adjacent Say lines are dialogue.
            if v.startswith(('取得','获得','修理好','识别了','按 b 能查看冒险袋')):
                gift_notices.add(key)
            out.append(node('MessageBox',loc(key,v)))
            continue
        speaker,portrait=speakers.get(who,(name,face))
        out.append(node('Say',loc(key+'_Name',speaker),loc(key,v),portrait))
    assert out,(k,s)
    return out
def dialog(c,f,x,y,repeat=False):
    k=f'm_{f}_{x}_{y}'
    s=script(c)
    if c!='h9':s=s.split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0]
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
def portal_graph(params):
    # Keep the standard MOTA teleporter graph and its player guard.
    graph=read('Data/Blueprints/Teleportations/BP_Upstair.json')['graph']
    step=next(n for n in graph['nodeGraph']['onOverlap']['nodes'] if n['nodeFunction']=='goUpstairs')
    step.update(nodeFunction='goToMap',params=params)
    return graph

def portal(name,target,x,y,code="f7",record=True,source=None):
    # Only white markers record destinations in a vault. At an external
    # entrance keep the ordinary floor's endpoint with the MOTA node.
    record = record and code!='f14'
    from_vault = source is not None and owner.get(source[0],'').startswith('Vault')
    to_vault = owner.get(target,'').startswith('Vault')
    target,x,y=destination(target,x,y)
    graph=portal_graph(['self',target+'.json',[x,y],record and not (from_vault or to_vault)])
    if record and from_vault != to_vault:
        key,u,v,tag = (target,x,y,'') if from_vault else source
        overlap=graph['nodeGraph']['onOverlap']
        step=next(i for i,n in enumerate(overlap['nodes']) if n['nodeFunction']=='goToMap')
        overlap['links'].append(link(step,len(overlap['nodes'])))
        overlap['nodes'].append(dict(nodeFunction='GlobalFunctions.Mota.RecordTelepoint',
                                     params=[key+'.json',u,v,tag],pos=[1440,0]))
    write('Data/Blueprints/XX2/Events/BP_'+name+'.json',dict(type='blueprint',
        parent='Source.MapActors.Teleporter.Teleporter',graph=graph,attrs=dict(
        texturePath=f'/Game/Assets/Characters/XX2/{code}.png',defaultRect=[[0,0,32,32]],
        stairSE=sounds.transfer_sound(script(code)),collisionEnabled=False,animatable=code=='f7')))

def vault_marker():
    # Each region containing markers is named after its world directory.
    # All markers read their own world cell and localisable map tag.
    shutil.copyfile(spr('f29'),'Assets/Characters/XX2/f29.png')
    graph=Graph()
    graph.chain([node('GlobalFunctions.Mota.RecordTelepoint','',0,0,''),
                 node('GlobalFunctions.Utils.AddAnimOn','VaultUnlock','',0.0,[1,1]),
                 node('ShowVaultHint'),node('GlobalFunctions.Scene.SelfRecordAndDestroy')])
    region=graph.add(node('GlobalFunctions.Mota.GetCurrentRegion'),-2,-2)
    path=graph.add(node('GlobalFunctions.String.StringConcat','','/_world.json'),-1,-2)
    cell=len(graph.nodes)
    graph.nodes.append(dict(nodeFunction='getMapCell',params=['self'],pos=[-960,-320]))
    x=graph.add(node('GlobalFunctions.Utils.GetAttr',None,'x'),-1,-1.25)
    y=graph.add(node('GlobalFunctions.Utils.GetAttr',None,'y'),-1,-.65)
    tag=len(graph.nodes)
    graph.nodes.append(dict(nodeFunction='getMapTag',params=['self'],pos=[-480,320]))
    for src,dst,pin in [(region,path,0),(cell,x,0),(cell,y,0),(path,0,0),
                        (x,0,1),(y,0,2),(tag,0,3),(tag,1,1)]:
        graph.links.append(link(src,dst,0,pin,'Params'))
    bp('Events/BP_VaultPoint','f29',graph,event='onOverlap')
    loc('XX_VAULT_HINT','已激活%s内传送点。\n可以使用黄金色羽根传送到去过的传送点。')

def face_book(key,rescue=None):
    # h11 keys refer to the source floor even when a room is part of a world.
    floor=key[0].lower()+'_'+key[1:]
    source=script('h11').split('mapkey == "'+floor+'"')[1].split('else if(mapkey')[0]
    if rescue is None:rescue=key in ('R25','O3')
    window=script('wfbsaveme' if rescue else 'wfbshare')
    for i in range(1,5 if rescue else 3):
        label=re.search(r'^option'+str(i)+r' = "([^"]+)"',window,re.M)[1]
        if not rescue and i==1:label='前往盐铁桶子的空间'
        loc('XX_'+('HELP_BOOK_' if rescue else 'SHARE_BOOK_')+str(i),label)
    if rescue:
        welcome=loc('XX_BOOK_HELP','你好，这里是救助中心！\n前往盐铁桶子的空间，\n就能请求救助。\n成功后能回复1000体力！\n你现在需要帮助吗？')
        loc('XX_BOOK_LEFT','你还有 %d 次救助机会')
        loc('XX_BOOK_NO_REQUEST','你现在没有还未完成的救助！')
        loc('XX_BOOK_EXHAUSTED','你已经使用了所有救助机会！')
        source=source.replace('回复2000体力','回复1000体力').replace('在这里你可以向你的朋友们发送救助邀请。',r'\n你可以前往盐铁桶子的空间请求救助。\n')
    else:
        greeting=re.search(r'selectw.welcome = "([^"]+)"',source)[1]
        greeting=re.sub(r'想[^？]*分享[^？]*吗？$', '\n想前往盐铁桶子的空间吗？',greeting).lstrip()
        welcome=loc('XX_BOOK_'+key,greeting)
        source=source.replace('将你目前游戏状况分享至Facebook','带你前往盐铁桶子的空间').replace('每一个分享的讯息','每一个要说的话')
    award=[] if key=='X22' else [node('Prize','n24')]
    if rescue:award += [node('Rescue'),node('GlobalFunctions.Audio.PlaySound',sounds.paths['regen'],False)]
    confirm=[node('FaceBook',welcome,rescue),
             node('Engine.OpenWebView','https://space.bilibili.com/8183775'),
             node('GlobalFunctions.Utils.IF',False),dict(yes=award,no=[
                 node('MessageBox',loc('XX_BOOK_FAILURE','发生了一点问题！！稍后再试试！'))])]
    if key not in ('M3','R25','O3'):return confirm
    flag='rescueMet' if rescue else 'facebook'
    intro=lines(source,'r_25_8_10' if rescue else 'm_3_11_11','h11')
    return [node('Flag',flag),dict(yes=confirm,no=[node('SetFlag',flag)]+intro)]

def magic_npc(c,f,x,y):
    k=f'r_{f}_{x}_{y}'
    shops={'h5':'mxp','h6':'mgold'}
    if c in shops:return [node('Shop',shops[c])]
    if c=='h7' and f in [5,22]:return [node('Shop','doctor' if f==22 else 'coins')]
    section=script(c).split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0].split('if(showdialog)')[0]
    pieces=section.split('\n      else\n')
    name=re.search(r'msg.name\[2\] = "([^"]+)"',section)[1]
    def say(i):return lines(pieces[i],k+('_Again' if i else ''),c,name)
    if c=='h1' and f in [13,17]:
        kind='trade' if f==17 else 'herbs'
        return [node('Flag',kind+'Sold'),dict(yes=say(1),no=[node('Shop',kind)])]
    if c=='h4' and f in [23,3]:
        if f==23:return [owned('bag'),dict(no=[grant('bag')]+say(0),yes=say(1))]
        return [node('Flag','fairy3'),dict(no=[node('SetFlag','fairy3')]+say(0),yes=say(1))]
    if len(pieces)>1:
        test=owned('iceBlock') if c=='h3' else node('CheckRelics',True)
        return [test,dict(yes=say(0),no=say(1))]
    return say(0)

def extra_npc(c,key,x,y):
    k=key[0].lower()+'_'+key[1:]+f'_{x}_{y}'
    part=script(c).split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0]
    if key=='S10':
        yes,no=part.split('\n      else\n')
        return [node('CheckRelics',True),dict(yes=lines(yes,k,c),no=lines(no,k+'_First',c,'妖精'))]
    return lines(part,k,c)
def button_enter(symbol):
    return (root/f'scripts/DefineButton2_{symbol}/BUTTONCONDACTION on(keyPress Enter).as').read_text()

def silver_guide(key):
    # Each option is a separate Blueprint continuation. Preserve the original
    # message order, including the final line before the drop into the cave.
    rest=key=='X22'
    symbol='wsilvertalk2' if rest else 'wsilvertalk'
    greeting=re.search(r'welcome = "([^"]+)"',script(symbol))[1]
    loc('XX_'+symbol,greeting)
    graph=Graph()
    if not rest:
        part=script('h12').split('mapkey == "p_8_11_2"')[1].split('else if(mapkey')[0]
        done,first=part.split('triggerEvent("manevent",16)')
        finished=graph.add(owned('rainbowCoin'),0,0)
        graph.chain(lines(done,'caveWon','h12'),finished,1,0)
        met=graph.add(node('Flag','caveMet'),1,1)
        graph.links.append(link(finished,met,1))
        graph.chain([node('SetFlag','caveMet')]+lines(first,'p_8_11_2','h12','白银史莱姆'),met,2,6,1)
    x,y=(0,0) if rest else (2,1)
    select=graph.add(node('SilverGuide',rest),x,y)
    if not rest:graph.links.append(link(met,select))
    for index in range(4):
        button=(3979 if rest else 3968)+index
        speech=lines(button_enter(button),f'cave{button}','h12')
        if not rest and index==3:
            speech=[node('CheckRelics',True),dict(yes=speech+[node('EnterCave')],
                no=[node('MessageBox','{XX_TRINITY}')])]
        graph.chain(speech,select,x+1,y+index,index)
    return graph

def late_event(code,key,x,y):
    k=f'{key[0].lower()}_{key[1:]}_{x}_{y}'
    if code=='f5':
        part=script('f5').split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0]
        portrait={'p_1_10_3':'i47','p_15_6_5':'m85'}.get(k,'hero')
        return lines(part,k,portrait)+[node('Remove')]
    if code=='h13':return lines(script(code),k,code)
    kind={'o_3_3_2':'lastgold','o_3_4_2':'lastkeys','o_3_5_2':'lastxp','p_5_9_8':'sellkeys'}[k]
    return [node('Shop',kind)]

def wing_elder():
    part=script('h2').split('mapkey == "m_1_6_11"')[1].split('else if(mapkey')[0]
    first=lines(part.split('else if(_root.balleffect')[0],'wingsIntro','h2')
    # The choice uses the regular, cancellable story panel. Only its Continue
    # pin enters the one-way flight. The elder stays available on cancellation.
    prompt=loc('XX_LEAVE_TOWER','飞离魔塔后将无法返回。\n确定现在使用风之翼？')
    warning=loc('XX_LEAVE_SUPPLIES','蓝钥匙或随意门数量不足。\n仍要飞离魔塔？')
    fly=lines(button_enter(3777),'wingsFlight','h2')+[
        node('GlobalFunctions.Audio.PlaySound',sounds.paths['fall'],False),
        node('GlobalFunctions.Scene.GotoMap','O1.json',False,[5,2])]
    choice=Graph()
    check=choice.add(node('Flag','flightBriefed'),0,0)
    choice.chain([node('SetFlag','flightBriefed')]+first,check,1,2,1)
    # Crystals picked up after the elder moved can still be identified.
    previous=check
    for i in range(1,4):
        speech=part.split(f'else if(_root.balleffect == {i})')[1].split('_root.balleffect = 4;')[0]
        orb=choice.add(owned('orb'+str(i)),i,0)
        choice.links.append(link(previous,orb,0 if previous==check else 1))
        choice.chain(lines(speech,'departureOrb'+str(i),'h2','识别老人')+[consume('orb'+str(i)),node('Attune',i)],orb,i+1,-i)
        previous=orb
    supplies=choice.add(node('FlightSupplies'),4,0)
    choice.links.append(link(previous,supplies,1))
    go=choice.add(node('Ask',prompt),5,0)
    short=choice.add(node('Ask',warning),5,1)
    choice.links.extend([link(supplies,go),link(supplies,short,1)])
    entry=len(choice.nodes)
    choice.chain(fly,go,6,0)
    choice.links.append(link(short,entry))
    bp('Events/BP_WingElder','h2',choice)

def defeat(c):
    if c in ('m83','m84'):
        x,flag=(9,'eastGuard') if c=='m83' else (1,'westGuard')
        return [node('SetFlag',flag),node('GlobalFunctions.Scene.DestroyTerrain','floor',[x,5],0)]
    if c=='m85':
        return [node('SetFlag','palaceCleared')]+lines(script(c),'palaceFinal','m85')+[node('Ending')]
    if c=='m1':return [node('IceReward')]
    if c=='m3':return [node('Prize','n31')]
    if c in ('m47','m69'):return [node('Spread','s4' if c=='m47' else 'f4')]
    if c in ('m86','m87','m88','m89'):return [node('Drop','i'+str(int(c[1:])-43))]
    if c in ('m60','m61'):return [node('Drop','i45' if c=='m60' else 'i46')]
    if c=='m62':
        return lines(script(c),'magicBoss','m62')+[node('SetFlag','demonDead'),node('Place','Up',5,8),node('Drop','i23')]
    if (change:=re.search(r'^changeme = "(\w+)"',script(c),re.M)):
        if c in ('m8','m23','m22','m36','m37','m68','m70'):return [node('Drop',change[1])]
    if c in ('m2','m71'):
        death=[node('SetFlag','dragonDead'),node('RemoveDragonPath')]
        if c=='m71':death.extend([node('DragonTiles','loot'),node('Prize','n31')])
        return death
    if c=='m24':return [node('SetFlag','mageDead'),node('Place','Down',5,3)]
    if c=='m42':return lines(script(c),'returnKing','m42')+[node('SetFlag','kingDead'),node('Place','Up',5,0),node('Rebuild','M25')]
    return []
def npc(c,f,x,y):
    if c=='h9':return [node('JoinPrincess')]+dialog(c,f,x,y)+[node('Remove')]
    if c=='h2' and f==25:
        once=[grant('converter')]+dialog(c,f,x,y)+[node('Place','Elder25',4,1),node('Remove')]
        repeat=dialog(c,f,x,y,True)
        if x==5:
            talk=script('h2').split('mapkey == "m_25_5_2"')[1].split('else if(mapkey')[0]
            def branch(start,end,key):return lines(talk.split(start)[1].split(end)[0],key,'h2','识别老人')
            complete=branch('else if(_root.checkEvent("itemlist",6) &&','else if(_root.checkEvent("itemlist",6) ||','relicAll')
            incomplete=branch('else if(_root.checkEvent("itemlist",6) ||','\n      else\n','relicSome')
            repeat=[node('CheckRelics',True),dict(yes=complete,no=[node('CheckRelics',False),dict(yes=incomplete,no=repeat)])]
            for i in (3,2,1):
                unlock=branch(f'if(_root.balleffect == {i})','_root.balleffect = 4;',f'crystal{i}')
                repeat=[owned('orb'+str(i)),dict(no=repeat,yes=unlock+[consume('orb'+str(i)),node('Attune',i)])]
        # Both positions use BP_Elder25. The elder moves once the wings are found.
        wings=script('h2').split('if(_root.checkEvent("itemlist",13))')[1].split('else if(mapkey')[0]
        escort=lines(wings,'wingsElder','h2','识别老人')+[node('SetFlag','flightReady'),node('Remove')]
        g=Graph()
        princess=g.add(node('Flag','princess'),0,0)
        converter=g.add(owned('converter'),1,0)
        wings=g.add(owned('wings'),2,0)
        g.links.extend([link(princess,converter),link(converter,wings)])
        g.chain(once,converter,2,1,1)
        g.chain(escort,wings,3,0)
        # Both paths visit the very same appraisal nodes.
        appraisal=len(g.nodes)
        g.chain(repeat,wings,3,2,1)
        g.links.append(link(princess,appraisal,1))
        return g
    if c=='h3' and f==13:
        return [node('Flag','keySeller'),dict(yes=[node('Shop','keys')],no=[node('SetFlag','keySeller')]+dialog(c,f,x,y))]
    if c=='h8' and f==16:return [node('Flag','hpSold'),dict(yes=dialog(c,f,x,y,True),no=[node('Shop','heal')])]
    if c=='h7' and f==17:return dragon_elder()
    if c=='h5':return [node('Shop','xp')]
    if c=='h6':return [node('Shop','gold')]
    if c=='h8' and f==6:return [node('Flag','blueSold'),dict(yes=dialog(c,f,x,y,True),no=[node('Shop','blue')])]
    if c=='h2' and f in [1,2,5,11]:
        flag='elder'+str(f)
        once=[node('SetFlag',flag)]
        if f==2:once.append(grant('door',3))
        if f==5:once.append(node('GlobalFunctions.Player.AddItem','Teleport',1))
        once.extend(dialog(c,f,x,y))
        return [node('Flag',flag),dict(no=once,yes=[node('Shop','door')] if f==2 else dialog(c,f,x,y,True))]
    return dialog(c,f,x,y)
def dragon_event():
    return script('f5').split('mapkey == "m_17_3_6"')[1].split('else if(mapkey')[0]

def gold_layout():
    return [(code,int(x)-1,int(y)-1) for code,x,y in re.findall(r'8chgrid-(\w+)-(\d+)-(\d+)',dragon_event())]

def body_component(enemy):
    # The lower centre is the Enemy's main sprite, including its battle and
    # damage readout. Each remaining cell has one row of four frames.
    key=LARGE_ENEMIES[enemy]
    cells=gold_layout() if key is None else [(c,i%11,i//11) for i,c in enumerate(maps[key])]
    (anchor,)=((x,y) for c,x,y in cells if c==enemy)
    parts=sorted(((y-anchor[1],x-anchor[0],c) for c,x,y in cells if c in BODY_PARTS))
    assert [(y,x) for y,x,c in parts]==[(y,x) for y in (-2,-1,0) for x in (-1,0,1) if x or y]
    frames=[]
    instances=[]
    for row,(dy,dx,code) in enumerate(parts):
        paths=sorted(spr(code).parent.glob('*.png'),key=lambda p:int(p.stem))
        frames.extend(paths[i*len(paths)//4] for i in range(4))
        instances.append(dict(position=[dx*32,dy*32],textureRect=[[0,row*32,32,32]]))
    path=f'Assets/Characters/XX2/{enemy}_body.png'
    atlas(frames,4,path)
    return dict(name='Body',type='Engine.InstancedSpriteComponent',
                attrs=dict(texture='/Game/'+path,instances=instances))

def dragon_tiles():
    # Only the new enemy is persistent. Its nine drops are separate pickups.
    gold=gold_layout()
    loot=[(re.search(r'changeme = "(\w+)"',script('m71'))[1],2,4)]
    for code,dx,dy in re.findall(r'chgrid\("(\w+)",idx([ +\-0-9]*),idy([ +\-0-9]*)\)',script('m71')):
        loot.append((code,2+int(dx.replace(' ','') or '0'),4+int(dy.replace(' ','') or '0')))
    result={}
    for phase,items in [('gold',gold),('loot',loot)]:
        assert len(items)==9 and {(x,y) for _,x,y in items}=={(x,y) for x in range(1,4) for y in range(2,5)}
        result[phase]=[]
        for code,x,y in items:
            if code in BODY_PARTS:continue
            folder={'i':'Items','m':'Enemies'}[code[0]]
            result[phase].append([x,y,f'{folder}/BP_{code}',f'M17_{x+1}_{y+1}_{code}'])
    return result

def entrance_layers(m,ground):
    # Keep the player and switch on permanent layers. The two layouts include
    # their own terrain and actors. Both remain visible in the editor by default.
    import copy
    normal,blank=m['layers']['floor'],m['layers']['default']
    normal['layerName']='normal'
    actors=m['actors']['default']
    m['layerOrder']=['floor','normal','gledi','departure','default']
    m['layers']={name:dict(copy.deepcopy(blank),layerName=name) for name in m['layerOrder']}
    m['layers']['normal']=normal
    m['actors']={'floor':[dict(bp='Data.Blueprints.XX2.Events.BP_Entrance',tag='M1_Switch',position=[0,0])],
                 'normal':actors,'gledi':[],'departure':[],'default':[]}
    # The staircase created when Gledi dies is on the permanent default layer.
    final=re.search(r'_root.m1 = "([^"]+)"',script('h2'))[1].strip('$').split('$')
    assert len(final)==121 and final[5]=='f2' and final[115]=='h2'
    for i,code in enumerate(final):
        x,y=i%11,i//11
        m['layers']['departure']['tiles'][y][x]=ground.index(code) if code in ground else 0
        if code=='h2':
            m['actors']['departure'].append(dict(bp='Data.Blueprints.XX2.Events.BP_WingElder',
                tag='M1_departure_6_11_h2',position=[x,y]))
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
        sound=sounds.export(sounds.timeline(syms[code])[2])
        attrs=dict(texturePath='/Game/'+path,defaultRect=[[0,0,32,32]],
                   openInterval=1/26,gateSE=sound)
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
    # A common class marks removable covers, independent of map tags or artwork.
    write('Data/Blueprints/XX2/Doors/BP_PortableWall.json',dict(type='blueprint',
        parent='Source.MapActors.ConditionalActor.ConditionalActor',
        attrs=dict(collisionEnabled=True,animatable=False),graph=Graph().graph()))
    for n in range(1,9):
        bp(f'Doors/BP_s{n}',f's{n}',[],parent='Data.Blueprints.XX2.Doors.BP_PortableWall')

def cover_contents(m,key,ground):
    """Store each outcome in the map. Opening a cover never spawns its contents."""
    floor=m['actors']['floor']
    walls=m['actors']['default']
    tiles=m['layers']['floor']['tiles']
    def place(layer,path,tag,x,y):
        layer.append(dict(bp='Data.Blueprints.XX2.'+path,tag=tag,position=[x,y]))
    for wall in walls:
        tag=wall['tag']
        if not re.search(r'_s[1-8]$',tag):continue
        x,y=wall['position']
        if (key,x,y) in exits:
            place(floor,'Events.BP_Secret_'+tag,tag+'_f7',x,y)
        elif key=='P14':
            # These four covers lead straight to the floor, without a key door.
            assert tag.endswith('_s4')
        elif key=='X15':
            if (x,y)==(10,2):
                place(floor,'Items.BP_i13',tag+'_i13',x,y)
            else:
                tiles[y][x]=ground.index('f6')
        else:
            place(floor,'Doors.BP_d1',tag+'_d1',x,y)
    if key=='X14':
        # The water is solid terrain until the fountain graph freezes it.
        frozen=dict(conditionVariable='springFrozen',conditionValue=True)
        for y,row in enumerate(tiles):
            for x,tile in enumerate(row):
                if tile!=ground.index('w36'):continue
                tag=f'Spring_{x}_{y+1}_s4'
                place(walls,'Doors.BP_s4',tag,x,y)
                m['BPClassVarChanged'][tag]=frozen
        place(floor,'Items.BP_i15','Spring_5_2_s4_i15',5,1)
        m['BPClassVarChanged']['Spring_5_2_s4_i15']=frozen

def animated_walls(m,ground):
    # Convert after composing rooms, so shared seams and perimeter use the same art.
    keys={ground.index('w3'):'XX2Stars',ground.index('w36'):'XX2Water',ground.index('w2'):'lava',
          ground.index('w45'):'XX2Silver',ground.index('w46'):'XX2Gold'}
    for layer in m['layers'].values():
        for row,auto in zip(layer['tiles'],layer['autoTiles']):
            for x,tile in enumerate(row):
                if tile in keys:
                    auto[x]=keys[tile]
                    row[x]=None

def hero_blueprint(player):
    # Only strip the stock light when importing into a fresh MOTA project.
    if player['attrs'].get('texturePath') == '/Game/Assets/Characters/actors/classic-cha-braver01.png':
        components = [
            c for c in player.pop('components', [])
            if (c['name'], c['type']) != ('Light', 'Engine.LightComponent')
        ]
        if components:
            player['components'] = components
    player['attrs'] = dict(ID='Bravor', texturePath='/Game/Assets/Characters/XX2/hero.png', speed=160, direction=3)
    player.pop('compiledContent', None)
    return player

def generate():
    # Package metadata reads the title before the locale engine starts.
    words['XX_TITLE']='新新魔塔2'
    patch('Data/Configs/System.json',gameSize=[570,460],titleBackgroundFile='/Game/Assets/System/XX2/Initial.png',startMap='M1.json',startPos=[5,10],title=words['XX_TITLE'])
    patch('Data/Configs/Gameplay.json',enemyDamageHintLevel=2,enemyDefeatShatterEffectEnabled=False,maxSaveSlots=500,enableShopRecord=True,hideDisconnectedRegions=True)
    for i in [3680,3681,3682,3683,3684]:shutil.copyfile(root/f'sounds/{i}.mp3',f'Assets/Musics/{i}.mp3')
    sounds.generate(patch,sounds.timeline(syms['d1'])[2])
    p=read('Data/General/Player.json');p['members']['Bravor'].update(name=loc('XX_HERO','勇者'),MAXHP=99999999,HP=900,ATK=10,DEF=10,particleKey='')
    write('Data/General/Player.json',p)
    atlas([spr(4140,k+i) for k in [1,12,23,34] for i in [0,2,0,7]],4,'Assets/Characters/XX2/hero.png')
    hero_path = 'Data/Blueprints/Players/BP_Bravor.json'
    write(hero_path, hero_blueprint(read(hero_path)))
    # Sprite 4128 follows the hero, but never changes collision or save records.
    atlas([spr(4128,k+i) for k in [1,12,23,34] for i in [0,2,0,7]],4,'Assets/Characters/XX2/princess.png')
    write('Data/Blueprints/XX2/Events/BP_Princess.json',dict(type='blueprint',
        parent='Source.MapActors.ConditionalActor.ConditionalActor',attrs=dict(
            texturePath='/Game/Assets/Characters/XX2/princess.png',defaultRect=[[0,0,32,32]],
            collisionEnabled=False,animatable=False),graph=Graph().graph()))
    generate_doors()
    for c in codes:
        # Pure terrain is already in the tileset. Only passages need an actor.
        if c.startswith(('w','d')) or c in ('f3','f6','f9','f37') or c in late_tiles and c not in passages:continue
        dst='Assets/Characters/XX2/'+c+'.png'
        if c in ['f4','f7']:
            paths=sorted(spr(syms[c]-1).parent.glob('*.png'),key=lambda p:int(p.stem))
            atlas([paths[i*len(paths)//4] for i in range(4)],4,dst)
        elif c in ('i47','i48'):
            atlas([spr(syms[c]-1,i) for i in (1,3,5,7)],4,dst)
        elif c.startswith(('h','m')):
            nested=syms[c]-1
            # The h11 strip has ten frames. Sort numerically so each pose
            # occupies two of the four columns used by CharacterView.
            paths=sorted(spr(nested).parent.glob('*.png'),key=lambda p:int(p.stem)) if nested in sprites else []
            if not paths or Image.open(paths[0]).size!=(32,32):paths=[spr(c)]
            atlas([paths[i*len(paths)//4] for i in range(4)],4,dst)
        else:shutil.copyfile(spr(c),dst)
    ground=['f3','f6','w1','w2','w3','w30','w31','w32','w33','w34','w35']
    ground+=['w4','w5']
    # Keep the tile indices used by terrain destruction records stable.
    ground+=['s3','s5','s6','w36','f9','f10','f11','f12','f13','f8']
    ground+=late_tiles
    ground+=['w45','w46']
    assert {c for c in ground if c.startswith('w')} | BODY_PARTS == {c for c in codes if c.startswith('w')}
    # The MOTA template already owns lava. Each water/star frame uses a
    # 3x4 panel with one seamless pattern across all adjacency cases.
    for key,symbol in [('XX2Stars',syms['w3']-1),('XX2Water','w36'),('XX2Silver','w45'),('XX2Gold','w46')]:
        path='Assets/Autotiles/'+key+'.png'
        atlas([spr(symbol,f) for row in range(4) for f in (1,5) for col in range(3)],6,path)
        write('Data/AutoTiles/'+key+'.json',dict(type='autoTile',name=key,fileName='/Game/'+path,
            passable=False,material=''))
    ground.append('fVaultActive')
    atlas([spr(c) for c in ground[:-1]]+[active_waypoint_tile()],len(ground),'Assets/Tilesets/XX2.png')
    write('Data/Tilesets/XX2.json',dict(type='tileset',name='XX2',dir4=[[True]*4 for c in ground],passable=[c.startswith('f') for c in ground],fileName='/Game/Assets/Tilesets/XX2.png',materials={},surfaceProperties={},materialParameters={}))
    items=read('Data/General/Item.json')
    def item_graph(item,commands):
        use=Graph()
        use.chain(commands)
        graph=use.graph('onUse')
        previous=items['members'].get(item,{}).get('_graph',{})
        if {k:v for k,v in previous.items() if k!='compiledContent'}==graph:
            return previous
        return graph
    token_hp={inventory.BY_CODE['i'+str(43+i)]:int(re.search(r'myhp \+= (\d+)',button_enter(3956+i))[1])
              for i in range(4)}
    inventory.define(items,loc,spr,token_hp,lambda item,panel,slot:
        item_graph(item,[node('OpenTool',panel,slot)]))
    # The supplied Flash build sets all challenge HP to one. H5Mota has
    # special 80–83 only. The four exclusive enemies override HP alone.
    silver=read('Tools/Import/SilverStats.json')
    special_data=read('Data/General/Special.json')
    specials.define(special_data,loc,root)
    monsters=read('Data/General/Enemy.json')
    for field,default in [('chargeLimit',40),('strikeEffect','g2'),('stickyHit',False),('criticalPercent',200)]:
        monsters['params'][field]=dict(type={int:'int',str:'string',bool:'bool'}[type(default)],defaultValue=default,comment='XXMT2 '+field)
        for row in monsters['members'].values():row.setdefault(field,default)
    db={'units':{},'eyes':{},'shops':{},'sfx':sounds.paths}
    db['tokenHP']=token_hp
    db['noSave']={key+'.json':True for key,cells in maps.items() if 'f37' in cells}
    db['noSave']['Z.json']=True
    # Preserve the short source HUD names. The feather needs unique entries.
    db['travelNames']={k:loc('XX_FLY_'+k.split('/')[0],v) for k,v in {
        'O1':'城外出口','O2':'城外林道','O3':'城外商铺',
        'Palace1/_world':'皇宫主区','Palace5/_world':'皇宫地下','P15':'皇宫王座'}.items()}
    for c in codes:
        if c.startswith('m'):
            vals=dict(re.findall(r'^(\w+) = (.*?);',script(c),re.M))
            num=lambda k:int(vals[k])
            name=json.loads(vals['myname']);spec=json.loads(vals.get('special','""'))
            info=dict(hp=num('myhp'),atk=num('myatk'),defense=num('mydef'),gold=num('mygold'),xp=num('myexp'),hits=num('mytimes'),limit=num('maxcharge'),magic='monsterMagicHit' in script(c) or 'monsterSuperMagic' in script(c),fx=vals.get('myatktype','"g2"').strip('"'))
            if c in silver:
                stats=silver[c]
                assert stats['name']==name and spec=='特殊战斗'
                info['hp']=stats['hp']
                if 'special' in stats:
                    info.update(atk=stats['atk'],defense=stats['def'],
                                gold=stats['money'],xp=stats['experience'])
            combat=script(c)
            params=dict(re.findall(r'^(eff\w+) = (\d+);',combat,re.M))
            chance=re.search(r'srand\(100\) < (\d+)',combat)
            rules={}
            if 'monsterSuperMagic' in combat:rules['area']=True
            if 'monsterSpecialHit' in combat:rules['archer']=True
            if 'effpoison' in params:rules['poison']=int(chance[1])
            if 'effweak' in params:rules.update(weaken=int(chance[1]),amount=int(params['effweak']))
            if 'efftired' in params:rules['tire']=int(params['efftired'])
            if '暗魔法' in spec:rules['dark']=True
            if '吸血' in spec or '血魔法' in spec:rules['drain']=3 if c=='m21' else 2
            if '特殊战斗' in spec:rules['slime']=True
            if c in ('m78','m80'):rules['drain']=2
            if c=='m72':rules.update(suppress=int(params['effatk']),chance=int(chance[1]))
            if c=='m73':rules.update(armorBreak=int(params['effdef']),chance=int(chance[1]))
            if c=='m82':rules['frenzy']=60
            db['units'][c]=rules
            traits=specials.for_enemy(c,vals,info,rules)
            assert traits.keys() <= special_data['members'].keys(), (c,traits)
            d=dict(name=loc('XX_MON_'+c,name),desc='',MAXHP=info['hp'],ATK=info['atk'],DEF=info['defense'],
                   EXP=info['xp'],GOLD=info['gold'],drops={},special=traits,animationKey='',particleKey='')
            d.update(chargeLimit=info['limit'],strikeEffect=info['fx'],stickyHit=c in ('m14','m56'),criticalPercent=400 if c=='m63' else 250 if '必杀' in spec else 200)
            monsters['members'][c]=d
            after=defeat(c)
            bp('Enemies/BP_'+c,c,after,'Source.MapActors.Enemy',event='onDefeat' if after else 'onCollision',ID=c)
        elif c.startswith('i'):
            effects={'i1':[('GlobalFunctions.Player.AddItem','KEY_Y',1)],'i2':[('GlobalFunctions.Player.AddItem','KEY_B',1)],'i3':[('GlobalFunctions.Player.AddItem','KEY_R',1)],'i4':[('Add','ATK',2)],'i5':[('Add','DEF',2)],'i6':[('Add','maxcharge',-1)],'i7':[('Add','HP',150)],'i8':[('Add','HP',400)],'i9':[('Clear','weak')],'i10':[('Clear','poison')],'i11':[('Add','GOLD',200)],'i18':[('Add','LEVEL',1),('Add','HP',400),('Add','ATK',5),('Add','DEF',5)],'i24':[('Add','EXP',5)],'i35':[('Add','ATK',5),('Add','criatk',6),('SetFlag','book'),('Prize','n26')],'i41':[('Add','regen',2)]}
            effects.update(i17=[('Add','princessDef',5)],i19=[('HolyWater',)],i47=[('SpiritFlame',)])
            # Grant the inventory item before running its acquisition effects.
            for code,item_id in inventory.BY_CODE.items():
                effects[code]=[('GlobalFunctions.Player.AddItem',item_id,1)]
            for code,award in [('i13','n16'),('i14','n13'),('i15','n0'),('i16','n4'),('i40','n5'),('i48','g0')]:
                effects[code].append(('Prize',award))
            for part in (20,21,22):effects['i'+str(part)].append(('Relic',))
            for ball in (25,26,27):effects['i'+str(ball)]+=[('Orb',ball-24),('Prize','n1')]
            if c in ('i28','i29'):
                bag,direct=re.findall(r'showMsgBox\("([^"]+)"',script(c))
                item,heal,status,name=(('Herb',80,'poison','草药精华') if c=='i28' else
                                       ('StrongHerb',180,'weak','高级草药精华'))
                effect=[node('Add','HP',heal),node('Clear',status)]
                # Both inventory and the adventure bag activate the same player ability.
                graph=item_graph(item,[node('GlobalFunctions.Player.RemoveItem',item,1)]+effect+
                                 [node('GlobalFunctions.Audio.PlaySound',sounds.paths['regen'],False)])
                items['members'][item]=dict(name=loc('XX_ITEM_'+c+'_Name',name),
                    desc='{XX_BAG_HERB}' if c=='i28' else '{XX_BAG_TONIC}',usable=True,price=0,
                    icon='/Game/Assets/Characters/XX2/'+c+'.png',cost=True,_graph=graph)
                def notify(suffix,label):return [node('NotifyPickup',c+suffix,loc('XX_ITEM_'+c+suffix,label)),node('Remove')]
                bp('Items/BP_'+c,c,[owned('bag'),dict(
                    yes=[node('GlobalFunctions.Player.AddItem',item,1)]+notify('_Bag',bag),
                    no=effect+notify('',direct))])
                continue
            effects.update(i12=[('GlobalFunctions.Player.AddItem','KEY_Y',1),('GlobalFunctions.Player.AddItem','KEY_B',1),('GlobalFunctions.Player.AddItem','KEY_R',1)],i42=[('Add','maxtired',2)])
            for book in range(30,40):
                guard=book<35
                effects['i'+str(book)]+=[('Add','DEF' if guard else 'ATK',5),
                    ('Add','cridef' if guard else 'criatk',-6 if guard else 6),
                    ('CheckBooks','Guard' if guard else 'Blade'),('Prize','n27' if guard else 'n26')]
            label=re.search(r'showMsgBox\("([^"]+)"',script(c))[1]
            bp('Items/BP_'+c,c,[node(*a) for a in effects[c]]+[node('NotifyPickup',c,loc('XX_ITEM_'+c,label)),node('Remove')])
    write('Data/General/Enemy.json',monsters)
    write('Data/General/Special.json',special_data)
    write('Data/General/Item.json',items)
    # Only this instance of m32 affects the reunion in the other tower.
    bp('Enemies/BP_EntranceSlime','m32',[node('RemoveOnMap','R25.json','R25_1_3_m33')],
       'Source.MapActors.Enemy',event='onDefeat',ID='m32')
    reunion=script('f5').split('mapkey == "r_25_1_4"')[1].split('else if(mapkey')[0]
    talk=lines(reunion,'redSlime','m33')+[node('RevealSlimeExit')]
    bp('Events/BP_RedSlime','m33',talk)
    bp('Events/BP_SecretPath','f5',[node('SlimePresent'),dict(yes=talk,no=[node('Remove')])])
    # Keep the template's onOverlap graph and player check on the parent.
    # All four Flash stair symbols use the native MOTA transfer and recording path.
    for code,direction in [('f1','Down'),('f2','Up'),('f38','Down'),('f39','Up')]:
        write(f'Data/Blueprints/XX2/Events/BP_Stair_{code}.json',dict(type='blueprint',
            parent='Data.Blueprints.Teleportations.BP_'+direction+'stair',graph=Graph().graph(),
            attrs=dict(texturePath=f'/Game/Assets/Characters/XX2/{code}.png',
                       defaultRect=[[0,0,32,32]],collisionEnabled=False,animatable=False,
                       stairSE=sounds.transfer_sound(script(code)))))
    db['rebuild']={}
    db['dragon']=dragon_tiles()
    switch=Graph()
    toggle='GlobalFunctions.GameMap.SetLayerVisible'
    def entrance_phase(active):
        return [node(toggle,layer,layer==active) for layer in ('normal','gledi','departure')]
    switch.chain([node('Flag','flightReady'),dict(yes=entrance_phase('departure'),no=[
        node('Flag','mageDead'),dict(yes=entrance_phase('gledi'),no=entrance_phase('normal'))])])
    wing_elder()
    write('Data/Blueprints/XX2/Events/BP_Entrance.json',dict(type='blueprint',parent='Engine.Actor',
        attrs=dict(collisionEnabled=False,animatable=False),graph=switch.graph('onCreate')))
    db['spawn']={'Down':'Events/BP_Stair_f1','Up':'Events/BP_Stair_f2','Elder17':'Events/BP_M17_6_1_h7','Elder25':'Events/BP_Elder25'}
    bp('Events/BP_Elder25','h2',npc('h2',25,5,3))
    bp('Events/BP_Lava','f4',[node('Lava')])
    portal('Exit','R25',5,10)
    portal('ReturnPortal','M25',5,0)
    portal('SlimeExit','X15',0,10,'f10')
    for (key,x,y),dest in exits.items():
        if maps[key][x+y*11].startswith('s'):
            tag=f'{key}_{x+1}_{y+1}_'+maps[key][x+y*11]
            portal('Secret_'+tag,*dest,source=(key,x,y,tag+'_f7'))
    frost=script('f5').split('mapkey == "x_14_6_5"')[1].split('else if(mapkey')[0]
    spring=Graph()
    spring.chain([owned('iceBlock'),dict(
        yes=lines(frost,'fountain','h10')+[consume('iceBlock'),
            node('GlobalFunctions.Scene.DestroyTerrainList','floor',[],0),
            node('SetFlag','springFrozen'),node('Remove')],no=[])])
    freeze=next(i for i,n in enumerate(spring.nodes) if n['nodeFunction'].endswith('.DestroyTerrainList'))
    water=spring.add(node('GlobalFunctions.Scene.GetTerrainTilePositions','floor','XX2Water'),freeze-1,1)
    spring.links.append(link(water,freeze,0,1,'Params'))
    bp('Events/BP_Fountain','f5',spring)
    bp('Events/BP_Forge','f8',[owned('pickaxe'),dict(
        yes=lines(script('f8'),'forge','h10')+[consume('pickaxe'),node('Forge')],no=[])])
    loc('XX_END','取得风之翼。')
    boss=script('f5').split('mapkey == "r_1_6_2"')[1].split('else if(mapkey')[0]
    bp('Events/BP_DemonIntro','f5',lines(boss,'demonIntro','m62')+[node('Remove')])
    s=script('f5').split('else if(_root.triggerEvent("mapevent",1))')[1].split('else if(mapkey')[0]
    bp('Events/BP_Return','f5',lines(s,'returnStart','m42')+[node('Remove')])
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
    def shops(commands):
        for cmd in commands:
            if isinstance(cmd,dict):
                yield from shops(cmd['yes'])
                yield from shops(cmd['no'])
            elif cmd[0]=='Shop':yield cmd[1][0]
    children={}
    vault_marker()
    # The rubble marker shares f6's art. Its travel restrictions follow the
    # destination map, including X22's deliberate use of the regular f6.
    assert spr('f37').read_bytes()==spr('f6').read_bytes()
    bp('Events/BP_SilverFall','f14',[node('DescendSilver')],event='onOverlap')
    bp('Events/BP_SilverStep','f10',[node('EnterSilverFloor')],event='onOverlap')
    bp('Events/BP_SilverClear','f7',[node('GlobalFunctions.Audio.PlaySound',sounds.paths['tele'],False),
       node('SilverResult'),node('GlobalFunctions.Utils.BackToTitle')],event='onOverlap')
    bp('Events/BP_CaveRestore','f5',[node('RestoreCaveHP'),node('Remove')])
    for key,cells in maps.items():
        f=int(key[1:])
        assert len(cells)==121
        is_magic=key.startswith('R')
        name='密室' if key in challenge else '城外' if key in outside else '皇宫' if key in palace else '密室 '+str(f) if key in hidden else ('侧塔 ' if key in side else '魔塔 ' if is_magic else '主塔 ')+str(f)+' 层'
        m=read('Tools/Import/MapBase.json');m.update(width=11,height=11,actors={'floor':[],'default':[]},layers={},mapName=loc('XX_'+key,name),layerOrder=['floor','default'],ambientLight=[255]*4,BPClassVarChanged={},bgm='/Game/Assets/Musics/'+('3683' if key in hidden else '3682' if key in side or is_magic and f<=23 else '3680' if key=='M1' else '3681')+'.mp3')
        if key in challenge:
            m['bgm']='/Game/Assets/Musics/3683.mp3'
        if key in late:
            m['bgm']='/Game/Assets/Musics/3684.mp3' if key in palace else ''
        def empty():return [[None]*11 for _ in range(11)]
        for layer in m['layerOrder']:m['layers'][layer]=dict(layerName=layer,layerTileset='XX2',tiles=empty(),autoTiles=empty(),actors=[])
        for pos,c in enumerate(cells):
            x,y=pos%11,pos//11
            if c=='f37':c='f6'
            dest=exits.get((key,x,y))
            seam=(dest and c in ('f10','f11','f12','f13') and key in owner
                  and owner.get(dest[0])==owner[key] and rooms.joined((key,x,y),dest,exits))
            if (key,x,y) in waypoints:
                assert seam
                tag,label=waypoints[key,x,y]
                loc(tag,label)
                m['layers']['floor']['tiles'][y][x]=ground.index('fVaultActive')
                m['actors']['default'].append(dict(bp='Data.Blueprints.XX2.Events.BP_VaultPoint',
                                                   tag=tag,position=[x,y]))
                continue
            if seam:c="f3"  # seamless passages no longer need directional shadows
            terrain=c in ground and not c.startswith('s') and c not in passages and c!='f8'
            m['layers']['floor']['tiles'][y][x]=ground.index(c) if terrain else 0
            if terrain:continue
            tag=f'{key}_{x+1}_{y+1}_{c}'
            path={'i':'Items','m':'Enemies','d':'Doors','s':'Doors'}.get(c[0])
            if c in ('m59','m58'):db['eyes'].setdefault(key,[]).append(tag)
            if c in BODY_PARTS:continue
            if c=='f4':
                bpname='Events/BP_Lava'
            elif c=='h12' and key in ('P8','X22'):
                bpname='Events/BP_'+tag
                bp(bpname,c,silver_guide(key))
            elif c=='h12' and key in challenge:
                bpname='Events/BP_'+tag
                k=f'x_{f}_{x+1}_{y+1}'
                part=script(c).split('mapkey == "'+k+'"')[1].split('else if(mapkey')[0]
                bp(bpname,c,lines(part,k,c))
            elif c=='h11' and key=='X22':
                bpname='Events/BP_'+tag
                bp(bpname,c,[node('Flag','helpBook'),dict(yes=face_book(key,True),no=face_book(key,False))])
            elif c=='f10' and key in challenge:bpname='Events/BP_SilverStep'
            elif c=='f5' and key=='X23':bpname='Events/BP_CaveRestore'
            elif c=='f7' and key=='X24':bpname='Events/BP_SilverClear'
            elif c=='f7' and key=='X23':
                bpname='Events/BP_CaveReturn'
                portal('CaveReturn',*dest,record=False)
            elif key=='P8' and c=='f14':
                # This isolated hole behind the guide has no ordinary landing.
                bpname='Events/BP_CaveMouth'
                bp(bpname,c,[])
            elif c=='f14' or key in palace and c in ('f1','f2'):
                # The two palace worlds have different origins. Transfer to the
                # exact paired cell, even when the stair's local coordinates match.
                step=1 if c=='f2' else -1
                target=key[0]+str(f+step)
                assert maps[target][pos]=={'f14':'f6','f2':'f1','f1':'f2'}[c],tag
                name=('Fall_' if c=='f14' else 'Stair_')+tag
                bpname='Events/BP_'+name
                portal(name,target,x,y,c)
            elif c in passages:
                name='SideGate' if key=='R12' else 'ReturnPortal' if key=='R25' else 'Portal_'+tag
                bpname='Events/BP_'+name
                portal(name,*dest,c,source=(key,x,y,tag))
            elif c=='f5' and key=='R25':bpname='Events/BP_SecretPath'
            elif c=='f5' and key=='X14':bpname='Events/BP_Fountain'
            elif c=='f8':bpname='Events/BP_Forge'
            elif c=='f5' and key=='R1':bpname='Events/BP_DemonIntro'
            elif c=='f5' and f==17:
                bpname='Events/BP_DragonPath'
                message=lines(dragon_event(),'goldDragon','m2')
                transform=[consume('gemPickaxe'),node('SetFlag','dragonTransformed')]+message+[node('DragonTiles','gold')]
                bp(bpname,c,[owned('gemPickaxe'),dict(no=[],yes=[
                    node('DragonReady'),dict(no=[],yes=transform)])])
            elif tag=='M1_4_2_m32':bpname='Enemies/BP_EntranceSlime'
            elif tag=='R25_1_3_m33':bpname='Events/BP_RedSlime'
            elif path:bpname=path+'/BP_'+c
            elif c in ('f1','f2','f38','f39'):
                bpname='Events/BP_Stair_'+c
            else:
                bpname='Events/BP_'+tag
                if c=='h11':cmd=face_book(key)
                elif key in late:cmd=late_event(c,key,x+1,y+1)
                elif key in side|hidden:cmd=extra_npc(c,key,x+1,y+1)
                elif c.startswith('h'):cmd=(magic_npc if is_magic else npc)(c,f,x+1,y+1)
                elif c=='f5':cmd=dialog(c,f,x+1,y+1)+[node('Remove')]
                else:raise ValueError(tag)
                for kind in shops(cmd):db['shops'][tag]=kind.upper()
                bp(bpname,c,cmd)
            m['actors']['default'].append(dict(bp='Data.Blueprints.XX2.'+bpname.replace('/','.'),tag=tag,position=[x,y]))
        if key=='P15':
            m['BPClassVarChanged']['P15_7_2_h13']=dict(conditionVariable='palaceCleared',conditionValue=False)
            bp('Events/BP_RescuedKing','h14',[])
            m['actors']['default'].append(dict(bp='Data.Blueprints.XX2.Events.BP_RescuedKing',tag='P15_7_2_h14',position=[6,1]))
            m['BPClassVarChanged']['P15_7_2_h14']=dict(conditionVariable='palaceCleared',conditionValue=True)
            for x,flag in [(1,'westGuard'),(9,'eastGuard')]:
                for y in (1,2,3):
                    tag=f'P15_{x+1}_{y+1}_i18'
                    m['actors']['floor'].append(dict(bp='Data.Blueprints.XX2.Items.BP_i18',tag=tag,position=[x,y]))
                    m['BPClassVarChanged'][tag]=dict(conditionVariable=flag,conditionValue=True)
        cover_contents(m,key,ground)
        if key=='M1':entrance_layers(m,ground)
        if key in owner:children[key]=m
        else:
            animated_walls(m,ground)
            write(f'Data/Maps/{key}.json',m)
    # Fill only the unplaced corners of the T-shaped world, without expanding
    # the room maps, changing collision or adding any extra wall cells.
    atlas([spr('w36')]*121,11,'Assets/System/XX2/Water.png')
    rooms.compose(worlds,owner,exits,children,ground,write,loc,borders,animated_walls)
    # A fresh instance of this 11×11 template gets its own path, autotiles
    # and native Blueprint Actors on every descent, without writing map files.
    maze=read('Data/Maps/X21.json')
    maze.update(mapName=loc('XX_Z','白银'),actors={'floor':[],'default':[]})
    maze['layers']['floor'].update(tiles=[[ground.index('f3')]*11 for _ in range(11)],autoTiles=empty())
    write('Data/Maps/Z.json',maze)
    old_maps=[k for k in maps if k not in owner and k not in late|challenge]
    old_maps.extend(w for w in worlds if w.startswith('Vault'))
    outskirts=[k for k in maps if k in outside]
    after_towers=outskirts+[w for w in worlds if w.startswith('Palace')]+['P15']
    silver_maps=sorted(challenge)+['Z']
    write('Data/Maps/_info.json',dict(order=old_maps+after_towers+silver_maps))
    regions={'Mota':[k for k in maps if k.startswith('M')], 'Magic':list(reversed(magic)),
             'Side':[k for k in maps if k in side], 'Secret':[k for k in maps if k in hidden-owner.keys()]}
    regions.update({w:[w+'/_world'] for w in worlds})
    # The outskirts and throne room belong to the main palace's travel area.
    main_palace=owner['P1']
    regions[main_palace]=outskirts+regions[main_palace]+['P15']
    regions['Silver']=silver_maps
    P('Scripts/Source/Configs/RegionDict.lua').write_text('---@type table<string, string[]>\nreturn {\n'+
        ''.join(f'    {name} = {lua(entries)},\n' for name,entries in regions.items())+'}\n')
    for k,i,v in re.findall(r'\b([gnb]achievement(?:_desc)?)\[(\d+)\] = "([^"]*)";',source):loc('XX_'+k+'_'+i,v)
    P('Scripts/Source/XX2/Catalog.lua').write_text('-- Source tables from mting.swf. Rebuild via Tools/Import/tower.py.\nreturn '+lua(db).replace('},[','},\n[')+'\n')
def dynamic_text(key):
    # Only Flash's variable text uses the Big5/GBK reading. In particular, a
    # merchant's offer, a travel label and the item itself use different keys.
    if key in gift_notices or key in ('Palace','Secret','XX_Z','XX_END','XX_CRIT'):
        return True
    if key.startswith(('XX_MON_','XX_SPEC_','XX_ITEM_','XX_STATUS_','XX_BAG_','XX_SKILL_')):
        return True
    if re.fullmatch(r'XX_(?:[MRSXOP][0-9_]+|[bgn]achievement(?:_desc)?_\d+)',key):
        return True
    # Equipment panels bind text fields independently of the inventory IDs.
    return bool(re.fullmatch(r'XX_(BLADE|DRAIN|CRIMSON|HEAVEN|ROYAL|MIRROR|CRYSTAL|REFLECT|SPIRIT|SAGE)_(NAME|DESC)',key))

def workbook():
    from opencc import OpenCC
    cc=OpenCC('s2tw')
    def egg(text):
        # Taiwanese forms (e.g. 為) are encodable in CP950. Fail the import
        # instead of silently replacing a character or placeholder with '?'.
        prefix=text[:2] if text.startswith(('取得','获得')) else ''
        return prefix+cc.convert(text[len(prefix):]).encode('cp950').decode('gb18030')

    wb=load_workbook('Tools/Import/Base.xlsx')
    for sh in wb:
        for row in sh:
            if row[0].value=='QUICK_SAVE':row[2].value='数据 {slot} 保存成功！'
            if row[0].value in specials.DESCRIPTIONS:row[2].value=specials.DESCRIPTIONS[row[0].value]
            row[1].value=row[2].value
            if row[0].value!='ID' and (sh.title in ('Items','States') or row[0].value.startswith('S_')):
                row[2].value=egg(row[1].value)
        sh.cell(1,2).value='zh_CN';sh.cell(1,3).value='zh_ZHIE'
    words.update(zh_ZHIE='臸娥语',Magic='魔塔',Side='侧塔',Secret='密室',Palace='皇宫',Silver='白银')
    sh=wb.create_sheet('XX2');sh.append(['ID','zh_CN','zh_ZHIE'])
    for k,v in sorted(words.items()):
        alt=egg(v) if dynamic_text(k) else v
        sh.append((k,v or ' ',alt or ' '))
    wb.save('Data/Locale/Locale.xlsx')
if __name__=='__main__':
    generate()
    if P('Tools/Import/words.json').exists():words.update(read('Tools/Import/words.json'))
    workbook()
