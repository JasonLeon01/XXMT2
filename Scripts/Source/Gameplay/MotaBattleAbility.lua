local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local Blueprint = require("Global.Blueprint")
local BattleCode = require("Enums.BattleResultCode")
local CriticalCode = require("Enums.CriticalResultCode")
local Catalog = require("Source.XX2.Catalog")
local SourceData = require("Source.Data")

local Ability = GlobalCore.GameplayAbility
local Result = GlobalCore.GameplayAbilityResult
---@class Source.Gameplay.MotaBattleAbility: GlobalCore.GameplayAbility
local MotaBattleAbility = {
    id = "Ability.Combat.MotaBattle",
}
---@type table<string, function>
local graphs = {}
function MotaBattleAbility:init()
    Ability.init(self, {})
    self.id = MotaBattleAbility.id
end
function MotaBattleAbility.Evaluate(name, input)
    local fn = graphs[name]
    if not fn then
        fn = Data.GetCommonFunction("XX2" .. name)
        graphs[name] = fn
    end
    local event = GlobalCore.GameplayEventData.new(nil, nil, "XX2." .. name, input)
    Blueprint.Member(fn, name, event)
    return event.payload
end
function MotaBattleAbility.Stats(unit, actor)
    local a = actor and actor.attributes or SourceData.GetGeneralEnemyData(unit)
    return {
        hp = a.MAXHP,
        atk = a.ATK,
        defense = a.DEF,
        hits = a.special.MultiHit or 1,
        magic = a.special.Magic == true,
        limit = a.chargeLimit,
        fx = a.strikeEffect,
        sticky = a.stickyHit,
        criticalPercent = a.criticalPercent,
    }
end
function MotaBattleAbility.Snapshot(unit, player, actor)
    local stats = MotaBattleAbility.Stats(unit, actor)
    local v = player.xx or {}
    local defense = player.attributes.DEF - (v.weakDef or 0)
    local rules = Catalog.units[unit] or {}
    local dark = rules.dark and stats.atk >= defense
    local atk = player.attributes.ATK - (v.weakAtk or 0)
    local hard = unit == "m58" and atk > stats.defense
    return {
        hp = stats.hp,
        mat = (hard or unit == "m76") and atk or dark and stats.atk * 3 or stats.atk,
        mdf = hard and atk or unit == "m20" and math.max(atk, stats.defense) or stats.defense,
        hits = rules.archer and v.princess and 0 or unit == "m57" and 3 or stats.hits,
        fixed = unit == "m75" and 100 or 0,
        magic = stats.magic and 1 or 0,
        atk = atk,
        def = defense,
        pierce = v.criatk or 10,
        guard = unit == "m76" and (v.criatk or 10) or (v.cridef or 40),
    }
end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
local function forecast(enemy, player)
    local s = MotaBattleAbility.Evaluate("Forecast", MotaBattleAbility.Snapshot(enemy.ID, player, enemy))
    local rules = Catalog.units[enemy.ID] or {}
    ---@type number
    local partyLoss = 0
    if player.xx.princess then
        if rules.archer then
            partyLoss = s.rounds * s.mat
        elseif enemy.ID == "m85" then
            local first = math.floor(s.counter * .8 + .5)
            local second = math.floor(first * .8 + .5)
            partyLoss = s.rounds * (first + math.floor(second * .8 + .5))
            s.loss = s.loss + s.rounds * second
        elseif rules.area then
            partyLoss = s.rounds * math.max(1, s.mat - player.xx.princessDef)
        end
    end
    -- Slime trials use timing and combinations. More ATK cannot shorten them.
    local critical = (rules.slime or s.critical == 0) and Result.Success(CriticalCode.NOT_NEEDED)
        or Result.Success(CriticalCode.VALUE, { value = s.critical })
    return s, partyLoss, assert(critical)
end

function MotaBattleAbility.PreviewDamage(enemy, player)
    local s, _, critical = forecast(enemy, player)
    return s.strike > 0 and s.loss or nil, critical
end

---@diagnostic disable-next-line: unused, engine calls this method on an ability instance
function MotaBattleAbility:calculate(abilitySystem, eventData)
    local enemy = abilitySystem:getOwner()
    local player = assert(eventData.target)
    local s, partyLoss, critical = forecast(enemy, player)
    local lethal = s.loss >= player.attributes.HP or (partyLoss > 0 and partyLoss >= player.xx.princessHP)
    local code = s.strike == 0 and BattleCode.CANNOT_DAMAGE
        or (lethal and BattleCode.LETHAL_COUNTER_DAMAGE or BattleCode.WIN)
    return assert(Result.Success(code, {
            damage = s.strike > 0 and s.loss or nil,
            critical = critical,
            handbookDefense = s.mdf,
            playerAttack = { attackerATK = s.atk, defenderDEF = s.mdf, hitCount = 1 },
            enemyAttack = { attackerATK = s.mat, defenderDEF = s.def, hitCount = s.hits },
        }))
end
function MotaBattleAbility:activate(abilitySystem, eventData)
    return self:calculate(abilitySystem, eventData)
end
function MotaBattleAbility.CalculateCriticalValue(enemy, player)
    local _, critical = MotaBattleAbility.PreviewDamage(enemy, player)
    return critical
end
function MotaBattleAbility.CalculateDamagePerRound(attacker, defender)
    if attacker.xx then
        ---@cast attacker Source.MapActors.Player.Player
        ---@cast defender Source.MapActors.Enemy
        local input = MotaBattleAbility.Snapshot(defender.ID, attacker, defender)
        return MotaBattleAbility.Evaluate("Forecast", input).strike
    end
    ---@cast attacker Source.MapActors.Enemy
    ---@cast defender Source.MapActors.Player.Player
    local input = MotaBattleAbility.Snapshot(attacker.ID, defender, attacker)
    return MotaBattleAbility.Evaluate("Forecast", input).counter
end
return class(MotaBattleAbility, Ability)
