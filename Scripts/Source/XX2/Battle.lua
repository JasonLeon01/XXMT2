-- The view schedules one strike per Flash animation. The two common graphs
-- own the damage rules. Only victory continues the actor's reward branch.
local Engine = require("Engine")
local Core = require("GlobalCore")
local Locale = require("Source.Locale.Core")
local Ability = require("Source.Gameplay.MotaBattleAbility")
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
    effect.sprite:setTextureRect(sf.IntRect.new((frame - 1) * cfg.w, 0, cfg.w, cfg.h))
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
    self.turn = 0
    self.total = 0
    self.fatigue = 0
    self.tired = 0
    self.charge = self.v.charge
    self.ki = self.v.ki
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
    view:setText("MonsterTitle", Locale.ApplyStringLocaleFormat(actor.attributes.name))
    view:setProperty("EnemyArt", "texture", "/Game/Assets/Characters/XX2/" .. id .. ".png")
    self.c.EnemyArt:setTextureRect(sf.IntRect.new(0, 0, 32, 32))
    view:setText("HitLeft", "")
    view:setText("HitRight", "")
    self:refresh()
end
function Battle:refresh()
    for i, num in ipairs({ self.hp, self.unit.atk, self.unit.defense, self.tired }) do
        self.view:setText("M" .. (i - 1), tostring(num))
    end
    for i, num in ipairs({ self.life, self.atk, self.def, self.fatigue }) do
        self.view:setText("P" .. (i - 1), tostring(num))
    end
    self.c.P0:setColour(self.life <= 200 and sf.Color.new(255, 51, 51, 255) or self.life <= 600 and sf.Color.Yellow
            or sf.Color.White)
    self.c.MonsterEnergy:setScale(sf.Vector2f.new(self.energy / self.unit.limit, 1))
    self.c.HeroEnergy:setScale(sf.Vector2f.new(self.charge / self.v.maxcharge, 1))
    for i = 1, 5 do
        self.c["Fire" .. i]:setVisible(self.ki >= i)
    end
    self.c.Ability0:setVisible(self.ki > 0 and self.action == 0)
    self.c.Ability1:setVisible(self.v.equipped == true and self.ki > 0 and self.action == 0 and self.fatigue < 20)
    self.c.Ability2:setVisible(self.ki > 0 and self.fatigue > 0)
    self.view:setText(
        "Actions",
        self.action == 1 and Locale.GetContent("XX_CRIT") or self.action == 2 and Locale.GetContent("XX_BLADE_NAME")
            or ""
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
        + self.v.addseed + self.v.seedtimes
        + self.v.kills
    self.v.seedtimes = (self.v.seedtimes + 1) % 1000
    return assert(assert(Seeds[s % #Seeds + 1])[s % 100 + 1]) % 100
end
function Battle:gain(amount)
    self.charge = self.charge + amount
    while self.charge > self.v.maxcharge do
        if self.ki >= 5 then
            self.charge = self.v.maxcharge
            break
        end
        self.ki = self.ki + 1
        self.charge = self.charge - self.v.maxcharge
    end
    if self.ki==5 and self.charge==self.v.maxcharge then self.view:award("n35") end
end
function Battle:command(action)
    if self.ki<=0 or self.life<=0 or self.state~="playing" then return end
    if action == 3 then
        if self.fatigue==0 then return end
        self.ki = self.ki - 1
        self.fatigue = math.max(0, self.fatigue - self.v.regen)
    elseif self.action == 0 and (action == 1 or (self.v.equipped and self.fatigue < 20)) then
        self.action = action
    else
        return
    end
    Actions.Sound(3128)
    self:refresh()
end
function Battle:strike()
    local left = self.combo == 0
    local u = self.unit
    local data = Ability.Snapshot(self.id, self.p, self.actor)
    data.atk = self.atk
    data.def = self.def
    local basic = Ability.Evaluate("Forecast", data)
    local damage = left and basic.strike or basic.counter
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
                damage = round(damage * 1.5)
                if damage > lv and self.def > round(lv * 1.5) then
                    self.atk = self.atk + round(lv * 1.5)
                    self.def = self.def - lv
                end
                if u.magic then self.view:award("n32") end
                self.ki = self.ki - 1
                self.fatigue = self.fatigue + 10
                fx = "gsw1"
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
        self.energy = math.min(u.limit, self.energy + round(damage / 3))
    else
        if self.energy == u.limit and damage > 0 then
            critical = true
            damage = round(damage * u.criticalPercent / 100)
            self.energy = 0
            self.tired = self.tired + 1
        else
            self.energy = math.min(u.limit, self.energy + round(self.def / u.atk * 10))
        end
        self:gain(round(damage / 10))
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
    if self.fatigue>80 then self.view:award("n33") end
    self.combo = left and u.hits or (self.combo - 1)
    self.total = self.total + damage
    self.turn = self.turn + 1
    if damage==0 and not miss then fx="gcanthit" end
    self:animate(fx, left, critical, damage)
    self:refresh()
end
function Battle:animate(name, left, critical, damage)
    local cfg = Effects[name]
    local first = critical and math.min(cfg.crit, cfg.count) or 1
    local last = (critical and cfg.count or cfg.normalStop) - 1
    local sprite = self.view:requireControl("Fx" .. name)
    ---@cast sprite Engine.Image
    sprite:setPosition(sf.Vector2f.new((left and 49 or 338) - cfg.w / 2, 49 - cfg.h / 2))
    self.fx = { sprite = sprite, config = cfg, first = first, last = last, frame = first - 1, time = 0, left = left }
    -- The same control may still point at the last normal or critical frame.
    showFrame(self.fx, first)
    sprite:setVisible(true)
    self.cooldown = (last - first + 3) / FLASH_FPS
    self.view:setText(left and "HitLeft" or "HitRight", damage > 0 and tostring(damage) or "")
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
            self.view:setText(fx.left and "HitLeft" or "HitRight", "")
        else
            if frame ~= fx.frame then showFrame(fx, frame) end
            local hit = fx.left and self.c.HitLeft or self.c.HitRight
            hit:setPosition(sf.Vector2f.new(fx.left and 39 or 330, 67 - 17 * math.sin(math.min(fx.time * 7, math.pi))))
        end
    end
    if self.cooldown > 0 then return end
    if self.life <= 0 then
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
    self.state = "done"
    self.p:setAttr("HP", math.min(self.life, self.p.attributes.HP))
    if won then
        self.v.ki = self.ki
        self.v.charge = self.charge
        if self.life<200 then self.view:award("g2") end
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
function Battle:input(ok, cancel, click, pos)
    if self.state == "win" then return end
    if self.state == "death" then
        if ok or click then self:returnTitle() end
    elseif self.life > 0 and self.hp > 0 then
        local k = sf.Keyboard.Key
        if cancel or pressed(k.Q) or (click and pos.x < 275 and pos.y > 245) then
            self:finish(false)
            return
        end
        if pressed(k.C) or button(Engine.JoystickButton.getX()) or (click and pos.y >= 186
                and pos.y < 226 and pos.x >= 485
                and pos.x < 514) then
            self:command(1)
        end
        if pressed(k.Z) or button(Engine.JoystickButton.getY()) or (click and pos.y >= 186
                and pos.y < 226 and pos.x >= 514
                and pos.x < 539) then
            self:command(2)
        end
        if pressed(k.V) or button(Engine.JoystickButton.getRB()) or (click and pos.y >= 186
                and pos.y < 226 and pos.x >= 539) then
            self:command(3)
        end
    end
end
return class(Battle)
