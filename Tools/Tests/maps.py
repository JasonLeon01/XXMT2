"""Audit physical maps, real terrain IDs, actor placements, connected areas and stat records."""
from pathlib import Path
from collections import deque
import re
import json

def read(path):
    return json.loads(Path(path).read_text())

def verify():
    ref = Path('Reference/xxmt2_output/scripts')
    original = {}
    for line in (ref/'frame_90/DoAction.as').read_text().splitlines():
        if not re.match(r'^m[0-9_]+ = ',line):continue
        key, data = line.split(' = ')
        original[key] = data.strip('";$').split('$')
        assert len(original[key]) == 121
    assert read('Data/Configs/Gameplay.json')['hideDisconnectedRegions']['value']
    assert read('Data/Maps/_info.json')['order'] == [f'M{i}' for i in range(1,26)]
    tilemap = ['f3','f6','w1','w2','w3','w30','w31','w32','w33','w34','w35']
    passable = read('Data/Tilesets/XX2.json')['passable']
    assert passable == [True,True]+[False]*9
    enemies = set()
    stairs = {}
    raw = (ref/'frame_131/DoAction.as').read_text()
    routes = dict(re.findall(r'floor_version\.(m_\d+_\d+_\d+) = "(\d+_\d+)"',raw))
    for n in range(1,26):
        data = read(f'Data/Maps/M{n}.json')
        assert data['width'] == data['height'] == 11
        terrain,objects=('normal','normal') if n==1 else ('floor','default')
        if n==1:
            assert data['layerOrder']==['floor','normal','gledi','default']
            assert all(layer.get('visible', True) for layer in data['layers'].values())
            switch,=data['actors']['floor']
            control=read(switch['bp'].replace('.','/')+'.json')
            assert not control['attrs'].get('texturePath') and not control['attrs']['collisionEnabled']
            nodes=control['graph']['nodeGraph']['onCreate']['nodes']
            assert nodes[0]['params']==['mageDead']
            assert [node['params'] for node in nodes[1:] if node['nodeFunction']=='GlobalFunctions.GameMap.SetLayerVisible']==[
                ['normal',False],['gledi',True],['gledi',False],['normal',True]]
        grid = [tilemap[t] for row in data['layers'][terrain]['tiles'] for t in row]
        moves = {i for i,x in enumerate(grid) if x[0]!='w'}
        occupied = set()
        for actor in data['actors'][objects]:
            x,y = actor['position']
            i = x+y*11
            assert i in moves and i not in occupied
            occupied.add(i)
            prefix, cx, cy, kind = actor['tag'].split('_')
            assert (prefix,int(cx),int(cy))==(f'M{n}',x+1,y+1)
            bp = read(actor['bp'].replace('.','/')+'.json')
            assert bp['attrs']['texturePath'].endswith('/'+kind+'.png')
            assert bp['compiledContent']['lua'] and bp['compiledContent']['meta']
            stock={'d1':'Y','d2':'B','d3':'R','d4':'General'}
            if kind in stock:
                assert bp['parent']=='Data.Blueprints.Doors.BP_Door_'+stock[kind]
                assert bp['attrs']['scriptMixin'] and 'scriptPath' not in bp['attrs']
                assert 'graph' not in bp
            else:
                assert not bp['attrs'].get('scriptMixin')
            if kind=='d5':
                assert bp['parent']=='Source.MapActors.DoorBase.DoorBase'
                assert bp['graph']['nodeGraph']['onCollision']['nodes'][-1]['nodeFunction']=='openDoor'
            if kind.startswith('d'):
                assert bp['attrs']['defaultRect']==[[0,0,32,32]]
                assert bp['attrs']['openInterval']==1/26
                assert bp['attrs']['gateSE'].endswith('/109.mp3')
            if kind[0]=='m':
                assert bp['parent']=='Source.MapActors.Enemy'
                assert not bp['graph']['nodeGraph'].get('onCollision',{}).get('nodes')
                if kind in ('m2','m24','m42'): assert bp['graph']['nodeGraph']['onDefeat']['nodes']
                assert bp['attrs']['ID']==kind
                enemies.add(kind)
            if kind in ('f1','f2','f38','f39'):
                step = 1 if kind in ('f2','f39') else -1
                target = str(n+step)
                if kind in ('f38','f39'):
                    target = routes[f'm_{n}_{x+1}_{y+1}']
                    assert int(target.split('_')[0]) == n+step
                direction = 'Up' if step==1 else 'Down'
                assert bp['parent']=='Data.Blueprints.Teleportations.BP_'+direction+'stair'
                assert not bp['attrs']['collisionEnabled'] and 'onOverlap' not in bp['graph']['nodeGraph']
                parent=read(bp['parent'].replace('.','/')+'.json')
                assert parent['attrs']['stairDirection']==direction
                assert any(node['nodeFunction']=='go'+direction+'stairs'
                           for node in parent['graph']['nodeGraph']['onOverlap']['nodes'])
                stairs[n,i]=original['m'+target][i]
            grid[i]=kind
        groups=[]
        while moves:
            queue=deque([moves.pop()])
            group=set()
            while queue:
                i=queue.popleft()
                group.add(i)
                for j in (i-1,i+1,i+11,i-11):
                    if j in moves and abs(i%11-j%11)<=1:
                        moves.remove(j)
                        queue.append(j)
            groups.append(group)
        if n in {6,7,8,9,21,22,23}:
            assert len(groups)==2
            for side in range(2):
                src=original[f'm{n}_{side}']
                region={i for i,t in enumerate(src) if not t.startswith('w')}
                assert region in groups
                for i in region: assert src[i]==grid[i],(n,i)
            for i,t in enumerate(grid):
                if t.startswith('w'):assert t in {original[f'm{n}_0'][i],original[f'm{n}_1'][i]}
        else:
            assert grid==original[f'm{n}']
        print(f'M{n}: 121 cells, {len(occupied)} actors, {len(groups)} terrain component(s)')
    for (floor,cell),destination in stairs.items():
        # The mage creates the downward stair after combat.
        if (floor,cell)==(24,38):assert destination=='f3'
        else:assert destination in ('f1','f2','f38','f39'),(floor,cell,destination)
    print(f'{len(stairs)} stair origins and destinations verified.')
    for n,slot,source in [(1,494,'h9'),(25,496,'m42')]:
        ss=next(ref.glob(f'DefineSprite_*_{source}/frame_1/DoAction.as')).read_text()
        expected=re.search(r'_root\.m'+str(n)+r' = "([^"]+)"',ss)[1].strip('$').split('$')
        key=f'M{n}.json'
        saved=read(f'Review/Saves/Save_{slot}.json')
        initial=read('Data/Maps/'+key)
        layer='gledi' if n==1 else 'floor'
        grid=[tilemap[t] for row in initial['layers'][layer]['tiles'] for t in row]
        actors=initial['actors']['gledi'] if n==1 else initial['actors']['default']+saved['addedActors'][key]
        if n==25:
            for edit in saved['destroyedTerrain'][key]['floor']:
                x,y=edit['position']
                grid[x+y*11]=tilemap[edit['tileID']]
        for actor in actors:
            if actor['tag'] in saved['destroyedActors'][key]:continue
            x,y=actor['position']
            bp=read(actor['bp'].replace('.','/')+'.json')
            grid[x+y*11]=Path(bp['attrs']['texturePath']).stem
        assert grid==expected,[(n,i,a,b) for i,(a,b) in enumerate(zip(grid,expected)) if a!=b]
        print(f'M{n} return: 121 cells verified against {source}.')
    assert len(enemies)==27
    for enemy in sorted(enemies | {'m42','m71'}):
        src=next(ref.glob('DefineSprite_*_'+enemy+'/frame_1/DoAction.as')).read_text()
        stats=read('Data/General/Enemy.json')['members'][enemy]
        for field,key in zip(('MAXHP','ATK','DEF','EXP','GOLD','chargeLimit'),('myhp','myatk','mydef','myexp','mygold','maxcharge')):
            assert stats[field]==int(re.search(r'^'+key+r' = (\d+);',src,re.M)[1]),(enemy,field)
    print('25 maps / 3025 cells / 27 initial enemy records, return boss and golden dragon verified against the SWF export.')
if __name__=='__main__':
    verify()
