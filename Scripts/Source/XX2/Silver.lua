-- The eight Flash symbols have independent timelines. Keep all state on this
-- encounter, including its random stream and provisional damage.
local Engine = require("Engine")
local Actions = require("Source.XX2.Actions")
local Locale = require("Source.Locale.Core")
local Input = Engine.Input
local K = sf.Keyboard.Key
local Silver = {}
---@class Source.XX2.Trial
local Trial = {}
Trial.__index = Trial
local keys = { "BoxKey", "WaveKey", "BallKey", "SwordKey", "BombKey", "RoadKey", "MagicKey", "GemKey" }
---@type integer[]
local scores = { 500, 750, 1000, 250, 4000, 5000, 2000, 3000 }
local recipe = { "210", "102", "003", "030", "111", "021", "300" }
-- Strip width, height, X registration, added blade length, Y registration.
---@type [integer, integer, integer, integer, integer][]
local parts = { { 15, 15, 4, 10, 11 }, { 14, 14, 6, 10, 12 }, { 14, 14, 6, 10, 12 }, { 11, 10, 5, 5, 7 } }
local ice = { 45, 46, 10, 37, 38 }
local function move(c, x, y)
    c:setPosition(sf.Vector2f.new(math.floor(x + .5), math.floor(y + .5)))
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
function Trial:rune(name, color, x, y, size)
    local c = self:art(name, "Relics", (color - 1) * 40, 0, 34, 34)
    scale(c, size / 34)
    move(c, x - size / 2, y - size / 2)
end
function Trial:rand(n)
    return math.floor(self.b:roll() * n / 100)
end
function Trial:hurt(value)
    value = math.floor(value)
    local b = self.b
    self.bonus = self.bonus - value
    b.life = math.max(0, b.life - value)
    b:refresh()
    if self.kind == 1 or self.kind == 4 and value == self.damage then
        self.hitFrame = self.frame
        self.flash = 0
        b:animate(self.kind == 1 and "g17" or "g27", false, false, value)
    else
        self.flash = 12
        self.view:setText("HitRight", "-" .. value)
        if self.kind~=4 then Actions.Sound(3919) end
    end
end
function Trial:hit()
    local b = self.b
    local damage = b.v.swordCharm and b.hp or 1
    b.hp = math.max(0, b.hp - damage)
    b:refresh()
    if self.kind == 1 or self.kind == 4 then
        b:animate(self.kind == 1 and "g15" or "g18", true, false, damage)
    else
        Actions.Sound(3915)
    end
end
function Trial:finish()
    self.c["Trial" .. self.kind]:setVisible(false)
    self.c.TrialHint:setVisible(false)
    self.c.TrialEffects:setVisible(false)
    self.view:setText("HitLeft", "")
    self.view:setText("HitRight", "")
end
local function current(controller)
    local fight = controller.fight
    return fight and fight.state == "playing" and fight.trial or nil
end
function Silver.Bind(view)
    view.c.TrialHint:setVisible(false)
    view.c.TrialEffects:setVisible(false)
    Actions.BindButton(view, "TrialQuit", function (controller) controller:input("Retreat") end)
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
local function resolveBox(trial, box)
    local won = math.abs(box.size - box.target) <= 10
    box.ready, box.size, box.target = nil, nil, nil
    if won then
        box.success = trial.frame
        Actions.Sound(3128)
        trial:hit()
    else
        trial:hurt(trial.damage)
    end
end

local function updateBoxes(t)
    for _, box in ipairs(t.objects) do
        if box.success then
            if t.frame-box.success>=7 then box.success=nil end
        elseif box.size then
            -- Frames 39 and 40 alternate. The source checks for timeout
            -- before subtracting the next three pixels.
            if (t.frame - box.ready) % 2 == 0 then
                if box.size > 10 then
                    box.size = box.size - 3
                else
                    box.ready, box.target, box.size = nil, nil, nil
                    t:hurt(t.damage)
                end
            end
        elseif box.ready then
            local age = t.frame - box.ready
            if age==2 then box.target=20+t:rand(40) end
            if age==33 then box.size=81 end
        elseif t.frame % 2 == 1 and t:rand(100) < 3 + 17 * t.b.hp / t.b.unit.hp then
            box.ready = t.frame
            Actions.Sound(1275)
        end
        if t.b.life<=0 then break end
    end
