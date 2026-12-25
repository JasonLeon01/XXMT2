"""Build Ludork world placements only for reciprocal matching boundary exits."""
import re
from pathlib import Path
from collections import defaultdict,deque

def address(s):
    tower,n,x,y=s.split('_')
    return (tower.upper()+n,int(x)-1,int(y)-1)

def links(source):
    return {address(a):address(b) for a,b in re.findall(
        r'tele_point\.([mrsx]_\d+_\d+_\d+) = "([mrsx]_\d+_\d+_\d+)"',source)}

def layout(exits):
    edges=defaultdict(list)
    for (a,x,y),(b,u,v) in exits.items():
        if a==b or not a.startswith('X') or not b.startswith('X'):continue
        if exits.get((b,u,v))!=(a,x,y):continue
        if (abs(x-u),abs(y-v)) not in [(10,0),(0,10)]:continue
        edges[a].append((b,(x-u)//10,(y-v)//10))
    groups={}
    occupied={}
    for first in sorted(edges,key=lambda k:int(k[1:])):
        if first in occupied:continue
        loc={first:(0,0)}
        todo=deque([first])
        while todo:
            a=todo.popleft()
            for b,dx,dy in edges[a]:
                at=(loc[a][0]+dx,loc[a][1]+dy)
                if b in loc:assert loc[b]==at
                else:
                    assert at not in loc.values()
                    loc[b]=at
                    todo.append(b)
        left=min(x for x,y in loc.values())
        top=min(y for x,y in loc.values())
        world='Vault'+first[1:]
        groups[world]={k:(x-left,y-top) for k,(x,y) in loc.items()}
        for k in loc:occupied[k]=world
    return groups,occupied

def boundaries(groups,maps):
    # Use the original room edges wherever they already supply the boundary.
    # For unbounded rooms add one shared strip in the group's own material.
    from collections import Counter
    result={}
    for world,positions in groups.items():
        wall=Counter(c for key in positions for c in maps[key] if c.startswith('w')).most_common(1)[0][0]
        joins=[]
        for key,(col,row) in positions.items():
            for other,(x,y) in positions.items():
                if (x-col,y-row) not in ((1,0),(0,1)):continue
                for i in range(11):
                    a,b=(11*i+10,11*i) if x>col else (110+i,i)
                    left,right=maps[key][a],maps[other][b]
                    if left.startswith('w') or right.startswith('w'):continue
                    joins.append((left,right))
        enclosed=all(pair in [('f11','f10'),('f13','f12')] for pair in joins)
        result[world]=(0 if enclosed else 1,wall)
    return result

def compose(groups,owners,exits,rooms,ground,write,loc,borders,animated_walls):
    # One common lava wall between adjacent 11x11 interiors. Each child owns its
    # east and south seam. Only the outside edge includes a north/west border.
    for world,positions in groups.items():
        pad,material=borders[world]
        pitch=11+pad
        width=max(x for x,y in positions.values())+1
        height=max(y for x,y in positions.values())+1
        placements=[]
        base='Data/Maps/'+world+'/'
        for key,(col,row) in positions.items():
            child=rooms[key]
            dx,dy=pad*int(col==0),pad*int(row==0)
            w,h=pitch+dx,pitch+dy
            child.update(width=w,height=h)
            for layer in child['layers'].values():
                fill=ground.index(material) if layer['layerName']=='floor' else None
                tiles=[[fill]*w for _ in range(h)]
                for y,line in enumerate(layer['tiles']):tiles[y+dy][dx:dx+11]=line
                layer.update(tiles=tiles,autoTiles=[[None]*w for _ in range(h)])
            for layer in child['actors'].values():
                for actor in layer:
                    x,y=actor['position']
                    actor['position']=[x+dx,y+dy]
            floor=child['layers']['floor']['tiles']
            for (a,x,y),(b,u,v) in exits.items():
                if not pad or key!=a or owners.get(b)!=world or a==b:continue
                if x-u==10 and y==v:floor[y+dy][w-1]=0
                if y-v==10 and x==u:floor[h-1][x+dx]=0
            animated_walls(child,ground)
            write(base+key+'.json',child)
            placements.append(dict(map=key+'.json',rect=[col*pitch+pad-dx,row*pitch+pad-dy,w,h]))
        keys=sorted(positions,key=lambda k:int(k[1:]))
        write(base+'_info.json',dict(order=keys))
        write(base+'_world.json',dict(type='worldMap',
            worldName=loc('Secret','密室'),
            width=width*pitch+pad,height=height*pitch+pad,layerOrder=['floor','default'],
            fog=dict(enabled=False,colour=[255]*4,density=.5,scale=256,velocity=[15,15],turbulence=.5,seed=0),
            panorama='/Game/Assets/System/XX2/Water.png' if world=='Vault1' else '',placements=placements))
