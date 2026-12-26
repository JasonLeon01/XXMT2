"""Editable nodes for damage estimation, the counterattack and battle resources."""
from tower import Graph,meta,node,link,write,P
signatures={
'CurrentMapPath':('','string'),'ShowVaultHint':('',),
'SilverGuide':('rest:bool','guide'),'EnterCave':('',),'EnterSilverFloor':('',),
'DescendSilver':('',),'RestoreCaveHP':('',),'SilverResult':('','wait'),
'FlightSupplies':('','fork'),'SpiritFlame':('',),'Ending':('',),
'IceReward':('',),'ClearPoisonDragon':('',),'Spread':('code:string',),'Relic':('',),'Attune':('kind:int',),'HolyWater':('',),'Orb':('kind:int',),
'SlimePresent':('','fork'),'RevealSlimeExit':('',),'Forge':('',),
'Flag':('key:string','fork'),'SetFlag':('key:string',),
'OpenTool':('mode:string slot:int',),'CheckBooks':('mode:string',),'CheckRelics':('complete:bool','fork'),
'Add':('field:string delta:int',),'Say':('speaker:string text:string face:string','wait'),
'MessageBox':('text:string','wait'),
'NotifyPickup':('itemID:string text:string',),'Ask':('text:string','wait'),'Prize':('key:string',),
'Clear':('status:string',),
'GuardsCleared':('','fork'),'LevelAtLeast':('level:int','fork'),
'Place':('kind:string x:int y:int',),'Rebuild':('map:string',),'Lava':('',),'ClearDragon':('',),
'FaceBook':('welcome:string rescue:bool','wait'),'Rescue':('',),'ClearOctopus':('',),'Drop':('code:string',),
'JoinPrincess':('',),'DragonReady':('','fork'),'DragonTiles':('phase:string',),
'Remove':('',),'RemoveOnMap':('mapPath:string tag:string',),'Shop':('kind:string','wait'),
'Field':('key:string','int'),'Store':('key:string value:int',),
'Less':('a:int b:int','bool'),'Pick':('test:bool yes:int no:int','int'),
'CeilDiv':('a:int b:int','int'),'Plus':('a:int b:int','int'),'Minus':('a:int b:int','int'),
'Times':('a:int b:int','int'),'Max':('a:int b:int','int'),'Min':('a:int b:int','int'),
}
P('Scripts/GlobalFunctions/Tower_meta.lua').write_text('local _METADATA = { Tower = {attrs={},\n'+''.join(meta(k,*v) for k,v in signatures.items())+'}}\nreturn _METADATA\n')
class Expr:
    def __init__(self,name,*args):self.name=name;self.args=args
    def __add__(self,o):return Expr('Plus',self,o)
    def __sub__(self,o):return Expr('Minus',self,o)
    def __mul__(self,o):return Expr('Times',self,o)
    def __lt__(self,o):return Expr('Less',self,o)
    def div(self,o):return Expr('CeilDiv',self,o)
    def at_least(self,o):return Expr('Max',self,o)
    def at_most(self,o):return Expr('Min',self,o)
def field(s):return Expr('Field',s)
def pick(test,a,b):return Expr('Pick',test,a,b)
class Formula(Graph):
    def __init__(self):super().__init__();self.prev=None;self.line=0
    def store(self,key,expr):
        i=self.add(node('Store',key,0),0,self.line)
        if self.prev is not None:self.links.append(link(self.prev,i))
        self.prev=i
        depths={}
        def emit(a,j,pin,depth):
            if not isinstance(a,Expr):self.nodes[j]['params'][pin]=a;return
            row=depths.get(depth,self.line+1)
            n=self.add(node(a.name,*[False if a.name=='Pick' and k==0 else 0 for k in range(len(a.args))]),-depth,row)
            depths[depth]=row+1
            self.links.append(link(n,j,0,pin,'Params'))
            for k,v in enumerate(a.args):emit(v,n,k,depth+1)
        emit(expr,i,1,1)
        self.line=max(depths.values())+1
    def save(self,key):
        write('Data/CommonFunctions/XX2'+key+'.json',dict(parent=None,type='commonFunction',**self.graph('common')))
a,d,h,b,f,n=map(field,('atk','def','hp','mat','mdf','hits'))
g=Formula()
g.store('strike',pick(a+field('pierce')<f,0,(a-f).at_least(1)))
g.store('counter',pick(field('magic')<1,pick(b+field('guard')<d,0,(b-d).at_least(1)),b)+field('fixed'))
g.store('rounds',h.div(field('strike').at_least(1))-1)
g.store('loss',field('counter')*n*field('rounds'))
g.store('critical',pick(field('strike')<1,f-field('pierce'),pick(field('rounds')<1,0,f+h.div(field('rounds').at_least(1)))))
g.save('Forecast')
g=Formula()
g.store('left',(field('hp')-field('hit')).at_least(0))
g.store('received',pick(field('left')<1,0,field('counter')*n))
g.store('lifeAfter',(field('life')-field('received')).at_least(0))
g.store('fatigueAfter',field('fatigue')+pick(field('received')<1,0,field('sticky')))
g.save('Exchange')
