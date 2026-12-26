"""Generate editable Ludork UI hierarchies with original, unscaled symbol layers."""
from tower import *
from swf import main
import ui_tracks
import xml.etree.ElementTree as ET
D=P('Assets/System/XX2')
def asset(name,file):
    shutil.copyfile(file,D/(name+'.png'))
def rect(name,x,y,w,h,rgba):return ui(name,'SolidRect',x,y,w,h,size=[w,h],fillColor=rgba)
def ui(name,kind,x,y,w,h,children=None,**props):
    control=kind if kind.startswith('Project:') else 'Engine.'+kind
    return dict(name=name,controlId=control,properties=props,editor={},children=children or [],
        slot=dict(anchors=dict(min=[0,0],max=[0,0]),offsets=dict(left=x,top=y,right=w,bottom=h),alignment=[0,0],autoSize=kind=='PlainText',zOrder=0))
def pic(name,tex,x,y,w,h,src=None,tile=False):
    p=dict(texture=tex if tex.startswith('/') else '/Game/Assets/System/XX2/'+tex+'.png')
    if src:p.update(textureRect=src)
    if tile:p.update(drawAs='Tile')
    return ui(name,'Image',x,y,w,h,**p)
white=[255]*4
gold=[255,243,83,255]
green=[117,255,162,255]
red=[255,77,65,255]
def text(name,x,y,size=15,colour=white,align=0):
    t=ui(name,'PlainText',x,y,0,0,text='',characterSize=size,colour=colour)
    if align==1:t['properties']['lineAlignment']='right'
    t['slot']['alignment'][0]=align
    return t
def panel(name,x,y,w,h,kids):return ui(name,'Canvas',x,y,w,h,kids,size=[w,h])
def view(name,children,animations=None):
    r=panel('Root',0,0,570,460,children);del r['slot']
    data=dict(type='uiAsset',designSize=dict(width=570,height=460),
              palette=dict(exposed=True,displayName=name,category='Windows'),root=r)
    if animations:data['animations']=animations
    write('Data/UI/'+name+'.json',data)
def stone(name,x,y,w,h):return pic(name,'Stone',x,y,w,h,tile=True)
def skin(name,x,y,w,h,children,skin=None):
    prefix=[stone(name+'Stone',1,1,w-2,h-2)]
    if skin:prefix.append(pic(name+'Frame',skin,0,0,w,h,[0,0,w,h]))
    else:prefix=[rect(name+'Rim',0,0,w,h,[170,0,117,255]),stone(name+'BG',3,3,w-6,h-6)]
    return panel(name,x,y,w,h,prefix+children)
def actor(name,c,x,y):
    return pic(name,'/Game/Assets/Characters/XX2/'+c+'.png',x,y,32,32,[0,0,32,32])
def hit(name,x,y,w,h):
    button=ui(name,'Button',x,y,w,h,texture='/Game/Assets/System/XX2/Hit.png')
    button['slot']['zOrder']=10
    return button
for key,id in [('Initial',7),('TitleSkin',60),('TitleBase',36)]:asset(key,root/f'frames/{id}.png')
for key,id,n in [('Talk','talkbox',1),('Msg','msgbox',1),('Sword','wsword',1),('Shield','wshield',1),('Award','wachievement',1),('Victory','battlewin',18),('Dead','wgameover',60),('Panel',4145,1),('Command','wcommandlist',1),('Door','wop_door',1)]:
    asset(key,spr(id,n))
asset('Stone',root/'images/79.png')
asset('DoorNo',spr('wop_door',2))
asset('Transfer',spr('wregenerate'))
asset('Party',spr(4154))
asset('SelectSkill',spr(3678))
asset('Equipped',spr(3933))
for n in range(1,51):asset('Achievement'+str(n),spr(3658,n))
for n in range(1,6):asset('Lamp'+str(n),root/'frames'/f'{132+n}.png')
# Original three-panel title leaves the first and last labels in their own layers.
t=[pic('Backdrop','TitleBase',0,0,570,460),pic('Logo','TitleSkin',0,0,570,320,[0,0,570,320]),pic('Footer','TitleSkin',0,410,570,50,[0,410,570,50])]
for i,x in enumerate([11,151,291,431],1):

    if i in [1,4]:
        src=root/'buttons'/('DefineButton2_4011' if i==1 else 'DefineButton2_4020')
        asset('Normal'+str(i),src/'1_up.png')
        asset('Hover'+str(i),src/'2_over.png')
        t.extend([pic('Option'+str(i),'Normal'+str(i),x,363,128,32),pic('Focus'+str(i),'Hover'+str(i),x,363,128,32)])
    else:t.extend([stone('Option'+str(i),x,363,128,32),pic('Label'+str(i),'LoadInk' if i==2 else 'SettingsInk',x,363,128,32)])
    t.append(hit('Select'+str(i),x,363,128,32))
