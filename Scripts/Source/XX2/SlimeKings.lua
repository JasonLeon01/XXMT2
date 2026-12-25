-- Sprite 3195 holds the growing wave on frames 21/22. Its two result
-- timelines reach the impact on frame 35 (fail) or frame 54 (success).
local Actions = require("Source.XX2.Actions")
local Kings = {}
local function show(image, visible)
    image:setVisible(visible)
    return visible
end
local function startWave(t)
    t.waveStart, t.wave, t.answer, t.power = t.frame, nil, nil, 0
    t.pulse, t.waveClip = nil, nil
    t.c.Trial2:clearAnims()
    t.c.WaveArea:clearAnims()
    Actions.Sound("wave")
end
local function answer(t, won)
    t.answer, t.won, t.wave = t.frame, won, nil
    t.c.WaveArea:clearAnims()
    local result = Actions.Play(t.c.Trial2, won and "KingReturn" or "KingMiss", 114, 125.5)
    t.strikeAt = math.floor(Actions.Tag(result, "impact") * 26 + .5)
    t.restartAt = math.floor(result:getVisualDuration() * 26 + .5)
end
local function stepWave(t)
    if t.answer then
        local age = t.frame - t.answer
        if age == t.strikeAt then
            if t.won then
                t:hit()
            else
                t:hurt(t.damage)
            end
        elseif age >= t.restartAt then
            startWave(t)
        end
        return
    end
    local age = t.frame - t.waveStart
    if age == 2 then
        Actions.Play(t.c.Trial2, "KingIntro", 115.5, 95.5)
    elseif age == 16 then
        t.c.Trial2:clearAnims()
        t.wave = t:rand(3) + 1
        t.growth = (2 + math.ceil((t.b.unit.hp - t.b.hp) * 8 / t.b.unit.hp)) * 13
    elseif age == 17 then
        Actions.Sound("pulse")
        t.waveClip = Actions.Play(t.c.WaveArea, "KingWave" .. t.wave, 116, 6)
        t.waveClip:setColor(sf.Color.new(255, 255, 255, 153))
    elseif t.power >= 100 then
        answer(t, false)
    end
end
---@type [number, number][]
local buttons = { { 33, 97 }, { 115, 107 }, { 194, 97 } }
---@type [number, number][]
local offsets = { { -.25, 56.6 }, { -1.25, 59.3 }, { 0, 35 } }
local function drawWave(t)
    if not t.wave or not t.waveClip then return end
    local s = t.power / 100
    local origin = assert(offsets[t.wave])
    t.waveClip:setScale(sf.Vector2f.new(s, s))
    t.waveClip:setPosition(sf.Vector2f.new(116 + origin[1] * s, 6 + origin[2] * s))
    if t.power >= 30 and not t.pulse then
        local button = assert(buttons[t.wave])
        t.pulse = Actions.Play(t.c.WaveArea, "KingPulse" .. t.wave, button[1], button[2])
    end
end

-- Sprite 3198 keeps five commands visible. Remaining commands have neutral
-- dots travelling in the opposite direction below the rolling balls.
local function fill(t)
    for i = #t.balls + 1, math.min(5, #t.objects) do
        t.balls[i] = { x = 200 + (i - 1) * 40, angle = 0, color = t.objects[i] }
    end
end
local function sequence(t)
    t.objects, t.balls, t.reserve = {}, {}, {}
    for i = 1, 7 + t:rand(7) do
        t.objects[i] = t:rand(3) + 1
        if i > 5 then
            t.reserve[i - 5] = { x = -15 * (i - 6), angle = 0 }
        end
    end
    fill(t)
    -- The timer script executes once per two timeline frames.
    t.timeLimit = 2 * math.max(100, math.floor(600 * t.b.hp / t.b.unit.hp))
    t.wait = t.timeLimit
