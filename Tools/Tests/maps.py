"""Audit physical maps, real terrain IDs, actor placements, connected areas and stat records."""
from pathlib import Path
from collections import deque
import re
import json

def read(path):
    return json.loads(Path(path).read_text())

def terrain_grid(layer, tilemap):
    result=[]
    for tiles, autos in zip(layer['tiles'], layer['autoTiles'], strict=True):
        row=[]
        for tile, auto in zip(tiles, autos, strict=True):
            if auto:
                assert tile is None
                row.append({'XX2Stars':'w3','XX2Water':'w36','lava':'w2'}[auto])
            else:
                assert tilemap[tile] not in ('w2','w3','w36'), 'static wall where AutoTile expected'
                row.append(tilemap[tile])
        result.append(row)
    return result

def verify_covers(tilemap):
    import struct
    from collections import Counter
    for name in ('XX2Stars','XX2Water','lava'):
        data=read('Data/AutoTiles/'+name+'.json')
        assert data['type']=='autoTile' and not data['passable']
        if name=='lava':
            assert data['fileName'].endswith('/101-CF_Lava01.png') and not data['material']
        path=Path(data['fileName'].removeprefix('/Game/'))
        assert struct.unpack('>II',path.read_bytes()[16:24])==((384 if name=='lava' else 192),128)
    totals={'d1':0,'f7':0,'i13':0,'i15':0,'f6':0,'ice':0}
    counts=Counter()
    for file in Path('Data/Maps').rglob('*.json'):
        m=read(file)
        if not m.get('layers'):continue
        counts.update(v for layer in m['layers'].values() for row in layer['autoTiles'] for v in row if v)
        if file.stem=='M1':continue
        below={tuple(a['position']):a for a in m['actors']['floor']}
        assert len(below)==len(m['actors']['floor'])
        for wall in m['actors']['default']:
            if not re.search(r'_s[1-8]$',wall['tag']):continue
            assert read(wall['bp'].replace('.','/')+'.json')['parent']=='Data.Blueprints.XX2.Doors.BP_PortableWall'
            x,y=wall['position']
            tile=terrain_grid(m['layers']['floor'],tilemap)[y][x]
            item=below.pop((x,y),None)
            if file.stem=='X15' and (x,y)!=(10,2):
                assert tile=='f6' and item is None
                totals['f6']+=1
            elif file.stem=='X14' and (x,y)!=(5,1):
                assert tile=='w36' and item is None
                totals['ice']+=1
            else:
                assert tile==('w36' if file.stem=='X14' else 'f3') and item
                code=item['tag'].split('_')[-1]
                assert item['tag']==wall['tag']+'_'+code
                expected={'d1':'Doors.BP_d1','f7':'Events.BP_Secret_'+wall['tag'],
                          'i13':'Items.BP_i13','i15':'Items.BP_i15'}
                assert item['bp']=='Data.Blueprints.XX2.'+expected[code]
                totals[code]+=1
        assert not below,file
    assert totals==dict(d1=7,f7=8,i13=1,i15=1,f6=31,ice=17),totals
    assert counts['XX2Stars']==265 and counts['XX2Water']==492 and counts['lava']>=574
    print(f'Impassable AutoTiles: {dict(counts)}. Authored contents under covers: {totals}')