end

function Trial:press(value)
    if self.b.hp<=0 or self.b.life<=0 then return end
    local kind = self.kind
    if kind == 1 then
        local box = self.objects[value]
        if box.size then resolveBox(self,box) end
    elseif kind == 2 then
        if self.wave then
            if self.wave == value then
                self:hit()
            else
                self:hurt(self.damage)
            end
            self.wave = nil
            self.wait = 19
        end
    elseif kind == 3 then
        if self.objects[1] == value then
            table.remove(self.objects, 1)
            if #self.objects == 0 then
                self:hit()
                if self.b.hp>0 then self:sequence() end
            end
        else
            self:hurt(self.damage)
        end
    elseif kind == 4 or kind == 6 then
        if value ~= 2 then
            self:steer(math.max(1, math.min(self.lane + value - 2, kind == 4 and 5 or 3)))
        elseif kind == 4 then
            if self.aim == self.lane and self.shooting == 0 then
                self.shooting = 14
                self.join = nil
                Actions.Sound(1419)
            end
        elseif self.shield == 0 then
            self.shield = 8
        end
    elseif kind == 5 then
        for i, bomb in ipairs(self.objects) do
            if bomb.color == value then
                bomb.count = bomb.count - 1
                if bomb.count <= 0 then
                    table.remove(self.objects, i)
                    self:hit()
                end
                self:draw()
                return
            end
        end
        self:hurt(self.damage)
    elseif kind == 7 then
        if self.cooldown <= 0 then
            table.insert(self.objects, { color = value, x = 450, speed = -13 })
            self.cooldown = 7
        end
    elseif kind == 8 then
        table.insert(self.combo, value)
        if #self.combo == 3 then
            ---@type integer[]
            local count = { 0, 0, 0 }
            for _, n in ipairs(self.combo) do
                count[n] = assert(count[n]) + 1
            end
            local code = table.concat(count)
            local match = false
            for _, gem in ipairs(self.objects) do
                if recipe[gem.color] == code then
                    match = true
                    break
                end
            end
            if match then
                self:hit()
            else
                self:hurt(self.damage)
            end
            self.combo = {}
        end
    end
    self:draw()
end
function Trial:sequence()
    self.objects = {}
    for i = 1, 7 + self:rand(7) do
        self.objects[i] = self:rand(3) + 1
    end
    self.timeLimit = math.max(100, math.floor(600 * self.b.hp / self.b.unit.hp))
    self.wait = self.timeLimit
end
-- The panel and the falling clips advance on frames 2 and 3 of their own
-- loops. Keep the 26 fps effect clock and advance a drop 4 px per pair.
local GRIP_Y = 192
local function laneX(lane)
    return 20 + 20 * (lane - 1)
end

local function breakPart(t, obj)
    obj.broken = t.frame
    Actions.Sound(856)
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
    -- Particles use the full frame rate even during the falling loop.
    for i = #self.objects, 1, -1 do
        local obj = self.objects[i]
        if obj.broken and self.frame-obj.broken>=5 then table.remove(self.objects,i) end
    end
    if self.frame%2~=0 then return end
    self.wait = self.wait - 1
    if self.wait <= 0 then
        local part = 0
        if self:rand(100) < 50 then
            part = self.nextPart
            self.nextPart = math.floor(self.nextPart % 4) + 1
        end
        table.insert(self.objects, { color = part, lane = self:rand(5) + 1, y = GRIP_Y - 200 })
        self.wait = 16 + self:rand(20)
    end
    for i = #self.objects, 1, -1 do
        local obj = self.objects[i]
        if not obj.broken then
            local top = GRIP_Y - self.length
            obj.y = obj.y + 4
            if self.lane == obj.lane and self.stun == 0 and obj.y >= top then
                if obj.color == self.assembled + 1 and obj.y - top <= 5 then
                    self.assembled = obj.color
                    self.length = self.length + assert(parts[obj.color])[4]
                    self.join = { frame = self.frame, x = laneX(obj.lane), y = top }
                    table.remove(self.objects, i)
                    if self.assembled==4 then self.aim=self:rand(5)+1 end
                    Actions.Sound(875)
                else
                    self.brokenParts = self.assembled
                    self.assembled, self.length, self.aim, self.stun = 0, 0, nil, 6
                    self.join = nil
                    breakPart(self, obj)
                    self:hurt(self.damage)
                end
            elseif obj.y > GRIP_Y then
                breakPart(self, obj)
                if obj.color~=0 then self:hurt(5) end
            end
        end
    end
