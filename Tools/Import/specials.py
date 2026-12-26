"""Translate Flash special/effect pairs into the MOTA handbook's Special IDs."""
import json
import shutil
from pathlib import Path


# Template names and icons stay in Special.json. XXMT2 settles these effects
# during an exchange or in the defeat graph, not as stacking post-battle states.
DESCRIPTIONS = {
    'S_POISONING_DESC': '被击中后，勇者有一定机会中毒。',
    'S_WEAKEN_DESC': '被击中后，勇者有一定机会陷入衰弱状态。',
    'S_HARD_DESC': '它的防御力至少和勇者的攻击力一样高。',
    'S_COMPETE_DESC': '勇者攻击力高过它原来的防御时，它会复制勇者的攻击力。',
    'S_MAGIC_DESC': '攻击无视勇者的防御力。',
    'S_MULTIHIT_DESC': '每回合连续攻击{value}次。',
    'S_REBORN_DESC': '死后借四周的邪恶能量重生，并获得新的特殊能力。',
    'S_VAMPIRE_DESC': '把本次攻击总伤害的{value}化为自己的体力。',
    'S_FIXDMG_DESC': '每次攻击附带{value}点固定伤害。',
}

# Only the part not already described by another Special belongs here.
# The optional image number is the unmodified bitmap in the supplied SWF.
EXTRA = {
    'FireBody': ('炎之身体', '死后会在原地留下熔岩。', 2112),
    'StickyFist': ('黏液拳', '被击中后，勇者的疲劳度会上升。', None),
    'MercuryFist': ('水银拳', '被击中后，勇者会感到很疲倦。', None),
    'KillingSword': ('必杀剑', '会心一击的伤害是平常的2.5倍。', None),
    'DarkMagic': ('暗魔法', '勇者的防御力若不高于它的攻击力，威力就会变成三倍。\n受到这种攻击不会增加气息。', 1395),
    'TimingBattle': ('特殊战斗', '勇者出手后，轮到它攻击时便会进入特殊战斗。', None),
    'AreaAttack': ('全体攻击', '攻击勇者时，同行的公主也会受到攻击。', 1332),
    'WindMagic': ('风秘术', '攻击造成伤害时，会消除自身的一点疲劳。', None),
    'Thunder': ('雷击', '勇者受到伤害时，会因麻痹而感到疲劳。', None),
    'FrostBody': ('极寒身体', '死后会把四周的地面冻成冰块。', 1367),
    'Snipe': ('狙击', '公主同行时，只会攻击公主。', 1922),
    'WildFist': ('狂暴之拳', '每回合随机攻击1至2次。击中后会使勇者疲劳。', None),
    'BerserkFist': ('狂战士之拳', '每回合随机攻击2至4次。被击中后，勇者会感到很疲倦。', None),
    'EvilEye': ('邪眼', '它还在这个房间时，勇者不能使用黄金色羽根和快捷商店。', None),
    'Silence': ('死寂光环', '战斗中，勇者的气息不会增加。', 2671),
    'DestructionSword': ('天地破坏剑', '会心一击的威力十分惊人！', None),
    'SpiritStrike': ('神气合一', '被它的会心一击击中时，勇者的气息会减去一格。', None),
    'BlazingBody': ('烈焰身体', '死后会使四周的地面变成一片熔岩。', 1228),
    'IceBody': ('寒冰身体', '死后会在原地结成冰块，挡住去路。', None),
    'GoldenBody': ('黄金身体', '它全身都是黄金，打倒它就有很多钱啦！', None),
    'Suppress': ('压制', '攻击时有机会降低勇者的攻击力和防御力，直到战斗结束。', None),
    'ArmorBreak': ('破甲刃', '攻击时有机会降低勇者的防御力，直到战斗结束。', None),
    'BreathDrain': ('鬼吹灯', '攻击时会吸走勇者的气息，增加自己的气息。', 3563),
    'Hypnosis': ('催眠', '令勇者举起手中的剑，攻击自己。', None),
    'DeathBreath': ('死气', '勇者每次击中它，都会感到十分疲劳。', None),
    'Frenzy': ('猛毒', '勇者中毒时，它每次攻击都有机会提升自身的攻防。', None),
    'ShieldMaster': ('盾大师', '轮流使出三种防御术。\n镜膜盾使所受伤害减半。\n结晶盾使勇者下一回合不能行动。\n反射盾把伤害的四分之一反射给勇者。', 3586),
    'SwordMaster': ('剑大师', '轮流使出三种剑技。\n天灵使勇者感到疲劳。\n流石减少勇者的气息。\n深红把伤害的五分之一化为自己的体力。', 3592),
    'Overload': ('超负荷魔力', '魔力冲击先击中勇者，再在公主和勇者之间弹跳三次。\n每弹跳一次，伤害减少20%。', None),
}

