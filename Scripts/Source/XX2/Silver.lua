-- The eight Flash symbols have independent timelines. Keep all state on this
-- encounter, including its random stream and provisional damage.
local Engine = require("Engine")
local Actions = require("Source.XX2.Actions")
local Item = require("Enums.GeneralData.Item")
local Kings = require("Source.XX2.SlimeKings")
local Elite = require("Source.XX2.SilverElite")
local Input = Engine.Input
local K = sf.Keyboard.Key
local Silver = {}
---@class Source.XX2.Trial
local Trial = {}
Trial.__index = Trial
local keys = { "BoxKey", "WaveKey", "BallKey", "SwordKey", "BombKey", "RoadKey", "MagicKey", "GemKey" }
---@type integer[]
local scores = { 500, 750, 1000, 250, 4000, 5000, 2000, 3000 }
-- Width, height, X registration, added blade length, Y registration.
---@type [integer, integer, integer, integer, integer][]
local parts = { { 9, 10, 4, 10, 10 }, { 9, 10, 4, 10, 10 }, { 9, 10, 4, 10, 10 }, { 9, 5, 4, 5, 5 } }
local ice = { 21, 37, 10, 37, 37 }
local function move(c, x, y)
    c:setPosition(sf.Vector2f.new(x, y))
end
local function scale(c, factor)
    c:setScale(sf.Vector2f.new(factor, factor))
end
local function clip(c, x, y, w, h)
    c:setTextureRect(sf.IntRect.new(x, y, w, h))
end
function Trial:art(name, file, x, y, w, h)
    local c = self.view:requireControl(name)
    ---@cast c Engine.Image
    if self.textures[name] ~= file then
        self.view:setProperty(name, "texture", "/Game/Assets/System/XX2/" .. file .. ".png")
        self.textures[name] = file
    end
    clip(c, x, y, w, h)
    scale(c, 1)
    c:setVisible(true)
    return c
end
function Trial:rand(n)
    return math.floor(self.b:roll() * n / 100)
end
-- A prompt can outlive the attack that started it. Only repeat the native
-- track while this encounter still owns the visible prompt.
function Trial:playCue(name, target, looping)
    local control = self.view:requireControl(target)
    control:setVisible(true)
    self.cues[target] = name
    local function finished()
        if looping and self.cues[target] == name and control:getVisible() then
            self.view:playAnimation(name, target, finished)
        else
            self.cues[target] = nil
            control:setVisible(false)
        end
    end
    self.view:playAnimation(name, target, finished)
end
function Trial:stopCue(target)
    local name = self.cues[target]
    if name then
        self.view:stopAnimation(name, target)
        self.view:requireControl(target):setVisible(false)
        self.cues[target] = nil
    end
end
function Trial:flashPanel(name)
    local target = "TrialFlash" .. self.kind
    local flash = self.view:requireAsset(target)
    flash.root:setVisible(true)
    self.view:playAnimation(name, target, function ()
        flash.root:setVisible(false)
    end)
end
function Trial:hurt(value)
    if self.b.hp <= 0 or self.b.life <= 0 then return end
    value = math.floor(value)
    local b = self.b
    self.bonus = self.bonus - value
    b.life = math.max(0, b.life - value)
    b:refresh()
    if self.kind <= 3 or self.kind == 4 and value == self.damage then
        if self.kind ~= 2 then self:flashPanel("Hurt") end
        b:animate(self.kind == 4 and "g27" or self.kind == 3 and "g16" or "g17", false, false, value)
    elseif self.kind == 4 then
        b:showDamage("HitRight", value)
    else
        Elite.hurt(self, value)
    end
end
function Trial:hit()
    local b = self.b
    if b.hp <= 0 or b.life <= 0 then return end
    local damage = b.p:hasItem(Item.SwordCharm) and b.hp or 1
    b.hp = math.max(0, b.hp - damage)
    b:refresh()
    if self.kind <= 4 then
        b:animate(self.kind == 4 and "g18" or self.kind == 2 and "g17" or "g15", true, false, damage)
    else
        Elite.hit(self, damage)
    end