end
function Trial:road()
    self.shield = math.max(0, self.shield - 1)
    if self.wait <= 0 then
        self.wait = 10 + self:rand(30)
        if self:rand(100) < 60 + self:rand(20) then
            if self:rand(100) < 30 then
                table.insert(self.objects, { lane = 0, y = -40, color = 0 })
            else
                local tracks = { 1, 2, 3 }
                local rocks, potions = 0, 0
                for _ = 1, 1 + self:rand(3) do
                    local lane = table.remove(tracks, 1 + self:rand(#tracks))
                    if self:rand(100) < 20 and potions < 2 then
                        table.insert(self.objects, {
                            lane = lane,
                            y = -35,
                            color = self:rand(100) < 10 and 3 or self:rand(100) < 40 and 2 or 1,
                        })
                        potions = potions + 1
                    elseif rocks < 2 then
                        table.insert(self.objects, { lane = lane, y = -35, color = 0 })
                        rocks = rocks + 1
                    end
                end
            end
        end
    end
    for i = #self.objects, 1, -1 do
        local o = self.objects[i]
        o.y = o.y + 5
        if o.y >= 202 and o.y <= 234 and (o.lane == 0 or o.lane == self.lane) then
            if o.lane == 0 then
                if self.shield==0 then self:hurt(self.damage) end
            elseif o.color == 0 then
                self:hit()
            else
                local base = ({ 10, 25, 50 })[o.color]
                self.b.life = self.b.life + base + self:rand(base)
                self.b:refresh()
            end
            table.remove(self.objects, i)
        elseif o.y > 245 then
            table.remove(self.objects, i)
        end
    end
end
function Trial:magic()
    self.cooldown = self.cooldown - 1
    if self.wait <= 0 then
        table.insert(self.objects, { color = self:rand(3) + 1, x = 78, speed = 5 + self:rand(5) })
        self.wait = 25 + self:rand(20)
    end
    for _, ball in ipairs(self.objects) do
        ball.x = ball.x + ball.speed
    end
    for _, ball in ipairs(self.objects) do
        if ball.speed < 0 then
            for _, other in ipairs(self.objects) do
                if other.speed > 0 and not other.dead and other.x >= ball.x then
                    if other.color == ball.color then
                        other.dead = true
                        self.wait = self.wait + 50
                    end
                    ball.dead = true
                    break
                end
            end
            if not ball.dead and ball.x <= 78 then
                if ball.color ~= 2 and ball.color ~= self.ward then
                    self:hit()
                else
                    self:hurt(self.damage)
                end
                ball.dead = true
            end
        end
    end
    for i = #self.objects, 1, -1 do
        local obj = self.objects[i]
        if obj.x > 450 and not obj.dead then
            self:hurt(self.damage)
            obj.dead = true
        end
        if obj.dead then table.remove(self.objects,i) end
    end
end
function Trial:step()
    self.frame = self.frame + 1
    if self.kind~=4 then self.wait=self.wait-1 end
    if self.flash > 0 then
        self.flash = self.flash - 1
        if self.flash==0 then self.view:setText("HitRight","") end
    end
    if self.kind == 1 then
        updateBoxes(self)
    elseif self.kind == 2 then
        if self.wave then
            self.power = self.power + 2 + math.ceil((self.b.unit.hp - self.b.hp) * 8 / self.b.unit.hp)
            if self.power >= 100 then
                self.wave = nil
                self:hurt(self.damage)
                self.wait = 19
            end
        elseif self.wait <= 0 then
            self.power = 0
            self.wave = self:rand(3) + 1
        end
    elseif self.kind == 3 then
        if self.wait <= 0 then
            self:hurt(self.damage)
            self:sequence()
        end
    elseif self.kind == 4 then
        self:sword()
    elseif self.kind == 5 then
        if self.wait <= 0 then
            self.wait = 11
            if #self.objects < 8 and self:rand(100) < 50 then
                local x, y = 45 + self:rand(200), 30 + self:rand(94)
                for _, obj in ipairs(self.objects) do
                    if math.abs(obj.x-x)<30 and math.abs(obj.y-y)<30 then return end
                end
                table.insert(self.objects, {
                    x = x,
                    y = y,
                    color = 1 + self:rand(3),
                    count = 1 + self:rand(2),
                    life = 130 + self:rand(20),
                })
            end
        end
        for i = #self.objects, 1, -1 do
            local obj = self.objects[i]
            obj.life = obj.life - 1
            if obj.life <= 0 then
                self:hurt(self.damage)
                table.remove(self.objects, i)
            end
        end
    elseif self.kind == 6 then
        self:road()
    elseif self.kind == 7 then
        self:magic()
    else
        if self.wait <= 0 then
            table.insert(self.objects, { x = 24 + self:rand(190), y = 10, color = self:rand(7) + 1 })
            self.wait = 25
        end
        for i = #self.objects, 1, -1 do
            local gem = self.objects[i]
            gem.y = gem.y + 2
            if gem.y >= 200 then
                self:hurt(self.damage)
                table.remove(self.objects, i)
            end
        end
    end
end
function Trial:tick(dt)
    self.elapsed = self.elapsed + dt * 26
    local redraw = false
    while self.elapsed >= 1 do
        self.elapsed = self.elapsed - 1
        if self.b.hp > 0 and self.b.life > 0 then
            self:step()
        else
            -- Finish the last burst without accepting further input or damage.
            self.frame = self.frame + 1
        end
        redraw = true
    end
    if redraw then self:draw() end
end
local function hideTail(c, prefix, n, last)
    for i = n + 1, last do
        c[prefix .. i]:setVisible(false)
    end
end
-- Flash origin, strip frame size and surviving part height are distinct.
-- Frame 4 starts the break, 10 starts the shot, and 24 applies damage.
local function drawSword(t)
    local c = t.c
    local x = laneX(t.lane)
    local gripFrame = t.shooting > 0 and 24 - t.shooting or t.stun > 0 and 10 - t.stun or 1
    clip(c.Grip, (gripFrame - 1) * 153, 0, 153, 323)
    move(c.Grip, x - 76, GRIP_Y - 271)
    c.Aim:setVisible(t.aim ~= nil and t.shooting == 0)
    if t.aim then
        clip(c.Aim, (t.frame % 9) * 27, 0, 27, 190)
        move(c.Aim, laneX(t.aim) - 13, 17)
    end
    local height = 0
    local visible = t.stun > 0 and t.brokenParts or t.assembled
    for i, shape in ipairs(parts) do
        local part = t.view:requireControl("Joined" .. i)
        ---@cast part Engine.Image
        local frame = t.stun > 0 and 10 - t.stun or 1
        part:setVisible(i <= visible and t.shooting == 0)
        if i <= visible then
            clip(part, (frame - 1) * shape[1], 0, shape[1], shape[2])
            move(part, x - shape[3], GRIP_Y - height - shape[5])
            height = height + shape[4]
        end
    end
    for i, obj in ipairs(t.objects) do
        local shape = parts[obj.color] or ice
        local frame = obj.broken and 4 + t.frame - obj.broken or 1
        local offset = math.max(0, math.ceil(shape[5] - obj.y + 2))
        if offset < shape[2] and frame <= 9 then
            local part = t:art(
                "Drop" .. i, "Part" .. obj.color, (frame - 1) * shape[1], offset, shape[1], shape[2] - offset
            )
            move(part, laneX(obj.lane) - shape[3], obj.y - shape[5] + offset)
        else
            t.view:requireControl("Drop" .. i):setVisible(false)
        end
    end
    hideTail(c, "Drop", #t.objects, 5)
    local join = t.join
    c.SwordJoin:setVisible(join ~= nil and t.frame - join.frame < 6)
    if join and t.frame - join.frame < 6 then
        clip(c.SwordJoin, (t.frame - join.frame) * 85, 0, 85, 85)
        move(c.SwordJoin, join.x - 42, join.y - 42)
    end
    local hit = t.frame - t.hitFrame
    c.SwordFlash:setVisible(hit < 10)
    if hit<10 then clip(c.SwordFlash,hit*160,0,160,257) end
end
local function drawBoxes(t)
    for i, box in ipairs(t.objects) do
        local x = 59 + (i - 1) * 70
        local age = box.ready and t.frame - box.ready or -1
        local function layer(name, width, frame, size)
            local image = t.view:requireControl(name .. i)
            ---@cast image Engine.Image
            image:setVisible(frame ~= nil)
            if frame==nil then return end
            clip(image, frame * width, 0, width, width)
            if size then
                scale(image, size / width)
                move(image, x - size / 2, 52 - size / 2)
            end
            return image
        end
        -- Original innerbox has a 40% alpha multiplier, even after its
        -- 10-frame white-to-orange tween has stopped.
        local inner = layer("Target", 61, box.target and math.min(9, age - 2), box.target)
        if inner then inner:setColour(sf.Color.new(255,255,255,102)) end
        layer("Open", 115, age >= 0 and age < 8 and age or nil)
        layer("Trace", 81, age >= 8 and age < 33 and math.min(23, age - 8) or nil)
        layer("Box", 81, box.size and 0, box.size)
        local elapsed = box.success and t.frame - box.success
        layer("Pop", 115, elapsed and elapsed < 7 and elapsed or nil)
    end
    local f = t.frame - t.hitFrame
    t.c.BoxFlash:setVisible(f < 10)
    if f<10 then clip(t.c.BoxFlash,f*256,0,256,128) end
end

function Trial:draw()
    local c = self.c
    local kind = self.kind
    if self.lastHP ~= self.b.life then
        self.lastHP = self.b.life
        self.view:setText("TrialLife", "HP " .. self.lastHP)
    end
    if kind == 1 then
        drawBoxes(self)
    elseif kind == 2 then
        for i = 1, 3 do
            local wave = self.view:requireControl("Wave" .. i)
            wave:setVisible(i == self.wave)
            if i == self.wave then
                local factor = math.max(.1, self.power / 100)
                scale(wave, factor)
                move(wave, 113 - 112 * factor, 47 - 54 * factor)
            end
        end
    elseif kind == 3 then
        for i, color in ipairs(self.objects) do
            local size = i == 1 and 34 or 16
            self:rune("Ball" .. i, color, i == 1 and 22 or 48 + ((i - 2) % 6) * 29, i <= 7 and 25 or 55, size)
        end
        hideTail(c, "Ball", #self.objects, 13)
        c.Time:setSize(sf.Vector2f.new(195 * self.wait / self.timeLimit, 4))
    elseif kind == 4 then
        drawSword(self)
    elseif kind == 5 then
        for i, obj in ipairs(self.objects) do
            local bomb = self:art("Bomb" .. i, ({ "RuneRed", "RuneGreen", "RuneBlue" })[obj.color], 0, 0, 58, 57)
            move(bomb, obj.x - 27, obj.y - 30)
            self.view:setText("Fuse" .. i, tostring(obj.count))
            local fuse = self.view:requireControl("Fuse" .. i)
            fuse:setVisible(true)
            move(fuse, obj.x - 4, obj.y - 5)
        end
        hideTail(c, "Bomb", #self.objects, 8)
        hideTail(c, "Fuse", #self.objects, 8)
    elseif kind == 6 then
        local x = 124 + (self.lane - 2) * 50
        move(c.RoadHero, x - 16, 211)
        c.Bubble:setVisible(self.shield > 0)
        move(c.Bubble, x - 51, 176)
        for i, obj in ipairs(self.objects) do
            local beam = obj.lane == 0
            local file = beam and "Beam" or obj.color == 0 and "Rock" or "Bottle" .. obj.color
            local w, h = beam and 130 or obj.color == 0 and 34 or 19, beam and 45 or obj.color == 0 and 38 or 27
            local image = self:art("RoadObj" .. i, file, 0, 0, w, h)
            move(image, 124 + (beam and 0 or obj.lane - 2) * 50 - w / 2, obj.y - h / 2)
            image:setVisible(obj.y > h / 2)
        end
        hideTail(c, "RoadObj", #self.objects, 18)
    elseif kind == 7 then
        for _, i in ipairs({ 1, 3 }) do
            c["Ward" .. i]:setVisible(i == self.ward)
            scale(c["Ward" .. i], .45)
            move(c["Ward" .. i], 35, 28)
        end
        for i, b in ipairs(self.objects) do
            self:rune("Shot" .. i, b.color, b.x, 59, 22)
        end
        hideTail(c, "Shot", #self.objects, 20)
    else
        for i, g in ipairs(self.objects) do
            local image = self:art("Gem" .. i, "TrialArt8", 268, 30 + (g.color - 1) * 32, 20, 20)
            move(image, g.x - 10, g.y - 10)
        end
        hideTail(c, "Gem", #self.objects, 16)
        for i, n in ipairs(self.combo) do
            local stone = self:art("Socket" .. i, "TrialArt8", 295, 29 + (n == 1 and 0 or n == 2 and 96 or 64), 19, 21)
            move(stone, i * 30 - 12, 222)
        end
        hideTail(c, "Socket", #self.combo, 3)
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
        wait = 10,
        combo = {},
        damage = b.unit.atk,
        bonus = scores[kind],
        flash = 0,
        stun = 0,
        shooting = 0,
        impact = 0,
        brokenParts = 0,
        hitFrame = -10,
        timeLimit = 600,
        lane = kind == 6 and 2 or 1,
        length = 0,
        assembled = 0,
        nextPart = 1,
        shield = 0,
        cooldown = 0,
    }, Trial)
    if kind == 1 then
        game.objects = { {}, {}, {} }
    elseif kind == 3 then
        game:sequence()
    elseif kind == 7 then
        game.ward = game:rand(2) == 0 and 1 or 3
        game.wait = 1
    end
    b.c["Trial" .. kind]:setVisible(true)
    b.c.TrialHint:setVisible(true)
    b.c.TrialEffects:setVisible(kind == 1 or kind == 4)
    b.view:setText("DamageShadow", "")
    b.view:setText("TrialDamage", "")
    if kind == 4 then
        -- The three controls on the sword panel replace the HUD relics.
        for i = 1, 3 do
            b.scene._playerHUD.ui.controls["Relic" .. i]:setVisible(false)
        end
    end
    local pad = Input.getInputHintDevice() == Engine.InputHintDevice.Gamepad
    local hint = pad and ((kind == 4 or kind == 6) and "XX_PAD_MOVE" or "XX_PAD_KEYS") or "XX_TRIAL" .. kind
    b.view:setText("TrialBack", Locale.GetContent("XX_TRIAL_BACK"))
    b.view:setText("HintText", Locale.GetContent(hint))
    b.view.view:reflow()
    move(b.c.TrialHint, 175, kind == 4 and 66 or 386)
    game:draw()
    return game
end
return Silver