black=[0,0,0,255]
t += [panel('Story',0,0,570,460,[
          pic('StoryFrame','Title/StoryFrame',0,0,576,480),
          pic('StoryText','Title/StoryText',57,69,460,308),
          pic('StoryEnter','Title/Enter',465,369,73,27)]),
      panel('Opening',0,0,570,460,[
          rect('Night',0,0,570,460,black),
          pic('OpeningWall','Title/Brick',0,142,570,320,tile=True),
          pic('Forest','Title/Forest',-18,0,588,296),
          pic('Dusk','Title/Dusk',-15,-21,599,330),
          rect('Sky',0,0,570,309,black),
          pic('Horizon','Title/Shadow',-15,196,599,160),
          pic('Ink','Title/Ink',24,200,190,100)]),
      panel('Prologue',0,0,570,460,[
          rect('StoryShade',33,32,512,374,black),
          pic('StoryWall','Title/Brick',0,0,570,460,tile=True),
          pic('StoryForest','Title/Forest',-18,0,588,296),
          pic('StoryShadow','Title/Shadow',-15,196,599,160)]),
      hit('Continue',0,0,570,460)]
view('Title',t,ui_tracks.title())
# In the ending movie depth 8 is a button, independent of the artwork.
asset('EndingSkip',root/'buttons/DefineButton2_4170/1_up.png')
view('Ending',[
    rect('Background',0,0,570,460,black),
    panel('Finale',0,0,570,460,[
        pic('Palace','Ending/Palace',0,0,570,460),
        pic('Cracks','Ending/Cracks',186,132,290,218),
        rect('Veil',0,0,570,460,black),
        pic('Bolt','Ending/Bolt',242,-169,146,359),
        rect('Pulse',0,0,570,460,white),
        rect('Whiteout',0,0,570,460,white)]),
    pic('Tableau','Ending/Tableau',10,125,300,288),
    rect('Blackout',0,0,570,460,black),
    rect('Shade',0,0,570,460,black),
    pic('Credits','Ending/Credits',172,466,380,420),
    rect('Fade',0,0,570,460,black),
    pic('SkipLabel','EndingSkip',520,428,48,23),
    hit('Skip',500,411,70,49)],ui_tracks.ending())
# Flash depth 258 covers only the map. Fade to full opacity before loading
# a destination, then play the original reveal on the newly prepared map.
asset('MapCover',spr(3689))
view('RegionTitle',[pic('Cover','MapCover',192,32,352,352)])
cover=read('Data/UI/RegionTitle.json')
cover['palette'].update(displayName='Map Transfer',category='Scenes')
def cover_track(name,first,last,initial,final):
    keys=[dict(time=0.0,value=[255,255,255,initial])]
    for n,k,d in frames(main):
        if not (first<n<last and k==26 and u(d,1)==258):continue
        # PlaceObject2 with an identity RGB transform and 10-bit alpha.
        assert d[3:7]==bytes.fromhex('69004010')
        opacity=(int.from_bytes(d[-2:],'big')>>2)&1023
        keys.append(dict(time=(n-first)/26,value=[255,255,255,round(255*opacity/256)]))
    assert len(keys)==last-first
    keys.append(dict(time=(last-first)/26,value=[255,255,255,final]))
    return dict(name=name,target='Cover',duration=(last-first)/26,pivot=[.5,.5],tracks=dict(colour=keys))