end
function Trial:finish()
    for target in pairs(self.cues) do
        self:stopCue(target)
    end
    if self.kind == 1 then
        for index, box in ipairs(self.objects) do
            box.ui.root:setVisible(false)
            self.view:stopAnimation("Target", "Target" .. index)
            self.c["Target" .. index]:setVisible(false)
            self.c["Box" .. index]:setVisible(false)
        end
    elseif self.kind == 4 then
        self.c.Aim:setVisible(false)
    elseif self.kind == 8 then
        for i = 1, 3 do
            self.c["SlotGem" .. i]:setVisible(false)
        end
    end
    if self.kind ~= 2 then
        self.view:requireAsset("TrialFlash" .. self.kind).root:setVisible(false)
    end
    local canvas = self.view:requireControl("Trial" .. self.kind)
    ---@cast canvas Engine.Canvas
    canvas:clearAnims()
    self.c.TrialEffects:clearAnims()
    self.c.BombField:clearAnims()
    self.c.RoadTrack:clearAnims()
    self.c.RoadRunner:clearAnims()
    self.c.MageWard:clearAnims()
    self.c.MageActors:clearAnims()
    self.c.GemField:clearAnims()
    self.c.WaveArea:clearAnims()
    self.c.BallPool:clearAnims()
    canvas:setVisible(false)
    self.c.TrialEffects:setVisible(false)
end
local function current(controller)
    local fight = controller.fight
    return fight and fight.state == "playing" and fight.trial or nil
end
function Silver.Bind(view)
    view.c.TrialEffects:setVisible(false)
    for kind, prefix in ipairs(keys) do
        view.c["Trial" .. kind]:setVisible(false)
        for i = 1, 3 do
            local function trigger(controller)
                local trial = current(controller)
                if trial and trial.kind==kind then trial:press(i) end
            end
            if kind == 1 then
                -- Timing depends on the instant of the press, not the duration
                -- of the mouse click. Touch taps have no mouse button.
                local button = view:requireControl(prefix .. i)
                ---@cast button Engine.Button
                button:setCanReceiveFocus(false)
                button:addMouseButtonDownCallback(view:bindCallback(function (controller, target, event)
                        -- Button-down is broadcast before the regular click hit test.
                        local pos = event.position
                        if event.button ~= sf.Mouse.Button.Left or not pos
                            or not target:getAbsoluteBounds():contains(pos) then
                            return false
                        end
                        trigger(controller)
                        return true
                    end))
                button:addClickCallback(view:bindCallback(function (controller, _, event)
                        if event.button==nil then trigger(controller) end
                    end))
            else
                Actions.BindButton(view, prefix .. i, trigger)
            end
        end
    end
    for kind, prefix in pairs({ [4] = "Lane", [6] = "RoadLane" }) do
        for i = 1, kind == 4 and 5 or 3 do
            local function steer(controller)
                local trial = current(controller)
                if trial and trial.kind==kind then trial:steer(i) end
            end
            Actions.BindButton(view, prefix .. i, steer, steer)
        end
    end
end
function Trial:steer(lane)
    if self.stun>0 or self.shooting>0 or self.impact>0 or lane==self.lane then return end
    if self.kind == 6 then Elite.steer(self, lane) end
    self.lane = lane
    self.shield = 0
    self:draw()
