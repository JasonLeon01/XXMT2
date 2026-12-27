-- The view schedules one strike per Flash animation. The two common graphs
-- own the damage rules. Only victory continues the actor's reward branch.
local Engine = require("Engine")
local Core = require("GlobalCore")
local Locale = require("Source.Locale.Core")
local Ability = require("Source.Gameplay.MotaBattleAbility")
local Skills = require("Source.XX2.Skills")
local Catalog = require("Source.XX2.Catalog")
local Actions = require("Source.XX2.Actions")
local Seeds = require("Source.XX2.Seeds")

---@class Source.XX2.Battle
local Battle = {}
local FLASH_FPS = 26
local MONSTER_X, HERO_X, PORTRAIT_Y = 49, 338, 49
local INCREASE = sf.Color.new(0, 204, 255, 255)
local WARNING = sf.Color.new(255, 51, 51, 255)
local PARTY = sf.Color.new(255, 153, 204, 255)

local function restoreSpeed(battle)
    if battle.previousSpeed ~= nil then
        Core.TimeManager.setSpeed(battle.previousSpeed)
        battle.previousSpeed = nil
    end
end

function Battle:fastForward()
    if not DEBUG or self.state ~= "playing" or self.previousSpeed ~= nil then
        return
    end
    self.previousSpeed = Core.TimeManager.getSpeed()
    Core.TimeManager.setSpeed(10)
end

local function round(value)
    return math.floor(value + 0.5)
end
local function button(value)
    return Engine.Input.isAnyJoystickButtonTriggered(value, true)
end

function Battle:init(view, actor)
    local id = actor.ID
    self.view = view
    self.scene = view.model
    self.p = view.model.player
    self.v = self.p.xx
    self.unit = Ability.Stats(id, actor)
    -- Flash compares with the unmodified stats, before hardening, dark
    -- magic, weakness, or the display-only DEF bonus of the eight trials.
    self.initial = {
        M1 = self.unit.atk,
        M2 = self.unit.defense,
        P1 = self.p.attributes.ATK,
        P2 = self.p.attributes.DEF,
    }
    self.id = id
    self.actor = actor
    self.hp = self.unit.hp
    self.atk = self.p.attributes.ATK - (self.v.weakAtk or 0)
    self.def = self.p.attributes.DEF - (self.v.weakDef or 0)
    self.life = self.p.attributes.HP
    local start = Ability.Snapshot(id, self.p, actor)
    local hardened = start.mdf > self.unit.defense
    self.unit.atk, self.unit.defense = id == "m76" and self.unit.atk or start.mat, start.mdf
    self.skillTurn, self.skipHero = 0, false
    self.rules = Catalog.units[id] or {}
    self.partyHP = self.v.princessHP or 0
    self.poison = self.v.poison or false
    self.weak = self.v.weak or false
    self.weakAtk, self.weakDef = self.v.weakAtk or 0, self.v.weakDef or 0
    self.ward = 0
    self.shield = false
    self.freeze = false
    self.turn = 0
    self.total = 0
    self.fatigue = 0
    self.tired = 0
    self.charge = self.v.charge
    self.ki = self.v.ki
    self.seedtimes = self.v.seedtimes
    self.awards = {}
    self.energy = 0
    self.combo = 0
    self.action = 0
    self.cooldown = 6 / 26
    self.state = "playing"
    self.c = view.c
    self.c.Strikes:clearAnims()
    self.c.StatusEffects:clearAnims()
    self.c.TrialStrikes:clearAnims()
    self.c.Win:setVisible(false)
    self.c.ResultCorner:setVisible(false)
    self.c.Retreat:setVisible(true)
    self.c.Solo:setVisible(not self.v.princess)
    view:setText("BattlePartyDEF", self.v.princess and tostring(self.v.princessDef) or "")
    view:setText("MonsterTitle", Locale.ApplyStringLocaleFormat(actor.attributes.name))
    -- The four-column character sheet samples the eight source frames in pairs.
    self.c.EnemyArt:setCharacter(
        actor:getSpriteTexture(), sf.IntRect.new(0, 0, 32, 32), sf.Vector2f.new(1, 1), true, 2 / FLASH_FPS
    )
    for _, target in ipairs({ "HitLeft", "HitRight", "HitParty" }) do
        view:requireAsset(target).root:setVisible(false)
    end
    for _, target in ipairs({ "MonsterHeal", "HeroHeal", "PartyHeal" }) do
        self.c[target]:setVisible(false)
    end
    self:refresh()
    view.view:reflow()
    self:refreshBars()
    if hardened then
        Actions.Play(self.c.StatusEffects, "Battle_gupstat", MONSTER_X, PORTRAIT_Y)
    end
