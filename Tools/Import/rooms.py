"""Build Ludork world placements only for reciprocal matching boundary exits."""
import re
from pathlib import Path
from collections import defaultdict,deque

def address(s):
    tower,n,x,y=s.split('_')
    return (tower.upper()+n,int(x)-1,int(y)-1)

def links(source):
    return {address(a):address(b) for a,b in re.findall(
        r'tele_point\.([mrsxop]_\d+_\d+_\d+) = "([mrsxop]_\d+_\d+_\d+)"',source)}

def joined(a,b,exits):
    room,x,y=a
    other,u,v=b
    return (room!=other and room[0]==other[0] and exits.get(b)==a
            and (abs(x-u),abs(y-v)) in ((10,0),(0,10)))

# Names follow the physical layout, not the order in which rooms are visited.
SEAM_NAMES={
    ('X1','X3'):'北侧水道', ('X2','X3'):'西侧水道', ('X3','X4'):'东侧水道',
    ('X5','X6'):'毒龙通道',
    ('X8','X9'):'西北通道', ('X9','X10'):'东北通道', ('X10','X13'):'东侧通道',
    ('X12','X13'):'东南通道', ('X11','X12'):'西南通道', ('X8','X11'):'西侧通道',
    ('X17','X16'):'锻造通道',
    ('P2','P1'):'南门通道', ('P2','P3'):'东翼入口', ('P4','P3'):'东北回廊',
    ('P9','P2'):'西翼入口', ('P9','P6'):'西南回廊', ('P7','P9'):'西翼长廊',
    ('P7','P8'):'西北回廊', ('P14','P8'):'王座前廊', ('P13','P14'):'北侧长廊',
    ('P10','P5'):'地下南廊', ('P11','P10'):'地下中廊', ('P12','P11'):'地下北廊',
}

def seam_points(exits,owners):
    points={}
    for start,end in exits.items():
        a,x,y=start
        b,u,v=end
        if a not in owners or not joined(start,end,exits):continue
        # Use exactly one of the two original tiles, never a filler cell.
        # The west/north room owns its east/south exit, even with a shared rim.
        if x<u or y<v:continue
        assert owners[a]==owners[b]
        tag=('Palace' if a.startswith('P') else 'Vault')+'_'+a+'_'+b
        points[start]=(tag,SEAM_NAMES[a,b])
    assert len({tag for tag,_ in points.values()})==len(points)==len(SEAM_NAMES)
    return points

def layout(exits):
    edges=defaultdict(list)
    for (a,x,y),(b,u,v) in exits.items():
        # Outdoors also has matching axes but unrelated walkable edges.
        if a[0] not in 'XP' or not joined((a,x,y),(b,u,v),exits):continue
        edges[a].append((b,(x-u)//10,(y-v)//10))
    groups={}
    occupied={}
    for first in sorted(edges,key=lambda k:(k[0]!='X',int(k[1:]))):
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
        world=('Palace' if first[0]=='P' else 'Vault')+first[1:]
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
            worldName=loc('Palace','皇宫') if world.startswith('Palace') else loc('Secret','密室'),
            width=width*pitch+pad,height=height*pitch+pad,layerOrder=['floor','default'],
            fog=dict(enabled=False,colour=[255]*4,density=.5,scale=256,velocity=[15,15],turbulence=.5,seed=0),
            panorama='/Game/Assets/System/XX2/Water.png' if world=='Vault1' else '',placements=placements))