end
function Trial:input(ok)
    local value
    if Input.getKeyPressed(K.Num1, true) or Input.getKeyPressed(K.Numpad1, true)
        or Input.isActionTriggered(Input.getLeftKeys(), true) then
        value = 1
    elseif Input.getKeyPressed(K.Num3, true) or Input.getKeyPressed(K.Numpad3, true)
        or Input.isActionTriggered(Input.getRightKeys(), true) then
        value = 3
    elseif ok or Input.getKeyPressed(K.Num2, true) or Input.getKeyPressed(K.Numpad2, true)
        or Input.isActionTriggered(Input.getDownKeys(), true) or Input.isActionTriggered(Input.getUpKeys(), true) then
        value = 2
    end
    if value then self:press(value) end
    -- Dragging can cross buttons while the first finger retains capture.
    if (self.kind == 4 or self.kind == 6) and Input.isTouchMoved() then
        local pos = Input.getTouchPosition()
        if not pos then return end
        for i = 1, self.kind == 4 and 5 or 3 do
            local button = self.view:requireControl((self.kind == 4 and "Lane" or "RoadLane") .. i)
            if button:getAbsoluteBounds():contains(sf.Vector2f.new(pos.x,pos.y)) then self:steer(i) end
        end
    end
end
-- The three copies of sprite 3129 have independent ready, match and
-- success timelines. Only the contracting phase accepts a press.
local phases = {
    Open = { "Glow", "Ring" },
    Trace = { "Top", "Right", "Bottom", "Left", "Fill" },
    Success = { "Star", "Square" },
}
local function boxCue(box, phase)
    for _, target in ipairs(phases[phase]) do
        local control = box.ui.controls[target]
        control:setVisible(true)
        box.ui:playAnimation(phase, target, function () control:setVisible(false) end)
    end
end
local function resolveBox(trial, box)
    local won = math.abs(box.size - box.target) <= 10
    box.ready, box.size, box.target = nil, nil, nil
    if won then
        box.success = trial.frame
        Actions.Sound("boxWin")
        boxCue(box, "Success")
        trial:hit()
    else
        trial:hurt(trial.damage)
    end
end

local function updateBoxes(t)
    for index, box in ipairs(t.objects) do
        if box.success then
            if t.frame-box.success>=7 then box.success=nil end
        elseif box.size then
            if box.size <= 10 then
                box.ready, box.target, box.size = nil, nil, nil
                t:hurt(t.damage)
            end
        elseif box.ready then
            local age = t.frame - box.ready
            if age == 2 then
                box.target = 20 + t:rand(40)
                local target = "Target" .. index
                scale(t.c[target], box.target / 61)
                t.view:playAnimation("Target", target)
            elseif age == 8 then
                boxCue(box, "Trace")
            end
            if age==33 then box.size=81 end
        elseif t.frame % 2 == 1 and t:rand(100) < 3 + 17 * t.b.hp / t.b.unit.hp then
            box.ready = t.frame
            Actions.Sound("boxOpen")
            boxCue(box, "Open")
        end
        if t.b.life<=0 then break end
    end
end

local GRIP_Y = 192
local function laneX(lane)
    return 20 + 20 * (lane - 1)
end

function Trial:press(value)
    if self.b.hp<=0 or self.b.life<=0 then return end
    local kind = self.kind
    if kind == 1 then
        local box = self.objects[value]
        if box.size then resolveBox(self,box) end
    elseif kind == 2 or kind == 3 then
        Kings.press(self, value)
    elseif (kind == 4 or kind == 6) and value ~= 2 then
        self:steer(math.max(1, math.min(self.lane + value - 2, kind == 4 and 5 or 3)))
    elseif kind == 4 then
        if self.aim == self.lane and self.shooting == 0 then
            local beam = Actions.Play(self.c.Trial4, "SwordShoot", laneX(self.lane) + .5, GRIP_Y - 109.5)
            self.shooting = math.floor(Actions.Tag(beam, "impact") * 26 + .5)
            self:stopCue("AimGlow")
            self.c.Aim:setVisible(false)
        end
    else
        Elite.press(self, value)
    end
    self:draw()
end
local function breakPart(t, color, lane, y)
    Actions.Play(t.c.Trial4, "BreakPart" .. color, laneX(lane), y)
end