cover['animations']=[cover_track('Departure',152,170,0,255),cover_track('Display',132,150,255,0)]
write('Data/UI/RegionTitle.json',cover)
# Frame 150 is the static Flash skin. Leave the map viewport completely open.
hud=[pic('Top','HUD',0,0,570,32,[0,0,570,32]),pic('Left','HUD',0,32,192,352,[0,32,192,352]),pic('Right','HUD',544,32,26,352,[544,32,26,352]),
     pic('Bottom','HUD',0,384,570,76,[0,384,570,76]),stone('PartyEmpty',0,416,570,44),
     text('Floor',368,8,17,white,0.5),text('Status',113,61,15,white,0.5),
     pic('Charge','Charge',86,215,60,3,[0,0,60,3])]
for i,(field,y) in enumerate(zip(['Lv','Health','Attack','Defense','Xp'],[88,111,134,157,180])):
    hud.append(text(field,148,y,16,white,1))
for i,(field,y) in enumerate(zip(['Yellow','Blue','Red','Gold'],[265,297,329,361])):
    hud.append(text(field,148,y,21,white,1))
for i in range(5):
    hud.append(pic('Ki'+str(i+1),'Lamp'+str(i+1),85+i*12,199,12,15,[85,199,12,15]))
hud.extend([hit('MenuButton',32,32,44,44),hit('HelpButton',466,384,104,32)])
hud.append(panel('Princess',4,418,223,43,[pic('PartyArt','Party',0,0,223,43),text('PartyHP',144,2,15,white,1),text('PartyDEF',144,23,15,white,1),hit('TransferButton',0,0,223,43)]))
hud.append(hit('BagButton',448,418,114,40))
asset('Relics',spr(4162))
for i in range(3):hud.append(pic('Relic'+str(i+1),'Relics',237+40*i,421,34,34,[40*i,0,34,34]))
view('PlayerAttrHUD',hud)
layers=[]
for prefix,y in [('Npc',64),('Self',224)]:
    layers.append(skin(prefix,256,y,259,131,[actor(prefix+'Face','hero',12,12),text(prefix+'Name',53,15,16,gold),
        text(prefix+'Body',12,48,14)],'Talk'))
layers += [skin('Tip',147,189,419,35,[text('TipLabel',9,6,15)],'Msg')]
layers.append(skin('VaultNotice',195,310,346,65,[text('VaultMessage',12,10,14),
    pic('VaultContinue','Msg',274,43,65,19,[350,8,65,19])]))
# The exported wop_door frames include the default 0. Cover it with the
# same area of the adjacent stone tile so the actual inventory can be drawn.
layers.append(skin('Door',292,265,195,99,[
    pic('DoorNo','DoorNo',0,0,195,99),
    pic('DoorDigitBG','Door',115,10,13,17,[147,10,13,17]),
    text('DoorCount',116,7,15),hit('DoorUse',0,32,195,33),hit('DoorCancel',0,65,195,34)
], 'Door'))
for k,skinName in [('Blade','Sword'),('Guard','Shield')]:
    items=[pic(k+'Keys',skinName,239,4,81,50,[239,4,81,50]),
        text(k+'Name',12,50,16,gold),text(k+'Need',98,50,14),text(k+'Cost',12,73,14),
        hit(k+'Apply',0,48,238,115),hit(k+'Enter',238,0,85,32),hit(k+'Quit',238,32,85,131)]
    for i in range(5):
        x=12+i*40
        book='i'+str((35 if k=='Blade' else 30)+i)
        items.extend([actor(k+'Icon'+str(i),book,x-2,10),hit(k+'Slot'+str(i),x-4,4,40,44)])
    items += [pic(k+'Cursor','SelectSkill',9,9,35,35),pic(k+'Equipped','Equipped',12,13,10,10)]
    items += [text(k+'Desc'+str(j),12,95+15*j,13) for j in range(4)]
    layers.append(skin(k,210,128,323,163,items))
asset('BagArrow',root/'buttons/DefineButton2_3619/1_up.png')
layers.append(skin('Bag',240,160,259,163,[
    pic('BagArrow','BagArrow',12,45,14,13),pic('BagTarget','SelectSkill',217,13,35,35),
    text('HerbCount',132,41,16,white,1),text('TonicCount',132,74,16,white,1),text('BagEffect',130,103,14,gold,.5),
    hit('BagHerb',4,34,164,32),hit('BagTonic',4,66,164,32),
    hit('BagHero',191,12,66,34),hit('BagPrincess',191,46,66,32),hit('BagBack',191,78,66,32),
    hit('BagQuit',0,124,127,39),hit('BagConfirm',127,124,132,39)],'Bag'))