end
local function retire(t)
    local ball = table.remove(t.balls, 1)
    if ball and ball.x < 232 then
        Actions.Play(t.c.BallPool, "KingBurst", ball.x + 30, 34)
    end
    local dot = table.remove(t.reserve, 1)
    if dot then
        table.insert(t.leaving, dot)
        if #t.leaving>8 then table.remove(t.leaving,1) end
    end
end
local function pressQueue(t, value)
    if t.objects[1] ~= value then
        t:hurt(t.damage)
        return
    end
    retire(t)
    table.remove(t.objects, 1)
    if #t.objects == 0 then
        t:hit()
        if t.b.hp>0 then sequence(t) end
    else
        fill(t)
    end
end
local function stepQueue(t)
    if t.wait <= 0 then
        while #t.balls > 0 or #t.reserve > 0 do
            retire(t)
        end
        t:hurt(t.damage)
        if t.b.life>0 then sequence(t) end
    end
end

-- Removing one seventh of the remaining distance every two frames gives
-- this continuous decay. Each pixel travelled rotates the ball one degree.
local function roll(ball, target, portion)
    local dx = (target - ball.x) * portion
    ball.x = ball.x + dx
    ball.angle = ball.angle + dx
end
local function rollQueue(t, dt)
    local portion = 1 - (6 / 7) ^ (13 * dt)
    for i, ball in ipairs(t.balls) do
        roll(ball, (i - 1) * 40, portion)
    end
    for i, dot in ipairs(t.reserve) do
        roll(dot, 200 - (i - 1) * 15, portion)
    end
    for i = #t.leaving, 1, -1 do
        local dot = t.leaving[i]
        roll(dot, 250, portion)
        if dot.x>=224 then table.remove(t.leaving,i) end
    end
end
local lines = { "Reserve", "Leaving" }
local function drawQueue(t)
    local c = t.c
    for i = 1, 5 do
        local ball = t.balls[i]
        local image = c["Ball" .. i]
        if show(image, ball ~= nil) then
            local id = "Ball" .. i
            if t.textures[id] ~= tostring(ball.color) then
                t.view:setProperty(id, "texture", "/Game/Assets/System/XX2/KingBall" .. ball.color .. ".png")
                t.textures[id] = tostring(ball.color)
            end
            image:setOrigin(sf.Vector2f.new(20, 20))
            image:setPosition(sf.Vector2f.new(29 + ball.x, 34))
            image:setRotation(ball.angle)
        end
    end
    for i = 1, 8 do
        for _, prefix in ipairs(lines) do
            local dot = (prefix == "Reserve" and t.reserve or t.leaving)[i]
            local icon = c[prefix .. i]
            if show(icon, dot ~= nil) then
                icon:setOrigin(sf.Vector2f.new(5, 5))
                icon:setPosition(sf.Vector2f.new(14 + dot.x, 63))
                icon:setRotation(dot.angle)
            end
        end
    end
    if not t.timer or t.timer:isFinished() then
        t.timer = Actions.Play(c.Trial3, "KingTimer", 15, 83)
        t.timer:setOrigin(sf.Vector2f.new(0, 3))
    end
    t.timer:setScale(sf.Vector2f.new(math.max(0, (t.wait - t.elapsed) / t.timeLimit), 1))
end

function Kings.begin(t)
    if t.kind == 2 then
        startWave(t)
    else
        t.leaving = {}
        sequence(t)
    end
end
function Kings.press(t, value)
    if t.kind == 2 then
        if t.wave then answer(t,t.wave==value) end
    else
        pressQueue(t, value)
    end
end
function Kings.advance(t, dt)
    if t.kind == 2 then
        if t.wave and t.frame-t.waveStart>=17 then t.power=math.min(100,t.power+t.growth*dt) end
    else
        rollQueue(t, dt)
    end
end
function Kings.step(t)
    if t.kind == 2 then
        stepWave(t)
    else
        stepQueue(t)
    end
end
function Kings.draw(t)
    if t.kind == 2 then
        drawWave(t)
    else
        drawQueue(t)
    end
end
return Kings
