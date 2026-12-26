"""Persistent XXMT2 items. The original flag names are used only when loading older saves."""
from pathlib import Path
import shutil

# legacy field, Ludork ID, icon/symbol, inventory name, description
HELD = [
    ('door', 'TowerDoorSpell', 'DoorSpell', '随意门', '面向可变化的墙壁使用。确认后消耗一个，露出墙后的通路、门或道具。'),
    ('bag', 'AdventureBag', 'AdventureBag', '冒险袋', '存放两种草药精华。打开后可选择让勇者或公主使用。'),
    ('converter', 'LifeConverter', 'i17', '能量转换器', '把勇者的一部分体力转给公主。'),
    ('pickaxe', 'TowerPickaxe', 'i13', '锄头', '带到宝石法阵上，可以锻造成宝石锄头。'),
    ('gemPickaxe', 'TowerGemPickaxe', 'i14', '宝石锄头', '镶嵌宝石的锄头。靠近魔龙时会发生变化。'),
    ('eternalIce', 'TowerIceCharm', 'i15', '永恒冰结晶', '踏上熔岩时只损失 10 点体力，并清除该格熔岩。'),
    ('swordCharm', 'SwordCharm', 'i16', '强剑之首饰', '在白银系战斗中，成功命中一次即可击败敌人。'),
    ('relic20', 'HolyProtection', 'i20', '圣神之加护', '三相之力之一。集齐三件神器后可挑战白银系怪物。'),
    ('relic21', 'MagicSource', 'i21', '魔力之源', '三相之力之一。集齐三件神器后可挑战白银系怪物。'),
    ('relic22', 'FairySong', 'i22', '妖精之歌颂', '三相之力之一。集齐三件神器后可挑战白银系怪物。'),
    ('wings', 'WindWings', 'i23', '风之翼', '交给识别老人查看，准备好后可飞离魔塔。'),
    ('orb1', 'FireOrb', 'i25', '火神之水晶球', '请识别老人鉴定，让水晶球与公主的头饰产生共鸣。'),
    ('orb2', 'SeaOrb', 'i26', '海王之水晶球', '请识别老人鉴定，让水晶球与公主的头饰产生共鸣。'),
    ('orb3', 'TreeOrb', 'i27', '树精之水晶球', '请识别老人鉴定，让水晶球与公主的头饰产生共鸣。'),
    ('iceBlock', 'MagicIce', 'i40', '魔法冰块', '靠近泉水时会被吸收，使水面冻结。'),
    ('silverCoin', 'SlimeSilverCoin', 'i43', '史莱姆银币', None),
    ('goldCoin', 'SlimeGoldCoin', 'i44', '史莱姆金币', None),
    ('silverBar', 'SlimeSilverBar', 'i45', '史莱姆纯银块', None),
    ('goldBar', 'SlimeGoldBar', 'i46', '史莱姆纯金块', None),
    ('rainbowCoin', 'RainbowCoin', 'i48', '幻之史莱姆虹币', '白银一族的至宝，完成白银挑战的纪念。'),
]
# Slot order matches the source sword and shield panels.
BOOKS = {
    'Guard': [('shield','Mirror','镜膜盾'), ('crystal','Crystal','结晶盾'), ('reflect','Reflect','反射盾'),
              ('spirit','Spirit','精灵罩'), ('sage','Sage','贤者结界')],
    'Blade': [('book','Basic','凡骨'), ('drain','Stream','流石'), ('crimson','Crimson','深红'),
              ('heaven','Heaven','天灵'), ('royal','Royal','皇者')],
}
TOOLS = {'door':('Door',0), 'bag':('Bag',0), 'converter':('Transfer',0)}
STACKS = {'door','silverCoin','goldCoin','silverBar','goldBar'}
for panel, entries in BOOKS.items():
    kind, first, suffix = ('剑技',35,'剑技书') if panel=='Blade' else ('防御术',30,'魔法书')
    for slot, (flag, name, label) in enumerate(entries,1):
        HELD.append((flag, name+'Book', 'i'+str(first+slot-1), label+'之'+suffix,
                     '打开'+kind+'面板，查看或装备「'+label+'」。'))
        TOOLS[flag] = (panel,slot)
LEGACY = {flag:item for flag,item,*_ in HELD}
BY_CODE = {code:item for flag,item,code,*_ in HELD if flag not in ('door','bag','converter')}


def define(items, loc, spr, token_hp, make_graph):
    dest = Path('Assets/Icons/XX2')
    dest.mkdir(parents=True,exist_ok=True)
    # The door uses the closed frame; the rainbow coin has an animated map strip.
    # AdventureBag.png is icon 12 in the supplied H5Mota icons sheet.
    shutil.copyfile(spr('d1'),dest/'DoorSpell.png')
    shutil.copyfile(spr('i48'),dest/'RainbowCoin.png')
    # Keep the MOTA handbook and teleporter abilities, with XXMT2 names.
    for item,name,desc in [
        ('EnemyBook','心镜','打开怪物手册，选中怪物再确认可查看详细分析。'),
        ('Teleport','黄金色羽根','打开楼层传送器，前往走过的传送点。'),
    ]:
        items['members'][item].update(name=loc('XX_ITEM_'+item+'_Name',name),
                                     desc=loc('XX_ITEM_'+item+'_Desc',desc))
    for flag,item,code,name,desc in HELD:
        if code == 'i48':code='RainbowCoin'
        if item in token_hp:
            desc=f'可在魔塔 5 层的钱币商人处兑换 {token_hp[item]} 点体力。'
            loc('XX_PAY_'+item,name.removeprefix('史莱姆')+'（余%d）体力+%d')
        folder='Characters' if code.startswith('i') else 'Icons'
        row=dict(name=loc('XX_ITEM_'+item+'_Name',name),desc=loc('XX_ITEM_'+item+'_Desc',desc),
                 usable=flag in TOOLS,cost=flag in STACKS,price=0,icon=f'/Game/Assets/{folder}/XX2/{code}.png')
        if flag in TOOLS:row['_graph']=make_graph(item,*TOOLS[flag])
        items['members'][item]=row