# These effects are specific to a monster's strike, skill cycle or defeat graph.
BY_MONSTER = {
    'm8': ('FireBody',), 'm14': ('StickyFist',), 'm15': ('MercuryFist',),
    'm20': ('Hard',), 'm39': ('WindMagic',), 'm40': ('Thunder',),
    'm47': ('FrostBody',), 'm56': ('WildFist',), 'm57': ('BerserkFist',),
    'm58': ('EvilEye', 'Hard', 'Compete'), 'm59': ('EvilEye',),
    'm62': ('Silence',), 'm63': ('DestructionSword',), 'm64': ('SpiritStrike',),
    'm69': ('BlazingBody',), 'm70': ('IceBody',), 'm71': ('GoldenBody',),
    'm74': ('BreathDrain',), 'm76': ('Hypnosis',), 'm79': ('DeathBreath',),
    'm83': ('ShieldMaster',), 'm84': ('SwordMaster',), 'm85': ('Overload',),
}

BY_RULE = {
    'poison': 'Poisoning', 'weaken': 'Weaken', 'area': 'AreaAttack',
    'archer': 'Snipe', 'dark': 'DarkMagic', 'slime': 'TimingBattle',
    'suppress': 'Suppress', 'armorBreak': 'ArmorBreak', 'frenzy': 'Frenzy',
}


def member_id(key):
    # MOTA lists IDs in order. Keep the reusable effects before XXMT2's additions.
    return 'XX2' + key if key in EXTRA else key


def for_enemy(code, source, info, rules):
    result = {}
    if info['magic']:
        result['Magic'] = True
    if info['hits'] > 1:
        result['MultiHit'] = info['hits']
    for rule, key in BY_RULE.items():
        if rule in rules:
            result[key] = True
    if '必杀剑' in source.get('special', ''):
        result['KillingSword'] = True
    if '不死' in source.get('special', ''):
        result['Reborn'] = 'Data.Blueprints.XX2.Enemies.BP_' + json.loads(source['changeme'])
    if 'drain' in rules:
        # Only the blood swordsman and blood messenger disclose the fraction.
        result['Vampire'] = '{XX_SPEC_Half}' if '一半' in source['effect'] else '{XX_SPEC_Part}'
    if code == 'm75':
        result['FixDmg'] = 100
    for key in BY_MONSTER.get(code, ()):
        result[key] = True
    if source.get('special') and source.get('effect') and not result:
        raise ValueError(f"Missing handbook entry for {code}: {source['special']}")
    return {member_id(key): value for key, value in result.items()}


def define(catalog, loc, root):
    loc('XX_SPEC_Part', '一部分')
    loc('XX_SPEC_Half', '一半')
    for key, (name, description, bitmap) in EXTRA.items():
        token = 'XX_SPEC_' + key
        path = Path('Assets/Icons/Specials') / (key + '.png')
        if bitmap:
            shutil.copyfile(root / 'images' / f'{bitmap}.png', path)
        # The two shared XXMT1 icons are kept in this project alongside MOTA's.
        icon = '/Game/' + path.as_posix() if bitmap or key in ('KillingSword', 'TimingBattle') else ''
        catalog['members'][member_id(key)] = dict(name=loc(token, name), desc=loc(token + '_DESC', description), icon=icon)