def verify_magic(original,tilemap,enemies):
    # Source coordinates are 1-based. The R25 trigger would create a passage to X15.
    reserved={(25,1,4),(25,1,1),(11,2,6),(17,6,6),(22,6,8),(6,7,1)}
    floors={}
    stairs={}
    for n in range(25,0,-1):
        data=read(f'Data/Maps/R{n}.json')
        assert data['width']==data['height']==11
        assert data['layerOrder']==['floor','default']
        grid=sum(terrain_grid(data['layers']['floor'],tilemap),[])
        actors=data['actors']['default']
        for actor in actors:
            x,y=actor['position']
            i=x+y*11
            kind=actor['tag'].split('_')[-1]
            assert grid[i]=='f3' and actor['tag']==f'R{n}_{x+1}_{y+1}_{kind}'
            bp=read(actor['bp'].replace('.','/')+'.json')
            assert bp['attrs']['texturePath'].endswith('/'+kind+'.png'),actor
            assert bp['compiledContent']['lua'] and bp['compiledContent']['meta']
            if actor['tag']=='R25_1_3_m33':
                assert bp['parent']=='Source.MapActors.ConditionalActor.ConditionalActor'
                nodes=bp['graph']['nodeGraph']['onCollision']['nodes']
                assert [node['nodeFunction'] for node in nodes]==['GlobalFunctions.Tower.Say']*6+['GlobalFunctions.Tower.RevealSlimeExit']
            elif kind.startswith('m'):
                assert bp['parent']=='Source.MapActors.Enemy' and bp['attrs']['ID']==kind
                enemies.add(kind)
            if kind in ('f1','f2'):
                target=n+(-1 if kind=='f1' else 1)
                stairs[n,i]=target
                direction='Down' if kind=='f1' else 'Up'
                assert bp['parent']==f'Data.Blueprints.Teleportations.BP_{direction}stair'
            grid[i]=kind
        wanted=original[f'r{n}'].copy()
        if n==25:
            assert wanted[33]=='f5'

        assert grid==wanted,[(n,i,a,b) for i,(a,b) in enumerate(zip(grid,wanted)) if a!=b]
        floors[n]=grid
        print(f'R{n}: 121 cells, {len(actors)} actors')
    assert len(stairs)==121
    for (n,i),target in stairs.items():
        if (n,i)==(2,93):
            assert floors[1][i]=='f3' # the demon creates the return stair
        else:
            assert stairs[target,i]==n
    # Check only the topology. Combat, keys and quest items are separate requirements.
    queue=deque([(25,115)])
    seen=set()
    while queue:
        n,i=queue.popleft()
        if (n,i) in seen:continue
        seen.add((n,i))
        if (n,i) in stairs:queue.append((stairs[n,i],i))
        for j in (i-1,i+1,i-11,i+11):
            if not 0<=j<121 or abs(i%11-j%11)>1:continue
            if floors[n][j][0]=='w' or (n,j%11+1,j//11+1) in reserved:continue
            queue.append((stairs.get((n,j),n),j))
    assert set(stairs)-seen=={(2,93)} and (1,93) in seen
    print('121 magic stair origins checked, all reachable in terrain graph without hidden rooms.')


def verify_rooms(original,tilemap,enemies,raw):
    routes=dict(re.findall(r'tele_point\.([rsxm]_\d+_\d+_\d+) = "([rsxm]_\d+_\d+_\d+)"',raw))
    world_keys={'Vault1':{1,2,3,4},'Vault5':{5,6},'Vault8':set(range(8,14)),'Vault16':{16,17}}
    owner={}
    origins={}
    boards={}
    doors={}
    count=0
    for world,keys in world_keys.items():
        manifest=read('Data/Maps/'+world+'/_world.json')
        assert manifest['type']=='worldMap' and manifest['worldName']=='{Secret}'
        assert {p['map'] for p in manifest['placements']}=={f'X{n}.json' for n in keys}
        board={}
        for part in manifest['placements']:
            k=part['map'][:-5]
            owner[k]=world
            x,y,w,h=part['rect']
            if world=='Vault1':assert (w,h)==(11,11)
            origins[k]=x+int(w==13),y+int(h==13)
            layer=terrain_grid(read(f'Data/Maps/{world}/{k}.json')['layers']['floor'],tilemap)
            assert len(layer)==h and all(len(row)==w for row in layer)
            for j,row in enumerate(layer):
                for i,tile in enumerate(row):
                    assert (x+i,y+j) not in board
                    board[x+i,y+j]=tile
        boards[world]=board
    def point(address):
        area,n,x,y=address.split('_')
        key=area.upper()+n
        ox,oy=origins.get(key,(0,0))
        return key,int(x)-1+ox,int(y)-1+oy
    openings=set()
    for a,b in routes.items():
        k,x,y=point(a)
        v,u,w=point(b)
        if k in owner and v!=k and owner[k]==owner.get(v):
            assert routes[b]==a
            dist=abs(x-u)+abs(y-w)
            assert dist==(1 if owner[k]=='Vault1' else 2)
            board=boards[owner[k]]
            assert board[x,y]==board[u,w]=='f3'
            if dist==2:
                between=(x+u)//2,(y+w)//2
                assert board[between]=='f3'
                openings.add((owner[k],between))
    for key in [f'S{n}' for n in range(1,11)]+[f'X{n}' for n in range(1,21)]:
        world=owner.get(key)
        file=f'{world}/{key}' if world else key
        m=read(f'Data/Maps/{file}.json')
        dx,dy=int(m['width']==13),int(m['height']==13)
        tiles=terrain_grid(m['layers']['floor'],tilemap)
        cells=[tiles[i//11+dy][i%11+dx] for i in range(121)]
        if key=='X14':
            water={(i%11,i//11) for i,c in enumerate(cells) if c=='w36'}
            ice=[a for a in m['actors']['default'] if a['tag'].startswith('Spring_')]
            assert len(water)==18 and water=={tuple(a['position']) for a in ice}
            for a in ice+m['actors']['floor']:
                assert m['BPClassVarChanged'][a['tag']]==dict(conditionVariable='springFrozen',conditionValue=True)
        for actor in m['actors']['default']:
            x,y=actor['position']
            x-=dx
            y-=dy
            i=x+11*y
            tag=actor['tag']
            code=tag.split('_')[-1]
            if tag.startswith('Spring_'):continue
            if key=='X15' and code=='s1' and cells[i]=='f6':cells[i]='f3'
            assert tag==f'{key}_{x+1}_{y+1}_{code}' and cells[i]=='f3'
            bp=read(actor['bp'].replace('.','/')+'.json')
            assert bp['attrs']['texturePath'].endswith('/'+code+'.png')
            assert bp['compiledContent']['lua'] and bp['compiledContent']['meta']
            if code.startswith('m'):enemies.add(code)
            if code in ('f1','f2'):
                target=int(key[1:])+(1 if code=='f2' else -1)
                assert original['s'+str(target)][i]==('f1' if code=='f2' else 'f2')
                count+=1
            if code in ('f14','f7','f10','f11','f12','f13'):
                if code=='f14':
                    v,u,w='S'+str(int(key[1:])-1),x,y
                    assert original[v.lower()][i]=='f6'
                else:
                    v,u,w=point(routes[f'{key[0].lower()}_{key[1:]}_{x+1}_{y+1}'])
                path=owner[v]+'/_world' if v in owner else v
                go,=[n for n in bp['graph']['nodeGraph']['onOverlap']['nodes'] if n['nodeFunction']=='goToMap']
                assert go['params']==['self',path+'.json',[u,w],code!='f14'],tag
                cue={'f14':3920,'f7':3916}.get(code,3914)
                assert bp['attrs']['stairSE']==f'/Game/Assets/Sounds/XX2/{cue}.mp3',tag
            cells[i]=code
        expected=original[key.lower()].copy()
        for i,c in enumerate(expected):
            if c in ('f10','f11','f12','f13') and key in owner:
                a=f'x_{key[1:]}_{i%11+1}_{i//11+1}'
                if owner.get(point(routes[a])[0])==world:expected[i]='f3'
        assert cells==expected,(key,[(i,a,b) for i,(a,b) in enumerate(zip(cells,expected)) if a!=b])
        if world:
            ox,oy=origins[key]
            for y in range(11):
                for x in range(11):del boards[world][x+ox,y+oy]
    for world,board in boards.items():
        for pos,tile in board.items():
            assert tile==('f3' if (world,pos) in openings else 'w3' if world=='Vault16' else 'w2'),(world,pos,tile)
    for address,dest in routes.items():
        key,x,y=point(address)
        if key not in owner and key[0] not in 'SXRM':continue
        offset=origins.get(key,(0,0))
        tile=original[key.lower()][(y-offset[1])*11+x-offset[0]]
        if tile.startswith('s'):
            tag=f'{key}_{x-offset[0]+1}_{y-offset[1]+1}_{tile}'
            obj=read('Data/Blueprints/XX2/Events/BP_Secret_'+tag+'.json')
            step,=[n for n in obj['graph']['nodeGraph']['onOverlap']['nodes'] if n['nodeFunction']=='goToMap']
            v,u,w=point(dest)
            assert step['params'][1:3]==[(owner[v]+'/_world' if v in owner else v)+'.json',[u,w]]
            doors[tag]=dest
    print(f'10 side floors / {count} stair ends / 10 falls / 20 rooms / 4 worlds / {len(doors)} concealed walls.')
    print('Vault1 uses original water walls, all joined passages are plain floor, no extra seam openings.')


def verify_events():
    arrivals=set()
    for path in Path('Data/Blueprints/XX2').rglob('*.json'):
        bp=read(path)
        events=bp.get('graph',{}).get('nodeGraph',{})
        for block in events.values():
            assert all(n['nodeFunction'].split('.')[-1] not in ('EnterTile','EnterOwner') for n in block['nodes']),path
        art=Path(bp.get('attrs',{}).get('texturePath','')).stem
        if art not in ('f4','f5','f8','i14'):continue
        assert not bp['attrs']['collisionEnabled'] and not events.get('onCollision',{}).get('nodes'),path
        overlap=events['onOverlap']
        names=[n['nodeFunction'] for n in overlap['nodes']]
        start=bp['graph']['startNodes']['onOverlap']
        assert names[start]=='GlobalFunctions.Utils.IF'
        meet=names.index('GlobalFunctions.Player.MeetPlayer')
        valid=names.index('GlobalFunctions.Utils.IsValidValue')
        links={(l['left'],l['right'],l['leftOutPin'],l['linkType']) for l in overlap['links']}
        assert {('default_0',meet,0,'Params'),(meet,valid,0,'Params'),(valid,start,0,'Params'),
                (start,0,0,'Exec')}<=links,path
        if art=='f4':assert 'GlobalFunctions.Tower.Lava' in names
        arrivals.add(path.stem)
    assert len(arrivals)==10,arrivals
    book_maps=set()
    for path in Path('Data/Maps').rglob('*.json'):
        if path.name.startswith('_'):continue
        for actor in read(path)['actors']['default']:
            if not actor['tag'].endswith('_h11'):continue
            bp=read(actor['bp'].replace('.','/')+'.json')
            nodes=bp['graph']['nodeGraph']['onCollision']['nodes']
            def calls(fn):return [n['params'] for n in nodes if n['nodeFunction']==fn]
            key=path.stem
            book_maps.add(key)
            name='HELP' if key=='R25' else key
            assert calls('GlobalFunctions.Tower.FaceBook')==[['{XX_BOOK_'+name+'}',key=='R25']],key
            assert calls('Engine.OpenWebView')==[['https://space.bilibili.com/8183775']]
            assert len(calls('GlobalFunctions.Tower.Say'))=={'M3':9,'R25':2}.get(key,0)
            assert len(calls('GlobalFunctions.Tower.Rescue'))==int(key=='R25')
            assert calls('GlobalFunctions.Tower.Prize')==[['n24']]
    assert len(book_maps)==23
    for lang in ('zh_CN','zh_ZHIE'):
        labels=Path('Scripts/Source/Locale/'+lang+'.lua').read_text()
        assert '["XX_SHARE_BOOK_1"] = "前往盐铁桶子的空间"' in labels
        assert all('["XX_BOOK_'+k+'"]' in labels for k in book_maps-{'R25'})
        assert '回复1000体力' in labels and '回复2000体力' not in labels
        assert '["Secret"] = "密室"' in labels
        assert 'Facebook' not in labels and 'XX_BOOK_ACCOUNT' not in labels
    overlay=Path('Data/UI/TowerOverlay.json').read_text()
    assert all(name not in overlay for name in ('BookEdit','BookMessage','BookDraft','BookAccount','BookProfile'))
    print('10 player-only arrival blueprints checked. All 23 h11 encounters and both locales verified.')


def verify():
    verify_events()
    ref = Path('Reference/xxmt2_output/scripts')
    original = {}
    for line in (ref/'frame_90/DoAction.as').read_text().splitlines():
        if not re.match(r'^[mrsx][0-9_]+ = ',line):continue
        key, data = line.split(' = ')
        if key.startswith('x') and int(key[1:])>20:continue
        original[key] = data.strip('";$').split('$')
        assert len(original[key]) == 121
    assert read('Data/Configs/Gameplay.json')['hideDisconnectedRegions']['value']
    order=read('Data/Maps/_info.json')['order']
    assert order[50:]==[f'S{i}' for i in range(1,11)]+['X7','X14','X15','X18','X19','X20','Vault1','Vault5','Vault8','Vault16']
    assert order[:50] == [f'M{i}' for i in range(1,26)]+[f'R{i}' for i in range(25,0,-1)]
    tilemap = ['f3','f6','w1','w2','w3','w30','w31','w32','w33','w34','w35','w4','w5','s3','s5','s6','w36','f9','f10','f11','f12','f13','f8']
    passable = read('Data/Tilesets/XX2.json')['passable']
    assert passable == [True,True]+[False]*15+[True]*6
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
        grid = sum(terrain_grid(data['layers'][terrain],tilemap),[])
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
                assert re.fullmatch(r'/Game/Assets/Sounds/XX2/109_\d+_\d+\.wav',bp['attrs']['gateSE'])
            if kind[0]=='m':
                assert bp['parent']=='Source.MapActors.Enemy'
                assert not bp['graph']['nodeGraph'].get('onCollision',{}).get('nodes')
                if actor['tag']=='M1_4_2_m32':
                    suppress,=bp['graph']['nodeGraph']['onDefeat']['nodes']
                    assert suppress['nodeFunction']=='GlobalFunctions.Tower.RemoveOnMap'
                    assert suppress['params']==['R25.json','R25_1_3_m33']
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
        grid=sum(terrain_grid(initial['layers'][layer],tilemap),[])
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
    verify_covers(tilemap)
    verify_magic(original,tilemap,enemies)
    verify_rooms(original,tilemap,enemies,raw)
    enemies.update({'m86','m87','m88','m89','m42','m71','m21','m22','m67'})
    assert enemies=={k for k in read('Data/General/Enemy.json')['members'] if re.fullmatch('m[0-9]+',k)}
    silver=read('Tools/Import/SilverStats.json')
    assert {k:(d['special'],d['hp'],d['atk']) for k,d in silver.items()}=={
        'm36':(80,2,50),'m37':(81,9,150),'m60':(82,7,150),'m61':(83,7,200)}
    for enemy in sorted(enemies):
        src=next(ref.glob('DefineSprite_*_'+enemy+'/frame_1/DoAction.as')).read_text()
        stats=read('Data/General/Enemy.json')['members'][enemy]
        for field,key in zip(('MAXHP','ATK','DEF','EXP','GOLD','chargeLimit'),('myhp','myatk','mydef','myexp','mygold','maxcharge')):
            html_field={'MAXHP':'hp','ATK':'atk','DEF':'def','EXP':'experience','GOLD':'money'}.get(field)
            expected=silver[enemy][html_field] if enemy in silver and html_field else int(re.search(r'^'+key+r' = (\d+);',src,re.M)[1])
            assert stats[field]==expected,(enemy,field)
    print(f'80 source maps / 9680 cells / {len(enemies)} enemy records checked (SWF with four HTML5 special encounters).')
if __name__=='__main__':
    verify()