function Trial:sword()
    if self.stun>0 then self.stun=self.stun-1 end
    if self.shooting > 0 then
        self.shooting = self.shooting - 1
        if self.shooting == 0 then
            self.assembled, self.length, self.aim = 0, 0, nil
            self:hit()
            self.impact = 16
        end
        return
    end
    if self.impact > 0 then
        self.impact = self.impact - 1
        return
    end
    if self.frame%2==0 then self.wait=self.wait-1 end
    if self.wait <= 0 then
        local part = 0
        if self:rand(100) < 50 then
            part = self.nextPart
            self.nextPart = math.floor(self.nextPart % 4) + 1
        end
        table.insert(self.objects, { color = part, lane = self:rand(5) + 1, y = GRIP_Y - 196 })
        self.wait = 16 + self:rand(20)
    end
    for i = #self.objects, 1, -1 do
        local obj = self.objects[i]
        local top = GRIP_Y - self.length
        if self.lane == obj.lane and self.stun == 0 and obj.y >= top then
            table.remove(self.objects, i)
            if obj.color == self.assembled + 1 and obj.y - top <= 5 then
                self.assembled = obj.color
                self.length = self.length + assert(parts[obj.color])[4]
                Actions.Play(self.c.Trial4, "SwordJoin", laneX(obj.lane), top)
                if self.assembled == 4 then
                    self.aim = self:rand(5) + 1
                    move(self.c.Aim, laneX(self.aim) - 13, 17)
                    self.c.Aim:setVisible(true)
                    self:playCue("Aim", "AimGlow", true)
                end
            else
                local y = GRIP_Y
                for n = 1, self.assembled do
                    breakPart(self, n, obj.lane, y)
                    y = y - assert(parts[n])[4]
                end
                breakPart(self, obj.color, obj.lane, obj.y)
                Actions.Play(self.c.Trial4, "SwordBreak", laneX(obj.lane) + .5, GRIP_Y - 109.5)
                Actions.Sound("shatter")
                self.assembled, self.length, self.aim, self.stun = 0, 0, nil, 6
                self:stopCue("AimGlow")
                self.c.Aim:setVisible(false)
                self:hurt(self.damage)
            end
        elseif obj.y > GRIP_Y then
            table.remove(self.objects, i)
            breakPart(self, obj.color, obj.lane, obj.y)
            Actions.Sound("shatter")
            if obj.color~=0 then self:hurt(5) end
        end
    end
end
local function timeline(self)
    self.frame = self.frame + 1
    if self.kind~=4 then self.wait=self.wait-1 end
    if self.kind == 1 then
        updateBoxes(self)
    elseif self.kind == 2 or self.kind == 3 then
        Kings.step(self)
    elseif self.kind == 4 then
        self:sword()
    else
        Elite.step(self)
    end
end
-- Position and scale are continuous. Split long updates at the original
-- timeline boundaries so slow frames cannot skip a collision or spawn.
local LOGIC_RATE = 26
local function advance(t, dt)
    if t.b.hp<=0 or t.b.life<=0 then return end
    local kind = t.kind
    if kind == 1 then
        for _, box in ipairs(t.objects) do
            if box.size then box.size=box.size-39*dt end
        end
    elseif kind == 2 or kind == 3 then
        Kings.advance(t, dt)
    elseif kind == 4 then
        if t.shooting>0 or t.impact>0 then return end
        for _, piece in ipairs(t.objects) do
            piece.y = piece.y + 52 * dt
        end
    end
end
local function update(t, dt)
    local remaining = dt * LOGIC_RATE
    while remaining + t.elapsed >= 1 - 1e-9 do
        local toFrame = 1 - t.elapsed
        advance(t, toFrame / LOGIC_RATE)
        remaining = remaining - toFrame
        t.elapsed = 0
        if t.b.hp > 0 and t.b.life > 0 then
            timeline(t)
        else
            t.frame = t.frame + 1
        end
    end
    if remaining > 1e-9 then
        advance(t, remaining / LOGIC_RATE)
        t.elapsed = t.elapsed + remaining
    end
