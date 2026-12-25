-- The eight Flash symbols have independent timelines. Keep all state on this
-- encounter, including its random stream and provisional damage.
local Engine = require("Engine")
local Actions = require("Source.XX2.Actions")
local Kings = require("Source.XX2.SlimeKings")
local Input = Engine.Input
local K = sf.Keyboard.Key
local Silver = {}
---@class Source.XX2.Trial
local Trial = {}
Trial.__index = Trial
local keys = { "BoxKey", "WaveKey", "BallKey", "SwordKey", "BombKey", "RoadKey", "MagicKey", "GemKey" }
---@type integer[]
local scores = { 500, 750, 1000, 250, 4000, 5000, 2000, 3000 }
---@type string[]
local recipe = { "210", "102", "003", "030", "111", "021", "300" }
-- Width, height, X registration, added blade length, Y registration.
---@type [integer, integer, integer, integer, integer][]
local parts = { { 9, 10, 4, 10, 10 }, { 9, 10, 4, 10, 10 }, { 9, 10, 4, 10, 10 }, { 9, 5, 4, 5, 5 } }
local ice = { 21, 37, 10, 37, 37 }
-- Native bounds of the seven transparent gem symbols (recipe order).
---@type [integer, integer][]
local gemSize = { { 18, 18 }, { 15, 16 }, { 15, 15 }, { 17, 17 }, { 19, 18 }, { 15, 15 }, { 19, 19 } }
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
    if self.kind <= 3 or self.kind == 4 and value == self.damage then
        if self.kind == 1 then
            Actions.Play(self.c.Trial1, "BoxFlash", 130, 66)
        elseif self.kind == 3 then
            Actions.Play(self.c.Trial3, "KingFlash", 113.5, 65)
        elseif self.kind == 4 then
            Actions.Play(self.c.Trial4, "SwordFlash", 82, 130.5)
        end
        self.flash = 0
        b:animate(self.kind == 4 and "g27" or self.kind == 3 and "g16" or "g17", false, false, value)
    else
        self.flash = 12
        self.view:setText("HitRight", "-" .. value)
        if self.kind == 5 then
            Actions.Sound("explode")
        elseif self.kind == 6 or self.kind == 7 then
            Actions.Sound("burn")
        elseif self.kind == 8 then
            Actions.Sound("gemHit")
        end
    end
end
function Trial:hit()
    local b = self.b
    local damage = b.v.swordCharm and b.hp or 1
    b.hp = math.max(0, b.hp - damage)
    b:refresh()
    if self.kind <= 4 then
        b:animate(self.kind == 4 and "g18" or self.kind == 2 and "g17" or "g15", true, false, damage)
    elseif self.kind == 5 then
        Actions.Sound("explode")
    elseif self.kind == 8 then
        Actions.Sound("gemHit")
    else
        Actions.Sound("strike")
    end
end
function Trial:finish()
    local canvas = self.view:requireControl("Trial" .. self.kind)
    ---@cast canvas Engine.Canvas
    canvas:clearAnims()
    self.c.Aim:clearAnims()
    self.c.WaveArea:clearAnims()
    self.c.BallPool:clearAnims()
    canvas:setVisible(false)
    self.c.TrialEffects:setVisible(false)
    self.view:setText("HitLeft", "")
    self.view:setText("HitRight", "")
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
    if self.kind == 6 then
        if self.shield > 0 then Actions.Sound("shieldOff") end
        Actions.Sound("runner")
    end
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
        Actions.Play(trial.c.Trial1, "BoxWin", box.x, 52)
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
            if box.size <= 10 then
                box.ready, box.target, box.size = nil, nil, nil
                t:hurt(t.damage)
            end
        elseif box.ready then
            local age = t.frame - box.ready
            if age == 2 then
                box.target = 20 + t:rand(40)
                local target = Actions.Play(t.c.Trial1, "BoxTarget", box.x, 52)
                target:setColor(sf.Color.new(255, 255, 255, 102))
                scale(target, box.target / 61)
            elseif age == 8 then
                Actions.Play(t.c.Trial1, "BoxTrace", box.x, 52)
            end
            if age==33 then box.size=81 end
        elseif t.frame % 2 == 1 and t:rand(100) < 3 + 17 * t.b.hp / t.b.unit.hp then
            box.ready = t.frame
            Actions.Play(t.c.Trial1, "BoxOpen", box.x, 52)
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
    elseif kind == 4 or kind == 6 then
        if value ~= 2 then
            self:steer(math.max(1, math.min(self.lane + value - 2, kind == 4 and 5 or 3)))
        elseif kind == 4 then
            if self.aim == self.lane and self.shooting == 0 then
                local beam = Actions.Play(self.c.Trial4, "SwordShoot", laneX(self.lane) + .5, GRIP_Y - 109.5)
                self.shooting = math.floor(Actions.Tag(beam, "impact") * 26 + .5)
                self.c.Aim:clearAnims()
                self.guide = nil
            end
        elseif self.shield == 0 then
            Actions.Sound("shieldOn")
            self.shield = 8
        end
    elseif kind == 5 then
        for i, bomb in ipairs(self.objects) do
            if bomb.color == value then
                Actions.Sound("blast")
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
            Actions.Sound("spell" .. value)
            table.insert(self.objects, { color = value, x = 450, speed = -338 })
            self.cooldown = 7
        end
    elseif kind == 8 then
        Actions.Sound("slot")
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
            -- A valid combination fires even if there is no matching target.
            local valid = table.contains(recipe, code)
            Actions.Sound(valid and "shoot" or "explode")
            if valid then Actions.Sound("breakGem") end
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
                if self.assembled==4 then self.aim=self:rand(5)+1 end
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
                self.c.Aim:clearAnims()
                self.guide = nil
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
function Trial:road()
    if self.shield == 1 then Actions.Sound("shieldOff") end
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
        local color = self:rand(3) + 1
        Actions.Sound("cast" .. color)
        table.insert(self.objects, { color = color, x = 78, speed = 26 * (5 + self:rand(5)) })
        self.wait = 25 + self:rand(20)
    end
    for _, ball in ipairs(self.objects) do
        if ball.speed < 0 then
            for _, other in ipairs(self.objects) do
                if other.speed > 0 and not other.dead and other.x >= ball.x then
                    Actions.Sound("counter" .. ball.color)
                    if other.color == ball.color then
                        Actions.Sound("impact" .. other.color)
                        other.dead = true
                        self.wait = self.wait + 50
                    end
                    ball.dead = true
                    break
                end
            end
            if not ball.dead and ball.x <= 78 then
                Actions.Sound("counter" .. ball.color)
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
            Actions.Sound("impact" .. obj.color)
            self:hurt(self.damage)
            obj.dead = true
        end
        if obj.dead then table.remove(self.objects,i) end
    end
