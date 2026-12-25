-- The view schedules one strike per Flash animation. The two common graphs
-- own the damage rules. Only victory continues the actor's reward branch.
local Engine = require("Engine")
local Core = require("GlobalCore")
local Locale = require("Source.Locale.Core")
local Ability = require("Source.Gameplay.MotaBattleAbility")
local Skills = require("Source.XX2.Skills")
local Catalog = require("Source.XX2.Catalog")
local Effects = require("Source.XX2.Effects")
local Actions = require("Source.XX2.Actions")
local Seeds = require("Source.XX2.Seeds")

---@class Source.XX2.Battle
local Battle = {}
local REWARD_HOLD_SECONDS = 0.3
local FLASH_FPS = 26

---@param effect Source.XX2.StrikeEffect
---@param frame  integer
local function showFrame(effect, frame)
    local cfg = effect.config
    for i = effect.frame + 1, frame do
        local sound = cfg.sounds[tostring(i)]
        if sound then Actions.Sound(sound) end
    end
    local i = frame - 1
    effect.sprite:setTextureRect(sf.IntRect.new(i % cfg.cols * cfg.w, i // cfg.cols * cfg.h, cfg.w, cfg.h))
    effect.frame = frame
end
local function round(value)
    return math.floor(value + 0.5)
end
local function pressed(key)
    return Engine.Input.getKeyPressed(key, true)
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
    self.id = id
    self.actor = actor
    self.hp = self.unit.hp
    self.atk = self.p.attributes.ATK - (self.v.weakAtk or 0)
    self.def = self.p.attributes.DEF - (self.v.weakDef or 0)
    self.life = self.p.attributes.HP
    local start = Ability.Snapshot(id, self.p, actor)
    self.unit.atk, self.unit.defense = start.mat, start.mdf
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
    for name in pairs(Effects) do
        self.c["Fx" .. name]:setVisible(false)
    end
    self.c.Win:setVisible(false)
    self.c.Solo:setVisible(not self.v.princess)
    view:setText("BattlePartyDEF", self.v.princess and tostring(self.v.princessDef) or "")
    view:setText("MonsterTitle", Locale.ApplyStringLocaleFormat(actor.attributes.name))
    view:setProperty("EnemyArt", "texture", "/Game/Assets/Characters/XX2/" .. id .. ".png")
    self.c.EnemyArt:setTextureRect(sf.IntRect.new(0, 0, 32, 32))
    view:setText("HitLeft", "")
    view:setText("HitRight", "")
    self:refresh()
    view.view:reflow()
    self:refreshBars()
    if self.rules.slime then self.trial=require("Source.XX2.Silver").Begin(self) end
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
function Battle:refresh()
    self.view:setText("BattlePartyHP", self.v.princess and tostring(self.partyHP) or "")
    for i, num in ipairs({ self.hp, self.unit.atk, self.unit.defense, self.tired }) do
        self.view:setText("M" .. (i - 1), tostring(num))
    end
    for i, num in ipairs({ self.life, self.atk, self.def, self.fatigue }) do
        self.view:setText("P" .. (i - 1), tostring(num))
    end
    self.c.P0:setColour(self.life <= 200 and sf.Color.new(255, 51, 51, 255) or self.life <= 600 and sf.Color.Yellow
            or sf.Color.White)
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

function Battle:roll()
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
    return assert(assert(Seeds[s % #Seeds + 1])[s % 100 + 1]) % 100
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
    if self.ki<=0 or self.life<=0 or self.state~="playing" then return end
    if action == 4 then
        local guard = self.v.guard and Skills.Guard[self.v.guard]
        if not guard or self.shield or self.ki<guard.ki or self.fatigue>=self.v.maxtired then return end
        self.shield = true
        if self.v.guard == 4 then
            self.ki = self.ki - guard.ki
            self.fatigue = self.fatigue + guard.fatigue
            self.ward = 3
            self.def = self.def + Skills.spiritBoost(self.p)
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
    Actions.Sound(3128)
    self:refresh()
end
-- Keep party damage and ailments local until the victory strip has completed.
function Battle:counterEffects(damage, critical)
    local rules = self.rules
    if rules.drain and damage>0 then self.hp=self.hp+round(damage/rules.drain) end
    if rules.poison and not self.weak
        and not self.poison and (not rules.area or damage > 0)
        and self:roll() < rules.poison then
        self.poison = true
    end
    if rules.weaken and not self.poison and self:roll() < rules.weaken then
        local n = rules.amount or 0
        self.weak = true
        self.weakAtk = math.min(self.p.attributes.ATK, self.weakAtk + n)
        self.weakDef = math.min(self.p.attributes.DEF, self.weakDef + n)
    end
    if rules.tire and not self.unit.sticky and (self.id ~= "m40" or damage > 0) then
        self.fatigue = self.fatigue + rules.tire
    end
    if self.id=="m39" and damage>0 then self.tired=math.max(0,self.tired-1) end
    if self.id == "m64" and critical then
        if self.ki > 0 then
            self.ki = self.ki - 1
        else
            self.charge = 0
        end
    end
end

function Battle:strike()
    local left = self.combo == 0
    local u = self.unit
    local data = Ability.Snapshot(self.id, self.p, self.actor)
    data.mat, data.mdf = u.atk, u.defense
    data.atk = self.atk
    data.def = self.def
    local basic = Ability.Evaluate("Forecast", data)
    local damage = left and basic.strike or basic.counter
    local archer = not left and self.rules.archer and self.v.princess
    local partyHit = 0
    if archer then damage=u.atk end
    local fx = left and "g3" or u.fx
    local critical = false
    local miss = self:roll() < (left and self.fatigue or self.tired)
    if miss then
        damage = 0
        fx = "miss"
        if left then
            self.action = 0
        elseif self.energy == u.limit then
            self.energy = 0
        end
    elseif left then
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
                        self.life = self.life + round(damage * .3)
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
        if fx~="gsw2" then self.energy = math.min(u.limit, self.energy + round(damage / 3)) end
    else
        if self.energy == u.limit and damage > 0 then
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
        if archer then
            partyHit = damage
            damage = 0
        elseif self.rules.area and self.v.princess and self:roll() >= self.tired then
            partyHit = math.max(1, u.atk - self.v.princessDef) * (charged and 2 or 1)
        end
        self.partyHP = math.max(0, self.partyHP - partyHit)
        if partyHit > 0 then
            if self.v.blessing == 1 then
                self.hp = math.max(0, self.hp - round(partyHit / 2))
            elseif self.v.blessing == 2 then
                self.tired = self.tired + 5
            elseif self.v.blessing == 3 then
                self:gain(round(partyHit / 3))
            end
        end
        if not archer and self.shield and self.v.guard then
            local slot = self.v.guard
            local guard = assert(Skills.Guard[slot])
            if slot == 4 then
                self.ward = self.ward - 1
                if self.ward == 0 then
                    self.shield = false
                    self.def = self.def - Skills.spiritBoost(self.p)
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
                    self.hp = math.max(0, self.hp - reflected)
                end
                if slot == 5 then
                    if damage>0 then self.partyHP=self.partyHP+round(damage*1.5) end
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
        if not self.rules.dark then self:gain(round(damage/10)) end
        self:counterEffects(damage, charged)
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
    elseif left and self.id == "m56" then
        -- Original getTimes() calls srand(2) + 1.
        self.combo = self:roll() % 2 + 1
    else
        self.combo = left and u.hits or (self.combo - 1)
    end
    self.total = self.total + damage
    self.turn = self.turn + 1
    if damage==0 and partyHit==0 and not miss then fx="gcanthit" end
    self:animate(fx, left, critical, archer and partyHit or damage)
    self:refresh()
end
function Battle:animate(name, left, critical, damage)
    if self.fx then
        self.fx.sprite:setVisible(false)
        self.view:setText(self.fx.left and "HitLeft" or "HitRight", "")
    end
    local cfg = Effects[name]
    local first = critical and math.min(cfg.crit, cfg.count) or 1
    local last = (critical and cfg.count or cfg.normalStop) - 1
    local sprite = self.view:requireControl("Fx" .. name)
    ---@cast sprite Engine.Image
    local party = not left and self.rules.archer and self.v.princess
    -- The registration point of g18 is at the impact ring near the bottom.
    local ox = name == "g18" and 108 or name == "g27" and 62 or cfg.w / 2
    local oy = name == "g18" and 150 or name == "g27" and 69 or cfg.h / 2
    local x, y = (left and 49 or party and 246 or 338) - ox, (party and 151 or 49) - oy
    -- Special attacks use the full game canvas so beams can extend outside
    -- the combat frame. The local attack anchors stay the same.
    if self.trial then
        x, y = x + 175, y + 100
    end
    sprite:setPosition(sf.Vector2f.new(x, y))
    self.fx = { sprite = sprite, config = cfg, first = first, last = last, frame = first - 1, time = 0, left = left }
    -- The same control may still point at the last normal or critical frame.
    showFrame(self.fx, first)
    sprite:setVisible(true)
    self.cooldown = (last - first + 3) / FLASH_FPS
    if self.trial then
        self.view:setText("TrialDamage", "-" .. damage)
        self.view:setText("DamageShadow", "-" .. damage)
        self.c.TrialDamage:setColour(left and sf.Color.Yellow or sf.Color.new(255, 96, 75, 255))
        local px = left and 213 or 500
        self.c.TrialDamage:setPosition(sf.Vector2f.new(px, 168))
        self.c.DamageShadow:setPosition(sf.Vector2f.new(px + 1, 169))
    else
        self.view:setText(left and "HitLeft" or "HitRight", damage > 0 and tostring(damage) or "")
    end
end
function Battle:tick(dt)
    if self.state == "death" then
        self.cooldown = self.cooldown - dt
        if self.cooldown<=0 then self:returnTitle() end
        return
    end
    if self.state == "win" then
        self.cooldown = self.cooldown - dt
        if self.cooldown <= 0 then self:finish(true) end
        return
    end
    if self.state~="playing" then return end
    self.cooldown = self.cooldown - dt
    local fx = self.fx
    if fx then
        fx.time = fx.time + dt
        local frame = fx.first + math.floor(fx.time * FLASH_FPS)
        if frame > fx.last then
            -- The pause between turns must not hold the final texture.
            fx.sprite:setVisible(false)
            self.fx = nil
            if self.trial then
                self.view:setText("TrialDamage", "")
                self.view:setText("DamageShadow", "")
            else
                self.view:setText(fx.left and "HitLeft" or "HitRight", "")
            end
        else
            if frame ~= fx.frame then showFrame(fx, frame) end
            local y = 67 - 17 * math.sin(math.min(fx.time * 7, math.pi))
            if self.trial then
                local px = fx.left and 213 or 500
                self.c.TrialDamage:setPosition(sf.Vector2f.new(px, 100 + y))
                self.c.DamageShadow:setPosition(sf.Vector2f.new(px + 1, 101 + y))
            else
                local hit = fx.left and self.c.HitLeft or self.c.HitRight
                hit:setPosition(sf.Vector2f.new(fx.left and 39 or 330, y))
            end
        end
    end
    if self.trial then
        self.trial:tick(dt)
        if self.fx or self.life>0 and self.hp>0 then return end
        self.trial:finish()
        self.cooldown = 0
        if self.hp<=0 and self.trial.bonus>0 and self.trial.kind<=4 then self:queueAward("g5") end
    end
    if self.cooldown > 0 then return end
    if self.life <= 0 or (self.v.princess and self.partyHP <= 0) then
        self.state = "death"
        self.cooldown = 212 / 26
        self.view:display("Death")
        Actions.Sound(3848)
    elseif self.hp <= 0 then
        self.state = "win"
        self.cooldown = REWARD_HOLD_SECONDS
        self.c.Win:setVisible(true)
        self.view:setText("GainGold", tostring(self.actor.attributes.GOLD))
        self.view:setText("GainXP", tostring(self.actor.attributes.EXP))
        Actions.Sound(3634)
    else
        self:strike()
    end
end
function Battle:finish(won)
    if self.state=="done" then return end
    if won and self.state ~= "win" then return end
    self.state = "done"
    if self.trial then self.trial:finish() end
    if self.fx then
        self.fx.sprite:setVisible(false)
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
    else
        Actions.Sound(3128)
    end
    self.view.fight = nil
    self.view:finish(won)
    self.scene._playerHUD:refresh()
end
function Battle:returnTitle()
    self.state = "done"
    local Title = require("Source.Scenes.SceneTitle")
    Core.SceneManager.setScene(Title.new())
end
function Battle:input(ok, cancel, command)
    if self.state == "win" then return end
    if self.state == "death" then
        if ok then self:returnTitle() end
    elseif self.life > 0 and self.hp > 0 then
        local k = sf.Keyboard.Key
        if cancel or pressed(k.Q) or command == "Retreat" then
            self:finish(false)
        elseif self.trial then
            self.trial:input(ok)
        elseif pressed(k.C) or button(Engine.JoystickButton.getX()) or command == "Critical" then
            self:command(1)
        elseif pressed(k.Z) or button(Engine.JoystickButton.getY()) or command == "SwordSkill" then
            self:command(2)
        elseif pressed(k.X) or button(Engine.JoystickButton.getLB()) or command == "ShieldSkill" then
            self:command(4)
        elseif pressed(k.V) or button(Engine.JoystickButton.getRB()) or command == "Breathe" then
            self:command(3)
        end
    end
end
return class(Battle)