layers.append(skin('Transfer',240,176,259,131,[
    text('PrincessAmount',42,78,14,green,.5),text('HeroAmount',220,78,14,red,.5),
    text('TransferValue',130,71,14,gold,.5),hit('AddLife',0,32,129,64),hit('LessLife',129,32,130,64),
    hit('TransferQuit',0,96,129,35),hit('TransferConfirm',129,96,130,35)],'Transfer'))
layers.append(panel('FieldEffects',0,0,570,460,[]))
layers.append(skin('Trophy',240,160,259,131,[pic('MedalIcon','Achievement1',103,4,50,50),
    text('Number',9,10,13),text('Count',9,30,12),text('AwardTitle',129,55,16,gold,0.5),
    text('AwardDesc',129,80,13,white,0.5),text('AwardDesc2',129,101,13,white,0.5),
    hit('TrophyClose',0,0,259,38),hit('Previous',0,38,129,93),hit('Next',129,38,130,93)],'Award'))
helpItems=[pic('HelpArt','Command',0,0,352,352)]+[text('HelpLine'+str(i),18,12+i*20,15) for i in range(14)]
for i in range(4):
    x=10+84*i
    helpItems.extend([stone('ShortcutBG'+str(i),x,293,80,30),text('Shortcut'+str(i),x+40,298,14,gold,.5),
                      hit('ShortcutButton'+str(i),x,291,80,33)])
helpItems.extend([hit('HelpClose',0,324,352,28),hit('HelpBody',0,0,352,291)])
layers.append(skin('Help',192,32,352,352,helpItems))
# The two offline h11 layouts share the upper 227 x 259 of the rescue
# panel. Keep the original Flash anchor and omit the social account footer.
asset('BookCursor',root/'buttons/DefineButton2_3829/1_up.png')
book=[stone('BookBacking',2,2,223,255),pic('BookFrame','BookHelp',0,0,227,259,[85,0,227,259]),
      actor('BookFace','h11',32,32),text('BookWelcome',77,31,12),
      text('BookRescue',77,31,10),text('BookLeft',7,134,12)]