end
local function commandState(controls, index, visible, available, queued)
    controls["Action" .. index]:setVisible(visible and not available and not queued)
    controls["Ready" .. index]:setVisible(visible and available and not queued)
    controls["OK" .. index]:setVisible(visible and queued)
end
function Battle:refreshBars()
    Actions.ChargeBar(self.c.MonsterEnergy, self.energy, self.unit.limit, 5)
    Actions.ChargeBar(self.c.HeroEnergy, self.charge, self.v.maxcharge, 2)
end
local function stat(battle, field, value)
    local delta = value - battle.initial[field]
    local colour = delta > 0 and INCREASE or delta < 0 and sf.Color.Red or sf.Color.White
    battle.view:setText(field, tostring(value))
    battle.c[field]:setColour(colour)
    battle.view:setText(field .. "Delta", delta == 0 and "" or string.format("%+d", delta))
    battle.c[field .. "Delta"]:setColour(colour)
end

function Battle:refresh()
    self.view:setText("BattlePartyHP", self.v.princess and tostring(self.partyHP) or "")
    -- The Flash panel includes the hero's DEF in the displayed special
    -- attack. The trial itself inflicts the enemy's base ATK.
    local attack = self.unit.atk + (self.rules.slime and self.def or 0)
    self.view:setText("M0", tostring(self.hp))
    self.view:setText("M3", tostring(self.tired))
    self.view:setText("P0", tostring(self.life))
    self.view:setText("P3", tostring(self.fatigue))
    stat(self, "M1", attack)
    stat(self, "M2", self.unit.defense)
    stat(self, "P1", self.atk)
    stat(self, "P2", self.def)
    self.c.P0:setColour(self.life <= 200 and WARNING or self.life <= 600 and sf.Color.Yellow or sf.Color.White)
    self.c.P3:setColour(self.fatigue >= self.v.maxtired and WARNING or sf.Color.White)
    self.c.BattlePartyHP:setColour(self.partyHP <= 100 and WARNING or self.partyHP <= 200 and sf.Color.Yellow or PARTY)
    self:refreshBars()
    for i = 1, 5 do
        self.c["Fire" .. i]:setVisible(self.ki >= i)
    end
    local blade = assert(Skills.Blade[self.v.blade or 1])
    local guard = self.v.guard and Skills.Guard[self.v.guard]
    local ready = self.fatigue < self.v.maxtired
    commandState(self.c, 0, true, self.ki > 0 and self.action == 0, self.action == 1)
    commandState(
        self.c, 1, self.v.equipped == true, self.ki >= blade.ki and self.action == 0 and ready, self.action == 2
    )
    commandState(self.c, 3, guard ~= nil, guard ~= nil and self.ki >= guard.ki and ready, self.shield)
    self.c.Ready2:setVisible(self.ki > 0 and self.fatigue > 0)
    self.view:setText(
        "Actions",
        self.action == 1 and Locale.GetContent("XX_CRIT") or self.action == 2 and Locale.GetContent("XX_" .. blade.key
                        .. "_NAME") or self.shield and guard and Locale.GetContent("XX_" .. guard.key .. "_NAME") or ""
    )
end