end
local function timeline(self)
    self.frame = self.frame + 1
    if self.kind~=4 then self.wait=self.wait-1 end
    if self.flash > 0 then
        self.flash = self.flash - 1
        if self.flash==0 then self.view:setText("HitRight","") end
    end
    if self.kind == 1 then
        updateBoxes(self)
    elseif self.kind == 2 or self.kind == 3 then
        Kings.step(self)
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
                Actions.Sound("bomb")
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
            if gem.y >= 200 then
                Actions.Sound("breakGem")
                self:hurt(self.damage)
                table.remove(self.objects, i)
            end
        end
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
    elseif kind == 6 or kind == 8 then
        local speed = kind == 6 and 130 or 52
        for _, item in ipairs(t.objects) do
            item.y = item.y + speed * dt
        end
    elseif kind == 7 then
        for _, shot in ipairs(t.objects) do
            shot.x = shot.x + shot.speed * dt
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
    c.Aim:setVisible(t.aim ~= nil and t.shooting == 0)
    if t.aim and t.shooting == 0 then
        move(c.Aim, laneX(t.aim) - 13, 17)
        if not t.guide or t.guide:isFinished() then
            t.guide = Actions.Play(c.Aim, "SwordAim", 13.5, 95)
        end
    end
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
        target:setVisible(box.size ~= nil)
        outer:setVisible(box.size ~= nil)
        if box.size then
            scale(target, box.target / 61)
            target:setColour(sf.Color.new(255, 255, 255, 102))
            move(target, box.x - box.target / 2, 52 - box.target / 2)
            scale(outer, box.size / 81)
            move(outer, box.x - box.size / 2, 52 - box.size / 2)
        end
    end
end

function Trial:draw()
    local c = self.c
    local kind = self.kind
    if kind == 1 then
        drawBoxes(self)
    elseif kind == 2 or kind == 3 then
        Kings.draw(self)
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
            ---@type [integer, integer]
            local size = assert(gemSize[g.color])
            local image = self:art("Gem" .. i, "TrialGem" .. g.color, 0, 0, size[1], size[2])
            move(image, g.x - size[1] / 2, g.y - size[2] / 2)
        end
        hideTail(c, "Gem", #self.objects, 16)
        for i, n in ipairs(self.combo) do
            self:art("Socket" .. i, "TrialSlot" .. n, 0, 0, 13, 18)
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
        timeLimit = 600,
        lane = kind == 6 and 2 or 1,
        length = 0,
        assembled = 0,
        nextPart = 1,
        shield = 0,
        cooldown = 0,
    }, Trial)
    if kind == 1 then
        game.objects = { { x = 59 }, { x = 129 }, { x = 199 } }
    elseif kind == 2 or kind == 3 then
        Kings.begin(game)
    elseif kind == 7 then
        game.ward = game:rand(2) == 0 and 1 or 3
        game.wait = 1
    end
    b.c["Trial" .. kind]:setVisible(true)
    b.c.TrialEffects:setVisible(kind <= 4)
    b.view:setText("DamageShadow", "")
    b.view:setText("TrialDamage", "")
    if kind == 4 then
        -- The three controls on the sword panel replace the HUD relics.
        for i = 1, 3 do
            b.scene._playerHUD.ui.controls["Relic" .. i]:setVisible(false)
        end
    end
    game:draw()
    return game
end
return Silver