for prefix,ys in [('Share',[159,212]),('Rescue',[155,177,198,228])]:
    for i,y in enumerate(ys,1):
        height=48 if prefix=='Share' else 21
        book += [text(prefix+'Option'+str(i),44,y,12),
                 hit(prefix+'Hit'+str(i),4,y+7-height//2,219,height)]
book.append(pic('BookCursor','BookCursor',16,159,13,14))
layers.append(panel('FaceBook',256,48,227,259,book))
# Original h12 artwork at (256,64). Touch and mouse use the entire row.
rim=[204,0,153,255]
guide=[rect('GuideRim',0,0,227,259,rim),stone('GuideStone',3,3,221,253),
       rect('GuideDivider',3,128,221,3,rim),rect('GuideBorder',32,32,35,35,rim),
       stone('GuidePortraitBG',35,35,29,29),actor('GuideFace','h12',33,33),
       pic('CaveLabels','CaveLabels',68,6,128,243),pic('AdviceLabels','AdviceLabels',82,6,117,241),
       text('GuideWelcome',76,33,12),pic('GuideCursor','BookCursor',38,145,13,14)]
for i,(y,end) in enumerate([(131,163),(163,186),(186,208),(208,231),(231,256)],1):
    guide.append(hit('GuideHit'+str(i),3,y,221,end-y))
layers.append(panel('SilverGuide',256,64,227,259,guide))
layers.append(skin('Choice',217,159,302,102,[text('ChoiceText',151,16,16,white,.5),text('Yes',79,58,17,gold,.5),text('No',222,58,17,white,.5),
    pic('ChoiceArrow','BookCursor',43,62,13,14),
    hit('ConfirmYes',0,48,151,54),hit('ConfirmNo',151,48,151,54)]))
battle=[stone('Solo',180,127,88,64),text('BattlePartyHP',183,147,13,white,1),text('BattlePartyDEF',183,169,13,white,1),ui('EnemyArt','CharacterView',34,34,32,32,
        texture='/Game/Assets/Characters/XX2/m32.png',textureRect=[0,0,32,32],size=[32,32],
        characterScale=[1,1],animatable=True,switchInterval=2/26),text('MonsterTitle',12,7,15),
    pic('MonsterEnergy','Charge',47,141,60,5,[0,0,60,3]),pic('HeroEnergy','Charge',318,147,60,2,[0,0,60,3]),
    text('HitLeft',47,72,19,red,.5),text('HitRight',340,72,19,red,.5),text('Actions',105,161,13,gold)]
for i in range(5):battle.append(pic('Fire'+str(i+1),'Lamp1',317+i*12,131,12,14,[85,199,12,14]))
for field,x in [('M',164),('P',211)]:
    for i in range(4):battle.append(text(field+str(i),x,40+i*25,15,white,1 if field=='M' else 0))
# battlewin extends just the two sides and bottom border before showing the
# reward text. The existing strip still omits the manual Enter prompt.
border=[204,0,153,255]
battle.append(panel('Win',0,0,387,229,[
    stone('WinCorner',3,161,96,31),
    rect('WinLeft',0,193,3,32,border),rect('WinRight',384,193,3,32,border),
    rect('WinBottom',0,224,387,3,border),
    panel('WinRewards',0,192,387,37,[
        stone('WinStone',2,0,383,35),
        pic('WinBg','Victory',0,0,387,37,[0,192,387,37]),
        stone('WinTail',315,3,69,30),
        text('GainGold',124,7,16),text('GainXP',258,7,16)]),
]))
# Keep the 195px fight art and allow room for the lower reward strip.
combat=skin('Combat',175,100,387,195,battle,'Fight')
combat['properties']['size'][1]=229
combat['slot']['offsets']['bottom']=229
layers.append(combat)
# Source positions are relative to the battle symbol. Child controls supply the
# animated parts while the backdrop stays at the original pixel scale.
# TrialArt3, TrialArt6 and TrialArt7 come from achievement.py without live objects.
for number,frame in [(1,2),(2,3),(4,1),(5,1),(8,2)]:
    asset('TrialArt'+str(number),spr('gspecial'+str(number),frame))
asset('TrialBrick',root/'images/88.png')
asset('QueueDot',spr('special3smallball'))
asset('RoadSurface',spr(3285))
asset('Rock',spr('special6stone'))
asset('TrialTime',spr(1095))
for n in range(1,4):asset('Bottle'+str(n),spr('special6potion'+str(n)))
# Static states only. Animated clips and timed sounds live in Data/Animations.
for n,bitmap in enumerate((870,853,858,862,866)):asset('Part'+str(n),root/f'images/{bitmap}.png')
for n in range(1,4):asset('KingBall'+str(n),spr(839,n))
asset('Grip',root/'images/3221.png')
asset('BoxOuter',spr(3123))
asset('BoxTarget',spr(3109,10))
asset('SwordGuide',spr('gspecial4',2))
def token(name,i,x,y):
    return pic(name,'Relics',x,y,34,34,[(i-1)*40,0,34,34])
def keys(prefix,xs,y,width,height):
    return [hit(prefix+str(i+1),x-width//2,y,width,height) for i,x in enumerate(xs)]
def window(n,x,y,w,h,source,kids):
    # FFDec leaves unpainted rows or columns between 32px tiles. Align
    # a continuous copy of the original pattern under the affected panels.
    origins={1:(2,1),2:(2,2),3:(2,2),5:(1,2),7:(1,2),8:(2,1)}
    art=[]
    if n in origins:
        dx,dy=origins[n]
        texture='TrialBrick' if n==8 else 'Stone'
        art.append(pic('ArenaBase'+str(n),texture,dx,dy,w-dx-1,h-dy-1,tile=True))
    art.append(pic('Arena'+str(n),'TrialArt'+str(n),0,0,w,h,source))
    return panel('Trial'+str(n),x,y,w,h,art+kids)
def empty(name):
    return pic(name,'Relics',0,0,34,34,[0,0,34,34])
trials=[]
# Sprite 3129: separately sized orange target, opening ring, traced outline,
# contracting blue square and the success animation. All lanes use the same art.
kids=[]
for i,x in enumerate([59,129,199],1):
    for control,file,w in [('Target','BoxTarget',61),('Box','BoxOuter',81)]:
        kids.append(pic(control+str(i),file,x-w//2,52-w//2,w,w))
trials.append(window(1,254,208,259,131,[0,6,259,131],kids+keys('BoxKey',[59,129,199],2,70,127)))
wave=window(2,0,120,227,131,[0,120,227,131],keys('WaveKey',[37,113,189],5,74,121))
wave['name']='WaveArea'
trials.append(panel('Trial2',255,56,227,251,[wave]))
# Clip the rolling queue and its departing sparks to the frame.
pool=[]
for prefix,file,count,w in [('Reserve','QueueDot',8,10),('Ball','KingBall1',5,40),('Leaving','QueueDot',8,10)]:
    pool+=[pic(prefix+str(i+1),file,0,0,w,w) for i in range(count)]
kids=[panel('BallPool',3,3,221,74,pool)]
trials.append(window(3,255,177,227,131,[0,0,227,131],kids+keys('BallKey',[53,113,173],48,60,81)))
# Frame 2 of 3238 places the guide on the right, with five lanes at
# 20-pixel intervals starting at panel.x + 5, relative to the arena origin.
kids=[pic('SwordGuide','SwordGuide',130,155,27,55,[161,235,27,55]),
      panel('Aim',0,17,27,190,[]),
      pic('Grip','Grip',0,0,27,22)]
kids+=[pic('Joined'+str(i),'Part'+str(i),0,0,w,h,[0,0,w,h])
       for i,(w,h) in enumerate([(9,10),(9,10),(9,10),(9,5)],1)]
kids+=[empty('Drop'+str(i)) for i in range(1,6)]
kids+=[token('GripKey'+str(i),i,x-17,222) for i,x in enumerate([23,83,142],1)]
kids+=[hit('Lane'+str(i+1),x,3,w,210) for i,(x,w) in enumerate([(3,27),(30,20),(50,20),(70,20),(90,70)])]
trials.append(window(4,273,178,163,259,[31,80,163,259],kids+keys('SwordKey',[23,83,142],214,42,44)))
kids=[panel('BombField',0,0,291,227,[])]
for i in range(1,9):kids.extend([pic('BombTime'+str(i),'TrialTime',0,0,3,32),
                               text('Fuse'+str(i),0,0,15,[255,102,102,255])])
trials.append(window(5,222,120,291,227,[83,4,291,227],kids+keys('BombKey',[57,145,231],145,86,78)))
# 3300 uses two 137×235 masks at the same offset, one for the moving
# floor, one for the obstacles. Keep the runner behind the shield.
kids=[panel('RoadFloor',55,12,137,235,[pic('RoadScroll','RoadSurface',-12,-269,160,512)]),
      panel('RoadRunner',0,0,248,296,[]),
      panel('RoadTrack',55,12,137,235,[empty('RoadObj'+str(i)) for i in range(1,19)]),
      pic('RoadRim','RoadFrame',43,0,163,259),
      pic('ShieldTime','TrialTime',0,0,3,32),text('RoadHeal',0,0,13,green,.5)]
kids+=[hit('RoadLane'+str(i+1),49+50*i,6,50,241) for i in range(3)]
kids+= [hit('RoadKey1',0,202,43,54),hit('RoadKey2',94,259,60,37),hit('RoadKey3',205,202,43,54)]
trials.append(window(6,244,90,248,296,[0,0,248,296],kids))
trials.append(window(7,11,166,547,131,[0,0,547,131],
    [panel('MageWard',0,0,547,131,[]),panel('MageActors',0,0,547,131,[])]+keys('MagicKey',[405,462,518],80,55,50)))
kids=[panel('GemField',8,3,230,202,[]),panel('GemSlots',0,0,387,259,[])]
trials.append(window(8,175,106,387,259,[3,9,387,259],kids+keys('GemKey',[118,175,232],207,52,50)))
layers.extend(trials)
layers.append(panel('Death',0,0,570,460,[rect('Shade',0,0,570,460,[0,0,0,175]),pic('Over','Dead',210,170,327,149)]))
# The Canvas owns the presentation clock. Stretch its static fill to the
# inside of each trial's frame, including the narrower road viewport.
fill=rect('Tint',0,0,256,128,white)
fill['slot']['anchors']['max']=[1,1]
fill['slot']['offsets'].update(right=0,bottom=0)
flash=panel('Flash',0,0,256,128,[fill])
del flash['slot']
flash['properties']['visible']=False
write('Data/UI/Parts/TowerOverlay/TrialFlash.json',dict(
    type='uiAsset',designSize=dict(width=256,height=128),root=flash,
    palette=dict(exposed=True,displayName='Trial Flash',category='Parts / TowerOverlay'),
    animations=ui_tracks.trial_flash()))
flashes=[]
for trial in trials:
    number=int(trial['name'][5:])
    if number==2:continue
    bounds=trial['slot']['offsets']
    x,y,w,h=bounds['left'],bounds['top'],bounds['right'],bounds['bottom']
    if number==6:
        road=next(k for k in trial['children'] if k['name']=='RoadTrack')['slot']['offsets']
        x,y,w,h=x+road['left'],y+road['top'],road['right'],road['bottom']
    else:
        x,y,w,h=x+(1 if number==3 else 2),y+2,w-(2 if number==3 else 3),h-3
    flashes.append(ui('TrialFlash'+str(number),'Project:Parts/TowerOverlay/TrialFlash',x,y,w,h))
# Native canvas animations draw after their children. Keep damage above them.
battle[7:7]=[panel(name,0,0,387,195,[]) for name in ('Strikes','StatusEffects')]
layers.append(panel('TrialEffects',0,0,570,460,flashes+[panel('TrialStrikes',0,0,570,460,[]),
    text('DamageShadow',0,0,19,[26,8,14,255]),text('TrialDamage',0,0,19,white)]))
# Flash registration points for sword, shield, critical and breath.
for i,(name,code,cx,cy,x,y,w,h) in enumerate([
        ('Critical',3585,370,103,358,82,29,46),('SwordSkill',3596,326,104,310,82,27,46),
        ('Breathe',3602,371,61,356,40,31,42),('ShieldSkill',3591,346,106,337,82,21,46)]):
    for key,frame in [('Action',1),('Ready',3),('OK',5)]:
        if i==2 and key!='Ready':continue
        suffix=key+str(i)
        path=spr(code,frame)
        asset(suffix,path)
        sw,sh=Image.open(path).size
        battle.append(pic(suffix,suffix,cx-sw//2,cy-sh//2,sw,sh))
    battle.append(hit(name,x,y,w,h))
combat['children'][2:]=battle+[hit('Retreat',0,153,100,42)]
layers.append(hit('Continue',0,0,570,460))
# gachievement is independent of the modal panels. Its origin is (368,208).
layers.insert(0,panel('Unlock',0,0,570,460,[
    pic('UnlockFlash','Award/Flash',298,159,140,140),
    pic('UnlockFlare','Award/Flare',298,159,140,140),
    pic('UnlockGlow','Award/Glow',287,235,163,47),
    pic('UnlockHalo','Award/Halo',330,170,77,77),
    panel('UnlockContent',0,0,570,460,[
        pic('UnlockCaption','Award/Caption',341,243,55,14),
        text('UnlockName',368,260,14,[255,102,0,255],.5),
        pic('UnlockBadge','Achievement1',343,183,50,50)]),
    pic('UnlockRing','Award/Ring',298,159,140,140),
    pic('UnlockSpark','Award/Spark',354,208,29,44)]))
view('TowerOverlay',layers,ui_tracks.victory()+ui_tracks.award())
data=(root/'scripts/frame_7/DoAction.as').read_text()
seeds=re.findall(r'seed\[\d+\] = new Array\(([\d, ]+)\)',data)
assert seeds
P('Scripts/Source/XX2/Seeds.lua').write_text('return {\n'+''.join('    {'+r+'},\n' for r in seeds)+'}\n')
