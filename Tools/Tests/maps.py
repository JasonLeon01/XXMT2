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
    for line in (ref/'frame_90/DoAction.as').read_text().splitlines()[:14]:
        key, data = line.split(' = ')
        original[key] = data.strip('";$').split('$')
        assert len(original[key]) == 121
    assert read('Data/Configs/Gameplay.json')['hideDisconnectedRegions']['value']
    assert read('Data/Maps/_info.json')['order'] == [f'M{i}' for i in range(1,11)]
    tilemap = ['f3','f6','w1','w2','w3','w30','w31','w32','w33','w34']
    passable = read('Data/Tilesets/XX2.json')['passable']
    assert passable == [True,True]+[False]*8
    enemies = set()
    for n in range(1,11):
        data = read(f'Data/Maps/M{n}.json')
        assert data['width'] == data['height'] == 11
        grid = [tilemap[t] for row in data['layers']['floor']['tiles'] for t in row]
        moves = {i for i,x in enumerate(grid) if x[0]!='w'}
        occupied = set()
        for actor in data['actors']['default']:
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
                assert not bp['graph']['nodeGraph']['onCollision']['nodes']
                assert bp['attrs']['ID']==kind
                enemies.add(kind)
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
        if 6<=n<=9:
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
    assert len(enemies)==19
    for enemy in sorted(enemies):
        src=next(ref.glob('DefineSprite_*_'+enemy+'/frame_1/DoAction.as')).read_text()
        stats=read('Data/General/Enemy.json')['members'][enemy]
        for field,key in zip(('MAXHP','ATK','DEF','EXP','GOLD','chargeLimit'),('myhp','myatk','mydef','myexp','mygold','maxcharge')):
            assert stats[field]==int(re.search(r'^'+key+r' = (\d+);',src,re.M)[1]),(enemy,field)
    print('10 maps / 1210 cells / 19 enemy records verified against the SWF export.')
if __name__=='__main__':
    verify()
