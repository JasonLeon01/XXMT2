local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local Blueprint = require("Global.Blueprint")
local BattleCode = require("Enums.BattleResultCode")
local CriticalCode = require("Enums.CriticalResultCode")
local Catalog = require("Source.XX2.Catalog")

local Ability = GlobalCore.GameplayAbility
local Result = GlobalCore.GameplayAbilityResult
local MotaBattleAbility = {id="Ability.Combat.MotaBattle"}
local graphs={}
function MotaBattleAbility:init()
    Ability.init(self,{})
    self.id=MotaBattleAbility.id
end
function MotaBattleAbility.Evaluate(name,input)
    local fn=graphs[name]
    if not fn then
        fn=Data.GetCommonFunction("XX2"..name)
        graphs[name]=fn
    end
    local event=GlobalCore.GameplayEventData.new(nil,nil,"XX2."..name,input)
    Blueprint.Member(fn,name,event)
    return event.payload
end
function MotaBattleAbility.Stats(unit,actor)
    local a=actor and actor.attributes or SourceData.GetGeneralEnemyData(unit)
    return {hp=a.MAXHP,atk=a.ATK,defense=a.DEF,hits=a.special.MultiHit or 1,magic=a.special.Magic==true,
        limit=a.chargeLimit,fx=a.strikeEffect,sticky=a.stickyHit,criticalPercent=a.criticalPercent}
end
function MotaBattleAbility.Snapshot(unit,player,actor)
    local stats=MotaBattleAbility.Stats(unit,actor)
    local v=player.xx or {}
    return {hp=stats.hp,mat=stats.atk,mdf=stats.defense,hits=stats.hits,magic=stats.magic and 1 or 0,
        atk=player.attributes.ATK-(v.weakAtk or 0),def=player.attributes.DEF-(v.weakDef or 0),
        pierce=v.criatk or 10,guard=v.cridef or 40}
end
function MotaBattleAbility:calculate(abilitySystem,eventData)
    local enemy=abilitySystem:getOwner()
    local player=assert(eventData.target)
    local s=MotaBattleAbility.Evaluate("Forecast",MotaBattleAbility.Snapshot(enemy.ID,player,enemy))
    local code=s.strike==0 and BattleCode.CANNOT_DAMAGE or
        (s.loss>=player.attributes.HP and BattleCode.LETHAL_COUNTER_DAMAGE or BattleCode.WIN)
    local critical=s.critical==0 and Result.Success(CriticalCode.NOT_NEEDED)
        or Result.Success(CriticalCode.VALUE,{value=s.critical})
    return assert(Result.Success(code,{damage=s.strike>0 and s.loss or nil,critical=critical,
        handbookDefense=s.mdf,playerAttack={attackerATK=s.atk,defenderDEF=s.mdf,hitCount=1},
        enemyAttack={attackerATK=s.mat,defenderDEF=s.def,hitCount=s.hits}}))
end
function MotaBattleAbility:activate(abilitySystem,eventData)
    return self:calculate(abilitySystem,eventData)
end
function MotaBattleAbility.CalculateCriticalValue(enemy,player)
    local a=MotaBattleAbility.new()
    return a:calculate(enemy:getAbilitySystemComponent(),GlobalCore.GameplayEventData.new(nil,player)).data.critical
end
function MotaBattleAbility.CalculateDamagePerRound(attacker,defender)
    return math.max(1,attacker.attributes.ATK-defender.attributes.DEF)
end
return class(MotaBattleAbility,Ability)