function Battle:roll(limit)
    local a = self.p.attributes
    local s = self.turn + self.total
        + self.life * 3 + self.atk
        + self.def + self.charge * 3
        + self.v.maxcharge + self.ki
        + (self.combo == 0 and 1 or 0) + self.hp * 3
        + self.unit.atk + self.unit.defense
        + self.energy * 3 + self.unit.limit
        + a.EXP + a.GOLD
        + self.v.addseed + self.seedtimes
        + self.v.kills
    self.seedtimes = (self.seedtimes + 1) % 1000
    return assert(assert(Seeds[s % #Seeds + 1])[s % 100 + 1]) % (limit or 100)
end
function Battle:queueAward(key)
    if not self.v.achievements[key] and not table.contains(self.awards, key) then
        self.awards[#self.awards + 1] = key
    end
end
function Battle:gain(amount)
    if self.id == "m62" then return end -- 死寂光环
    self.charge = self.charge + amount
    while self.charge > self.v.maxcharge do
        if self.ki >= 5 then
            self.charge = self.v.maxcharge
            break
        end
        self.ki = self.ki + 1
        self.charge = self.charge - self.v.maxcharge
    end
    if self.ki==5 and self.charge==self.v.maxcharge then self:queueAward("n35") end
end
function Battle:command(action)
    if self.rules.slime or self.ki<=0 or self.life<=0 or self.state~="playing" then return end
    if action == 4 then
        local guard = self.v.guard and Skills.Guard[self.v.guard]
        if not guard or self.shield or self.ki<guard.ki or self.fatigue>=self.v.maxtired then return end
        self.shield = true
        if self.v.guard == 4 then
            self.ki = self.ki - guard.ki
            self.fatigue = self.fatigue + guard.fatigue
            self.ward = 3
            self.def = self.def + Skills.spiritBoost(self.p)
            Actions.Play(self.c.StatusEffects, "Battle_gupstat", HERO_X, PORTRAIT_Y)
        end
    elseif action == 3 then
        if self.fatigue==0 then return end
        self.ki = self.ki - 1
        self.fatigue = math.max(0, self.fatigue - self.v.regen)
    elseif self.action == 0 and (action == 1 or (self.v.equipped and self.fatigue < self.v.maxtired)) then
        self.action = action
    else
        return
    end
    Actions.Sound("cancel")
    self:refresh()
end
-- Keep party damage and ailments local until the victory strip has completed.
local function spendCharge(battle, amount)
    while battle.charge < amount do
        if battle.ki == 0 then
            battle.charge = 0
            return
        end
        battle.ki = battle.ki - 1
        amount = amount - battle.charge
        battle.charge = battle.v.maxcharge
    end
    battle.charge = battle.charge - amount
end

local function hitPrincess(battle, damage)
    if damage <= 0 or not battle.v.princess then return end
    battle.partyHP = math.max(0, battle.partyHP - damage)
    if battle.v.blessing == 1 then
        battle.hp = math.max(0, battle.hp - round(damage / 2))
        Actions.Play(battle.c.StatusEffects, "Battle_gprin1", 246, 151)
    elseif battle.v.blessing == 2 then
        battle.tired = battle.tired + 5
        Actions.Play(battle.c.StatusEffects, "Battle_gprin3", 246, 151)
    elseif battle.v.blessing == 3 then
        battle:gain(round(damage / 3))
        Actions.Play(battle.c.StatusEffects, "Battle_gprin2", 246, 151)
    end
end

function Battle:counterEffects(damage, critical)
    local rules = self.rules
    if rules.drain and damage > 0 then
        local amount = round(damage / rules.drain)
        self.hp = self.hp + amount
        self.view:showRecovery("MonsterHeal", amount)
    end
    if rules.chance and self:roll() < rules.chance then
        local loss = rules.suppress and 5 or rules.armorBreak or 0
        self.atk = math.max(0, self.atk - (rules.suppress or 0))
        self.def = math.max(0, self.def - loss)
        Actions.Play(self.c.StatusEffects, "Battle_gweak", HERO_X, PORTRAIT_Y)
    end
    if rules.frenzy and self.poison and self:roll() < rules.frenzy then
        self.unit.atk = self.unit.atk + 10
        self.unit.defense = self.unit.defense + 10
        Actions.Play(self.c.StatusEffects, "Battle_gupstat", MONSTER_X, PORTRAIT_Y)
    elseif rules.poison and not self.weak
        and not self.poison and (not rules.area or damage > 0)
        and self:roll() < rules.poison then
        self.poison = true
        Actions.Play(self.c.StatusEffects, "Battle_gpoison", HERO_X, PORTRAIT_Y)
    end
    if rules.weaken and not self.poison and self:roll() < rules.weaken then
        local n = rules.amount or 0
        self.weak = true
        Actions.Play(self.c.StatusEffects, "Battle_gweak", HERO_X, PORTRAIT_Y)
        self.weakAtk = math.min(self.p.attributes.ATK, self.weakAtk + n)
        self.weakDef = math.min(self.p.attributes.DEF, self.weakDef + n)
    end
    if rules.tire and not self.unit.sticky and (self.id ~= "m40" or damage > 0) then
        self.fatigue = self.fatigue + rules.tire
    end
    if self.id=="m39" and damage>0 then self.tired=math.max(0,self.tired-1) end
    if self.id == "m74" then
        spendCharge(self, 40)
        self.energy = math.min(self.unit.limit, self.energy + 30)
    end
    if self.id == "m64" and critical then
        if self.ki > 0 then
            self.ki = self.ki - 1
        else
            self.charge = 0
        end
    end
end

-- Hypnosis uses the hero's own sword and current in-fight attack/defence.
---@param battle Source.XX2.Battle
---@param damage integer
---@return integer, string, boolean
local function hypnotizedHit(battle, damage)
    local slot = battle.v.blade or 1
    local skill = assert(Skills.Blade[slot])
    if battle:roll() < 40 and battle.v.equipped and battle.ki >= skill.ki and battle.action == 0
        and battle.fatigue < battle.v.maxtired then
        battle.action = 2
    end
    if battle.atk <= battle.def then
        return damage, "g3", false
    end
    if battle.action == 2 and battle.ki >= skill.ki then
        local level = battle.p.attributes.LEVEL
        if slot == 1 then
            damage = round(damage * 1.8)
            if damage > level and battle.def > round(level * 1.5) then
                battle.atk = battle.atk + round(level * 1.5)
                battle.def = battle.def - level
            end
        elseif slot == 2 then
            battle.charge = 0
        elseif slot == 3 then
            damage = 100
        elseif slot == 4 then
            damage = round(damage * 1.5)
            battle.fatigue = battle.fatigue + 15
        else
            damage = math.min(battle.life - 1, damage * 5)
            battle.atk = battle.def
        end
        battle.ki = battle.ki - skill.ki
        battle.fatigue = battle.fatigue + skill.fatigue
        battle.action = 0
        return damage, "gsw" .. slot, false
    elseif battle.action == 1 and battle.ki > 0 then
        battle.ki = battle.ki - 1
        battle.action = 0
        battle.fatigue = battle.fatigue + 2
        return damage * 2, "g3", true
    end
    battle:gain(round(battle.def / math.max(1, battle.atk) * 10))
    return damage, "g3", false
end

local function shieldMaster(battle, damage)
    local phase = battle.skillTurn
    battle.skillTurn = (phase + 1) % 3
    local shield = Actions.Play(battle.c.StatusEffects, "Battle_gsh" .. (phase + 1), MONSTER_X, PORTRAIT_Y)
    shield:setScale(sf.Vector2f.new(-1, 1))
    if phase == 0 then
        return round(damage / 2)
    elseif phase == 1 then
        battle.skipHero = true
    else
        local reflected = round(damage / 4)
        battle.life = math.max(0, battle.life - reflected)
        battle:showDamage("HitRight", reflected)
    end
    return damage
end

function Battle:strike()
    local left = self.combo == 0
    local u = self.unit
    local data = Ability.Snapshot(self.id, self.p, self.actor)
    data.mat, data.mdf = self.id == "m76" and self.atk or u.atk, u.defense
    data.atk = self.atk
    data.def = self.def
    local basic = Ability.Evaluate("Forecast", data)
    local damage = left and basic.strike or basic.counter
    local archer = not left and self.rules.archer and self.v.princess
    local partyHit = 0
    if archer then damage=u.atk end
    local fx = left and "g3" or u.fx
    local critical = false
    local hypnotized = not left and self.id == "m76"
    local swordPhase = self.skillTurn
    if not left and self.id == "m84" then
        self.skillTurn = (swordPhase + 1) % 3
    end
    local overload = 0
    local miss = self:roll() < ((left or hypnotized) and self.fatigue or self.tired)
    if miss then
        damage = 0
        fx = "miss"
        if left or hypnotized then
            self.action = 0
        elseif self.energy == u.limit then
            self.energy = 0
        end
    elseif left then
        if self.id == "m79" then self.fatigue = self.fatigue + 10 end
        if self.atk > u.defense then
            if self.ki > 0 and self.action == 2 then
                local lv = self.p.attributes.LEVEL
                local slot = self.v.blade or 1
                local sword = assert(Skills.Blade[slot])
                if slot == 1 then
                    damage = round(damage * 1.5)
                    if damage > lv and self.def > round(lv * 1.5) then
                        self.atk = self.atk + round(lv * 1.5)
                        self.def = self.def - lv
                    end
                    if u.magic then self:queueAward("n32") end
                elseif slot == 2 then
                    damage = round(damage * 1.3)
                    self:gain(round(self.energy / 2))
                    self.energy = 0
                else
                    if slot == 3 then
                        damage = math.min(self.hp - 1, round(damage * .8))
                        local amount = round(damage * .3)
                        self.life = self.life + amount
                        self.view:showRecovery("HeroHeal", amount)
                    elseif slot == 4 then
                        damage = round(damage * 1.8)
                        self.tired = self.tired + 15
                    else
                        if damage*5>=self.hp then self:queueAward("n32") end
                        damage = math.min(self.hp - 1, damage * 5)
                        self.atk = u.defense
                    end
                end
                self.ki = self.ki - sword.ki
                self.fatigue = self.fatigue + sword.fatigue
                fx = "gsw" .. slot
                self.action = 0
            elseif self.ki > 0 and self.action == 1 then
                damage = damage * 2
                self.ki = self.ki - 1
                self.fatigue = self.fatigue + 2
                self.action = 0
                critical = true
            else
                self:gain(round(u.defense / self.atk * 10))
            end
        end
        if self.id == "m83" and damage > 0 then
            damage = shieldMaster(self, damage)
        end
        if fx~="gsw2" then self.energy = math.min(u.limit, self.energy + round(damage / 3)) end
    else
        if hypnotized then
            damage, fx, critical = hypnotizedHit(self, damage)
        elseif self.id == "m84" then
            fx = assert(({ "gsw4", "gsw2", "gsw3" })[swordPhase + 1])
        elseif u.limit > 0 and self.energy == u.limit and damage > 0 then
            critical = true
            damage = round(damage * u.criticalPercent / 100)
            self.energy = 0
            self.tired = self.tired + 1
        else
            self.energy = math.min(
                u.limit, self.energy + round((archer and self.v.princessDef or self.def) / math.max(1, u.atk) * 10)
            )
        end
        local charged = critical
        if self.id == "m85" then overload = damage end
        if archer then
            partyHit = damage
            damage = 0
        elseif self.rules.area and self.v.princess and self:roll() >= self.tired then
            partyHit = math.max(1, u.atk - self.v.princessDef) * (charged and 2 or 1)
        end
        hitPrincess(self, partyHit)
        if not archer and self.shield and self.v.guard then
            local slot = self.v.guard
            local guard = assert(Skills.Guard[slot])
            if slot == 4 then
                self.ward = self.ward - 1
                if self.ward == 0 then
                    self.shield = false
                    self.def = self.def - Skills.spiritBoost(self.p)
                    Actions.Play(self.c.StatusEffects, "Battle_gweak", HERO_X, PORTRAIT_Y)
                end
                fx = "gsh4"
                critical = false
            elseif self.ki >= guard.ki then
                if slot == 3 then
                    local reflected = damage > 0 and round(self.p.attributes.ATK / 10) + round(damage / 2.6) or 0
                    if self.rules.poison then reflected=reflected+25 end
                    if self.rules.amount then
                        u.atk = math.max(0, u.atk - self.rules.amount)
                        u.defense = math.max(0, u.defense - self.rules.amount)
                    end
                    if self.id=="m19" or self.id=="m20" or self.id=="m58" then self:queueAward("n32") end
                    if hypnotized then
                        self.life = math.max(0, self.life - round(damage / 2.6))
                    else
                        self.hp = math.max(0, self.hp - reflected)
                    end
                end
                if slot == 5 then
                    if damage > 0 then
                        local amount = round(damage * 1.5)
                        self.partyHP = self.partyHP + amount
                        self.view:showRecovery("PartyHeal", amount)
                    end
                else
                    damage = math.ceil(damage / (slot == 1 and 2.5 or slot == 2 and 1.5 or 1.3))
                end
                if slot==2 and u.fx=="g4" then self.frozenDrop=true end
                self.shield = false
                self.freeze = slot == 2
                self.ki = self.ki - guard.ki
                self.fatigue = self.fatigue + guard.fatigue
                fx = "gsh" .. slot
                critical = false
            end
        end
        if not self.rules.dark and not hypnotized then self:gain(round(damage/10)) end
        if self.id == "m84" then
            if swordPhase == 0 then
                self.fatigue = self.fatigue + 8
            elseif swordPhase == 1 then
                spendCharge(self, 30)
            else
                local amount = round(damage / 5)
                self.hp = self.hp + amount
                self.view:showRecovery("MonsterHeal", amount)
            end
        end
        if overload > 0 and fx ~= u.fx then
            Actions.Play(self.c.StatusEffects, "Battle_" .. fx, HERO_X, PORTRAIT_Y)
            fx, critical = u.fx, charged
        end
        self:counterEffects(math.floor(damage + partyHit), charged)
    end
    -- Each multi-hit counter is resolved separately, including its own roll.
    local result = Ability.Evaluate("Exchange", {
        life = self.life,
        hp = self.hp,
        hit = left and damage or 0,
        counter = left and 0 or damage,
        hits = 1,
        fatigue = self.fatigue,
        sticky = u.sticky and 1 or 0,
    })
    self.hp = result.left
    self.life = result.lifeAfter
    self.fatigue = result.fatigueAfter
    if u.sticky and not left and not miss and damage==0 then self.fatigue=self.fatigue+1 end
    if self.fatigue>80 then self:queueAward("n33") end
    if left and self.freeze then
        self.combo = 0
        self.freeze = false
    elseif left and self.id == "m57" then
        self.combo = self:roll(3) + 2
    elseif left and self.id == "m56" then
        -- Original getTimes() calls srand(2) + 1.
        self.combo = self:roll() % 2 + 1
    else
        self.combo = left and u.hits or (self.combo - 1)
    end
    if self.combo == 0 and self.skipHero then
        self.skipHero = false
        self.combo = u.hits
    end
    self.total = self.total + damage
    self.turn = self.turn + 1
    if damage==0 and partyHit==0 and not miss then fx="gcanthit" end
    self:animate(fx, left, critical, archer and partyHit or damage)
    local effect = assert(self.fx)
    if overload > 0 and self.v.princess then
        local times = {}
        for i = 1, 3 do
            times[i] = Actions.Tag(effect.animation, "bounce" .. i)
        end
        effect.ricochet = { damage = overload, next = 1, times = times }
    elseif self.id == "m84" and not left and fx:match("^gsw") then
        effect.animation:setScale(sf.Vector2f.new(-1, 1))
    end
    self:refresh()
end
function Battle:animate(name, left, critical, damage)
    local party = not left and self.rules.archer and self.v.princess
    local origin = self.trial and self.c.Combat:getPosition()
    local x = (left and MONSTER_X or party and 246 or HERO_X) + (origin and origin.x or 0)
    local y = (party and 151 or PORTRAIT_Y) + (origin and origin.y or 0)
    local clip = "Battle_" .. name .. (critical and name ~= "gcanthit" and "Critical" or "")
    self:playStrike(clip, x, y, left, damage, party)
end

function Battle:showDamage(target, amount)
    if amount <= 0 then return end
    local number = self.view:requireAsset(target)
    local value = (self.trial and "-" or "") .. tostring(math.floor(amount))
    number.root:setVisible(true)
    for i = 1, 6 do
        local digit = "Digit" .. i
        number.instance:setText(digit, value:sub(i, i == 6 and -1 or i))
        if i <= #value then
            number:playAnimation(
                "Hit", digit,
                i == 1
                    and function ()
                        number.root:setVisible(false)
                    end or nil
            )
        end
    end
end

function Battle:playStrike(clip, x, y, left, damage, party)
    local canvas = self.trial and self.c.TrialStrikes or self.c.Strikes
    if self.fx then
        canvas:clearAnims()
    end
    local anim = Actions.Play(canvas, clip, x, y)
    local duration = anim:getVisualDuration()
    self.fx = { animation = anim, canvas = canvas, duration = duration, time = 0 }
    self.cooldown = (math.floor(duration * FLASH_FPS + .5) + 2) / FLASH_FPS
    self:showDamage(left and "HitLeft" or party and "HitParty" or "HitRight", damage)
end
-- Use native time tags for the follow-up hits. One slow frame, or the Debug
-- speed key, may cross multiple contacts; consume each contact exactly once.
local function advanceRicochet(battle, fx)
    local chain = fx.ricochet
    while chain and chain.next <= 3 and fx.time >= chain.times[chain.next] do
        if battle.life <= 0 or battle.partyHP <= 0 or battle.hp <= 0 then
            fx.ricochet = nil
            break
        end
        chain.damage = round(chain.damage * .8)
        local party = chain.next ~= 2
        if party then
            hitPrincess(battle, chain.damage)
        else
            battle.life = math.max(0, battle.life - chain.damage)
        end
        chain.next = chain.next + 1
        battle:showDamage(party and "HitParty" or "HitRight", chain.damage)
        battle:refresh()
    end
end

function Battle:tick(dt)
    if self.state~="playing" then return end
    self.cooldown = self.cooldown - dt
    local fx = self.fx
    if fx then
        fx.time = fx.time + dt
        if fx.ricochet then advanceRicochet(self, fx) end
        if fx.time + 1e-6 >= fx.duration then
            fx.canvas:clearAnims()
            self.fx = nil
        end
    end
    if self.trial then
        self.trial:tick(dt)
        if self.fx or self.life>0 and self.hp>0 then return end
        self.trial:finish()
        self.cooldown = 0
        if self.hp <= 0 and self.trial.bonus > 0 then
            local kind = self.trial.kind
            if kind <= 4 then
                self:queueAward("g5")
            elseif self.v.silver and self.v.silver.standalone then
                self:queueAward(assert(({ "b3", "b4", "b1", "b2" })[kind - 4]))
            end
        end
    end
    if self.cooldown > 0 then return end
    local defeated = self.life <= 0 or (self.v.princess and self.partyHP <= 0)
    if defeated or self.hp <= 0 then
        restoreSpeed(self)
        self.c.Retreat:setVisible(false)
        self.c.ResultCorner:setVisible(true)
    end
    if defeated then
        self.c.StatusEffects:clearAnims()
        self.state = "death"
        self.view:display("Death")
    elseif self.hp <= 0 then
        self.state = "win"
        self.c.Win:setVisible(true)
        self.view:setText("GainGold", tostring(self.actor.attributes.GOLD))
        self.view:setText("GainXP", tostring(self.actor.attributes.EXP))
        self.view.view:reflowControl("WinRewards", self.c.WinRewards:getSize())
        Actions.Sound("victory")
        self.view:playAnimation("Victory", "WinLeft")
        self.view:playAnimation("Victory", "WinRight")
        self.view:playAnimation("Victory", "WinBottom")
        self.view:playAnimation("Victory", "WinRewards", function ()
            if self.view.fight == self then self:finish(true) end
        end)
    elseif self.rules.slime and self.combo > 0 then
        -- battlewin frames 7–10 run the normal hero strike first. The
        -- monster's action opens its trial after that animation finishes.
        self.trial = require("Source.XX2.Silver").Begin(self)
    else
        self:strike()
    end
end
function Battle:finish(won)
    if self.state=="done" then return end
    if won and self.state ~= "win" then return end
    restoreSpeed(self)
    self.c.StatusEffects:clearAnims()
    self.state = "done"
    if self.trial then self.trial:finish() end
    if self.fx then
        self.fx.canvas:clearAnims()
        self.fx = nil
    end
    if won then
        if self.trial then self.v.bonus=(self.v.bonus or 0)+self.trial.bonus end
        self.p:setAttr("HP", self.life)
        if self.frozenDrop then self.v.frozenDrop=self.actor:getMapTag() end
        self.v.seedtimes = self.seedtimes
        if self.v.princess then self.v.princessHP=self.partyHP end
        self.v.weak, self.v.poison = self.weak, self.poison
        self.v.weakAtk, self.v.weakDef = self.weakAtk, self.weakDef
        for _, key in ipairs(self.awards) do
            self.view:award(key)
        end
        self.v.ki = self.ki
        self.v.charge = self.charge
        if self.life<200 or (self.v.princess and self.partyHP<50) then self.view:award("g2") end
    end
    self.view.fight = nil
    self.view:finish(won)
    self.scene._playerHUD:refresh()
end
function Battle:input(ok, cancel, command)
    if self.state ~= "playing" then return end
    if self.life > 0 and self.hp > 0 then
        if cancel or command == "Retreat" then
            self:finish(false)
        elseif self.trial then
            self.trial:input(ok)
        elseif button(Engine.JoystickButton.getX()) or command == "Critical" then
            self:command(1)
        elseif button(Engine.JoystickButton.getY()) or command == "SwordSkill" then
            self:command(2)
        elseif button(Engine.JoystickButton.getLB()) or command == "ShieldSkill" then
            self:command(4)
        elseif button(Engine.JoystickButton.getRB()) or command == "Breathe" then
            self:command(3)
        end
    end
end
return class(Battle)