end
function Trial:step()
    update(self, 1 / LOGIC_RATE)
end
function Trial:tick(dt)
    -- Hold the last pose while the independent hit effect finishes.
    if self.kind > 4 and (self.b.hp <= 0 or self.b.life <= 0) then
        return
    end
    update(self, dt)
    self:draw()
end
local function hideTail(c, prefix, n, last)
    for i = n + 1, last do
        c[prefix .. i]:setVisible(false)
    end
end
local function drawSword(t)
    local c = t.c
    local x = laneX(t.lane)
    c.Grip:setVisible(t.stun == 0 and t.shooting == 0)
    move(c.Grip, x - 13, GRIP_Y - 2)
    local height = 0
    local visible = t.assembled
    for i, shape in ipairs(parts) do
        local part = t.view:requireControl("Joined" .. i)
        ---@cast part Engine.Image
        part:setVisible(i <= visible and t.shooting == 0)
        if i <= visible then
            move(part, x - shape[3], GRIP_Y - height - shape[5])
            height = height + shape[4]
        end
    end
    for i, obj in ipairs(t.objects) do
        local shape = parts[obj.color] or ice
        local offset = math.max(0, math.ceil(shape[5] - obj.y + 2))
        if offset < shape[2] then
            local part = t:art("Drop" .. i, "Part" .. obj.color, 0, offset, shape[1], shape[2] - offset)
            move(part, laneX(obj.lane) - shape[3], obj.y - shape[5] + offset)
        else
            t.view:requireControl("Drop" .. i):setVisible(false)
        end
    end
    hideTail(c, "Drop", #t.objects, 5)
end

local function drawBoxes(t)
    for i, box in ipairs(t.objects) do
        local target = t.c["Target" .. i]
        local outer = t.c["Box" .. i]
        target:setVisible(box.target ~= nil)
        outer:setVisible(box.size ~= nil)
        if box.size then
            scale(outer, box.size / 81)
        end
    end
end

function Trial:draw()
    local kind = self.kind
    if kind == 1 then
        drawBoxes(self)
    elseif kind == 2 or kind == 3 then
        Kings.draw(self)
    elseif kind == 4 then
        drawSword(self)
    else
        Elite.draw(self)
    end
end
function Silver.Begin(b)
    local kind = assert(tonumber(b.unit.fx:match("^gspecial(%d+)$")))
    ---@type Source.XX2.Trial
    local game = setmetatable({
        b = b,
        kind = kind,
        view = b.view,
        c = b.c,
        elapsed = 0,
        frame = 0,
        objects = {},
        textures = {},
        cues = {},
        wait = 10,
        combo = {},
        damage = b.unit.atk,
        bonus = scores[kind],
        stun = 0,
        shooting = 0,
        impact = 0,
        timeLimit = 600,
        lane = kind == 6 and 2 or 1,
        length = 0,
        assembled = 0,
        nextPart = 1,
        shield = 0,
    }, Trial)
    if kind == 1 then
        for i = 1, 3 do
            local ui = game.view:requireAsset("Timing" .. i)
            for name, control in pairs(ui.controls) do
                control:setVisible(name == "Root")
            end
            game.objects[i] = { ui = ui }
        end
    elseif kind == 2 or kind == 3 then
        Kings.begin(game)
    elseif kind > 4 then
        Elite.begin(game)
    end
    b.c["Trial" .. kind]:setVisible(true)
    b.c.TrialEffects:setVisible(true)
    if kind == 4 or kind == 6 or kind == 8 then
        -- These panels extend into the HUD and supply their own controls.
        for i = 1, 3 do
            b.scene._playerHUD.ui.controls["Relic" .. i]:setVisible(false)
        end
    end
    game:draw()
    return game
end
return Silver
