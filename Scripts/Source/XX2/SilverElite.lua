-- The four title-only trials share the battle's provisional HP and score.
-- Resolve contacts at exact source ticks. Draw the fraction of the next
-- step separately so render-rate rounding never triggers an early hit.
local Actions = require("Source.XX2.Actions")
local Elite = {}
local rate = 26

local function move(obj, x, y)
    obj:setPosition(sf.Vector2f.new(x, y))
end
local function remove(canvas, anim)
    if anim and not anim:isFinished() then canvas:removeAnim(anim) end
end
local function loop(canvas, anim, clip, x, y, fps)
    -- Cast and sidestep audio can outlast the last visible frame. Restore
    -- the idle pose while leaving the sound on the native canvas to finish.
    if not anim or anim:isFinished() or fps and anim:getFrameIndex() >= math.floor(anim:getVisualDuration() * fps) - 1 then
        return Actions.Play(canvas, clip, x, y)
    end
    move(anim, x, y)
    return anim
end
local function hideTail(c, prefix, n, last)
    for i = n + 1, last do
        c[prefix .. i]:setVisible(false)
    end
end
local function timer(bar, x, y, fraction)
    bar:setVisible(fraction > 0)
    if fraction > 0 then
        bar:setScale(sf.Vector2f.new(1, fraction))
        move(bar, x, y)
    end
end
local function bombTarget(t)
    local origin = t.c.Combat:getPosition()
    local portrait = t.c.EnemyArt:getPosition()
    return origin.x + portrait.x + 16, origin.y + portrait.y + 16
end
local function runnerX(t)
    return 124 + (t.lane - 2) * 50
end

function Elite.hurt(t, damage)
    t:flashPanel("Hurt")
    local origin = t.c["Trial" .. t.kind]:getPosition()
    if t.kind == 5 then
        t.b:playStrike("BombBurst", origin.x + t.blastX, origin.y + t.blastY, false, damage)
    elseif t.kind == 6 then
        t.b:playStrike("FieldFire", origin.x + runnerX(t), origin.y + 226, false, damage)
    elseif t.kind == 7 then
        t.b:playStrike("FieldFire", origin.x + 464, origin.y + 59, false, damage)
    else
        t.b:animate("g47", false, false, damage)
    end
end
function Elite.hit(t, damage)
    if t.kind == 5 then
        local x, y = bombTarget(t)
        t.b:playStrike("BombBurst", x, y, true, damage)
    else
        t.b:animate(t.kind == 8 and "g47" or "g46", true, false, damage)
    end
end

-- Bombs are reserved in spawn order. A pulse takes five ticks to reach
-- the fuse. The final pulse launches the bomb at the enemy portrait.
local shooters = { 58, 146, 231 }
local function pressBomb(t, color)
    local x = assert(shooters[color])
    for _, bomb in ipairs(t.objects) do
        if bomb.color == color and bomb.count > 0 and t.frame >= bomb.ready then
            bomb.count = bomb.count - 1
            local sprite = Actions.Play(t.c.Trial5, "BombShot" .. color, x, 151)
            t.shots[#t.shots + 1] = { bomb = bomb, start = t.frame, sprite = sprite, x = x }
            t:playCue("Press", "BombCue" .. color)
            return
        end
    end
    t.blastX, t.blastY = x, 151
    t:hurt(t.damage)
end

local function addBomb(t)
    local x, y
    for _ = 1, 20 do
        x, y = 27 + t:rand(200), 27 + t:rand(100)
        local clear = true
        for _, bomb in ipairs(t.objects) do
            if math.abs(bomb.x - x) < 36 and math.abs(bomb.y - y) < 34 then clear = false end
        end
        if clear then break end
        x = nil
    end
    if not x then return end
    local full = math.floor(t.b.hp / t.b.unit.hp + .5)
    local color = 1 + t:rand(3)
    local count = 3 - 2 * full + t:rand(2)
    local life = 70 + 60 * full + t:rand(20)
    local sprite = Actions.Play(t.c.BombField, "BombSpawn" .. color, x, y)
    t.objects[#t.objects + 1] = {
        x = x,
        y = y,
        color = color,
        count = count,
        remaining = count,
        ready = t.frame + 11,
        life = life,
        sprite = sprite,
    }
end

local function stepBombs(t)
    if t.wait <= 0 then
        t.wait = 11
        if #t.objects < 8 and t:rand(100) < 70 - 20 * math.floor(t.b.hp / t.b.unit.hp + .5) then
            addBomb(t)
        end
    end
    for i = #t.shots, 1, -1 do
        local shot = t.shots[i]
        local bomb = shot.bomb
        if bomb.expired or t.frame - shot.start >= 5 then
            remove(t.c.Trial5, shot.sprite)
            table.remove(t.shots, i)
            if not bomb.expired then
                Actions.Play(t.c.Trial5, "BombContact" .. bomb.color, bomb.x, bomb.y)
                bomb.remaining = bomb.remaining - 1
                if bomb.remaining == 0 then
                    remove(t.c.BombField, bomb.sprite)
                    remove(t.c.BombField, bomb.spark)
                    bomb.sprite = nil
                    bomb.fired = t.frame
                end
            end
        end
    end
    for i = #t.objects, 1, -1 do
        local bomb = t.objects[i]
        if bomb.fired then
            if t.frame - bomb.fired >= 15 then
                remove(t.c.TrialEffects, bomb.sprite)
                table.remove(t.objects, i)
                t:hit()
            end
        elseif t.frame - bomb.ready > bomb.life then
            -- Timer 1096 decrements to zero, then detonates on the following tick.
            bomb.expired = true
            remove(t.c.BombField, bomb.sprite)
            remove(t.c.BombField, bomb.spark)
            table.remove(t.objects, i)
            t.blastX, t.blastY = bomb.x, bomb.y
            t:hurt(t.damage)
        end
        if t.b.hp <= 0 or t.b.life <= 0 then break end
    end
end

local function drawBombs(t)
    local visible = 0
    for _, bomb in ipairs(t.objects) do
        local age = t.frame + t.elapsed - bomb.ready
        if bomb.fired then
            local f = math.min(1.0, (t.frame + t.elapsed - bomb.fired) / 15)
            local origin = t.c.Trial5:getPosition()
            local x, y = origin.x + bomb.x, origin.y + bomb.y
            local tx, ty = bombTarget(t)
            -- Acceleration is three source pixels per tick squared.
            bomb.sprite = loop(
                t.c.TrialEffects, bomb.sprite, "BombReady" .. bomb.color, x + (tx - x) * f,
                y + (ty - y) * f - 337.5 * f * (1 - f)
            )
        elseif age >= 0 then
            bomb.sprite = loop(t.c.BombField, bomb.sprite, "BombReady" .. bomb.color, bomb.x, bomb.y)
            visible = visible + 1
            bomb.spark = loop(t.c.BombField, bomb.spark, "BombSpark", bomb.x + 10, bomb.y - 16)
            local label = t.c["Fuse" .. visible]
            label:setVisible(true)
            t.view:setText("Fuse" .. visible, tostring(bomb.remaining))
            move(label, bomb.x + 6, bomb.y + 1)
            timer(t.c["BombTime" .. visible], bomb.x - 17, bomb.y + 15, 1 - age / bomb.life)
        end
    end
    hideTail(t.c, "Fuse", visible, 8)
    hideTail(t.c, "BombTime", visible, 8)
    for _, shot in ipairs(t.shots) do
        local f = (t.frame + t.elapsed - shot.start) / 5
        move(shot.sprite, shot.x + (shot.bomb.x - shot.x) * f, 151 + (shot.bomb.y - 151) * f)
    end
end

-- The ice shield lasts through its seven-frame opening and the 25-tick
-- meter. Moving away cancels it immediately, even while it is opening.
local function releaseShield(t)
    if t.shield <= 0 then return end
    remove(t.c.Trial6, t.bubble)
    Actions.Play(t.c.Trial6, "RoadShieldEnd", runnerX(t), 226)
    t.shield, t.bubble = 0, nil
end
function Elite.steer(t, lane)
    releaseShield(t)
    remove(t.c.RoadRunner, t.runner)
    local clip = lane < t.lane and "RoadLeft" or "RoadRight"
    t.runner, t.runRate = Actions.Play(t.c.RoadRunner, clip, 124 + (lane - 2) * 50, 226)
end
local function shield(t)
    if t.shield > 0 then return end
    t.bubble = Actions.Play(t.c.Trial6, "RoadShield", runnerX(t), 226)
    t.shield = 32
end
local function roadSpeed(frame)
    return 5 + math.max(0, frame - 1) / 300
end
local function addRoadRow(t)
    if t:rand(100) < 30 then
        t.objects[#t.objects + 1] = { lane = 0, y = -50, height = 45 }
        return
    end
    local tracks = { 1, 2, 3 }
    local count = 1 + t:rand(3)
    local row = {}
    local rocks, potions = 0, 0
    for _ = 1, count do
        local lane = table.remove(tracks, 1 + t:rand(#tracks))
        if t:rand(100) < 20 and potions < 2 then
            row[lane] = t:rand(100) < 10 and 3 or t:rand(100) < 40 and 2 or 1
            potions = potions + 1
        elseif rocks < 2 then
            row[lane] = 0
            rocks = rocks + 1
        end
    end
    -- Sprite 3300 chooses lanes from all three, but its placement loop only
    -- visits the first 'count' slots. A short row can therefore be empty.
    for lane = 1, count do
        local color = row[lane]
        if color ~= nil then
            t.objects[#t.objects + 1] = { lane = lane, y = -50, color = color, height = color == 0 and 38 or 27 }
        end
    end
end
local function stepRoad(t)
    if t.shield == 1 then releaseShield(t) end
    if t.shield > 0 then t.shield = t.shield - 1 end
    if t.wait <= 0 then
        t.wait = 11 + t:rand(30)
        if t:rand(100) < 60 + t:rand(20) then addRoadRow(t) end
    end
    -- Each obstacle takes its first step on the tick when it is placed.
    local dy = roadSpeed(t.frame)
    t.scroll = (t.scroll + dy) % 32
    for i = #t.objects, 1, -1 do
        local obj = t.objects[i]
        obj.y = obj.y + dy
        if obj.y + obj.height >= 206 and obj.y <= 222 and (obj.lane == 0 or obj.lane == t.lane) then
            if obj.lane == 0 then
                if t.shield <= 0 and not obj.spent then
                    t:hurt(t.damage)
                    obj.spent = true
                end
            elseif obj.color == 0 then
                Actions.Play(t.c.Trial6, "Battle_g46", runnerX(t), 226)
                t:hit()
                table.remove(t.objects, i)
            else
                local base = assert(({ 10, 25, 50 })[obj.color])
                local heal = base + t:rand(base)
                t.b.life = t.b.life + heal
                t.b:refresh()
                t.view:showRecovery("RoadHeal" .. t.lane, heal)
                Actions.Play(t.c.Trial6, "Battle_g45", runnerX(t), 226)
                table.remove(t.objects, i)
            end
        elseif obj.y > 244 then
            remove(t.c.RoadTrack, obj.sprite)
            table.remove(t.objects, i)
        end
        if t.b.hp <= 0 or t.b.life <= 0 then break end
    end
end
local function drawRoad(t)
    local x = runnerX(t)
    local offset = roadSpeed(t.frame + 1) * t.elapsed
    move(t.c.RoadScroll, -12, -269 + (t.scroll + offset) % 32)
    t.runner = loop(t.c.RoadRunner, t.runner, "RoadRun", x, 226, t.runRate)
    timer(t.c.ShieldTime, x - 44, 243, math.min(1, (t.shield - t.elapsed) / 25))
    local visible = 0
    for _, obj in ipairs(t.objects) do
        if obj.lane == 0 then
            obj.sprite = loop(t.c.RoadTrack, obj.sprite, "RoadFire", 3, obj.y + offset)
        else
            visible = visible + 1
            local art = obj.color == 0 and "Rock" or "Bottle" .. obj.color
            local w = obj.color == 0 and 34 or 19
            local image = t:art("RoadObj" .. visible, art, 0, 0, w, obj.height)
            move(image, 21 + (obj.lane - 1) * 50 - w / 2, obj.y + offset)
        end
    end
    hideTail(t.c, "RoadObj", visible, 18)
end

-- Only countering the purple projectile delays the caster. A mismatched
-- player shot is consumed but the incoming projectile continues travelling.
local function cast(t, color)
    if t.cast then return end
    remove(t.c.MageActors, t.hero)
    t.hero, t.castRate = Actions.Play(t.c.MageActors, "MageCast" .. color, 464, 59)
    t.cast = { color = color, release = t.frame + math.floor(Actions.Tag(t.hero, "shoot") * rate + .5) }
end
local function fire(t, color, enemy)
    local x = enemy and 81 or ({ 449, 414, 439 })[color]
    local y = not enemy and color == 1 and 82 or 59
    local speed = enemy and 5 + t:rand(5) or -13
    local prefix = enemy and "Mage" or "Hero"
    local sprite = Actions.Play(t.c.Trial7, prefix .. "Shot" .. color, x, y)
    local launch = t.frame + math.floor(Actions.Tag(sprite, "travel") * rate + .5)
    t.objects[#t.objects + 1] = {
        x = x,
        y = y,
        speed = speed,
        color = color,
        prefix = prefix,
        sprite = sprite,
        launch = launch,
    }
end
local function extinguish(t, ball)
    ball.dead = true
    remove(t.c.Trial7, ball.sprite)
    Actions.Play(t.c.Trial7, ball.prefix .. "Contact" .. ball.color, ball.x, ball.y)
end
local function stepMagic(t)
    if t.cast and t.frame >= t.cast.release then
        fire(t, t.cast.color, false)
        t.cast = nil
    end
    if t.wait <= 0 and t:rand(100) < 30 then
        local r = t:rand(9)
        fire(t, r >= 4 and 2 or r % 2 == 0 and 1 or 3, true)
        t.wait = 11
    end
    for _, ball in ipairs(t.objects) do
        if t.frame >= ball.launch then ball.x = ball.x + ball.speed end
    end
    for _, ball in ipairs(t.objects) do
        if ball.speed < 0 and t.frame >= ball.launch then
            ---@type { x: number, color: integer } | nil
            local first
            for _, other in ipairs(t.objects) do
                if other.speed > 0 and not other.dead and (not first or first.x < other.x) then first = other end
            end
            if first and ball.x < first.x then
                extinguish(t, ball)
                if ball.color == first.color then
                    extinguish(t, first)
                    if first.color == 2 then
                        -- wait counts the next roll as well as its cooldown.
                        t.wait = math.max(t.wait, 1) + 20 + math.floor(30 * t.b.hp / t.b.unit.hp + .5)
                        t:flashPanel("Delay")
                    end
                end
            elseif ball.x <= 78 then
                extinguish(t, ball)
                if t.frame >= t.raise and ball.color ~= 2 and ball.color ~= t.ward then
                    t:hit()
                    remove(t.c.MageWard, t.wall)
                    Actions.Play(t.c.MageWard, "MageDrop" .. t.ward, 68, 59)
                    t.ward, t.wait = t:rand(2) == 0 and 1 or 3, 0
                    t.wall = nil
                    t.raise = t.frame + 4
                else
                    t:hurt(t.damage)
                end
            end
        end
        if t.b.hp <= 0 or t.b.life <= 0 then break end
    end
    for i = #t.objects, 1, -1 do
        local ball = t.objects[i]
        if not ball.dead and ball.speed > 0 and ball.x > 454 and t.b.hp > 0 and t.b.life > 0 then
            extinguish(t, ball)
            t:hurt(t.damage)
        end
        if ball.dead then table.remove(t.objects, i) end
    end
end
local function drawMagic(t)
    local c = t.c.MageActors
    t.mage = loop(c, t.mage, "MageStand", 68, 59)
    if t.frame >= t.raise then
        if not t.wall then
            t.wall = Actions.Play(t.c.MageWard, "MageRaise" .. t.ward, 68, 59)
        else
            t.wall = loop(t.c.MageWard, t.wall, "MageWall" .. t.ward, 68, 59)
        end
    end
    t.hero = loop(c, t.hero, "MageHero", 464, 59, t.castRate)
    for _, shot in ipairs(t.objects) do
        local offset = t.frame + 1 >= shot.launch and shot.speed * t.elapsed or 0
        move(shot.sprite, shot.x + offset, shot.y)
    end
end

-- The third slot's light triggers synthesis. Matching recipes launch a
-- projectile towards the oldest matching gem, not an instant hit.
local recipes = { ["210"] = 1, ["102"] = 2, ["003"] = 3, ["030"] = 4, ["111"] = 5, ["021"] = 6, ["300"] = 7 }
local function insert(t, color)
    if #t.combo >= 3 then return end
    t.combo[#t.combo + 1] = color
    local slot = #t.combo
    local name = "SlotGem" .. slot
    t.view:setProperty(name, "texture", "/Game/Assets/System/XX2/Trial/Slot" .. color .. ".png")
    t.c[name]:setVisible(true)
    t:playCue("Insert", "SlotShine" .. slot)
    local light = Actions.Play(t.c.Trial8, "GemLight" .. color, 23 + (#t.combo - 1) * 31, 232)
    if #t.combo == 3 then t.release = t.frame + math.floor(Actions.Tag(light, "release") * rate + .5) end
end
local function shoot(t)
    local counts = { 0, 0, 0 }
    for _, i in ipairs(t.combo) do
        counts[i] = counts[i] + 1
    end
    t.combo, t.release = {}, nil
    for i = 1, 3 do
        t.c["SlotGem" .. i]:setVisible(false)
        t:stopCue("SlotShine" .. i)
    end
    local color = recipes[table.concat(counts)]
    if not color then
        Actions.Play(t.c.Trial8, "GemFail", 7.5, 219.5)
        t:hurt(t.damage)
        return
    end
    local target
    for _, gem in ipairs(t.objects) do
        if not gem.speed and gem.color == color and not gem.targeted then
            target = gem
            target.targeted = true
            break
        end
    end
    local x = target and target.x + t:rand(8) - 4 or 14 + t:rand(190)
    t.objects[#t.objects + 1] = { color = color, x = x, y = 195, speed = 35, target = target }
    t:playCue("Synthesis", "GemSweep")
    Actions.Play(t.c.Trial8, "GemShoot", x + 8, 202)
end
local function stepGems(t)
    -- s8_gem moves on its second frame. New shots keep their full initial
    -- speed for the first step, and y == 200 is still inside the field.
    local moving = #t.objects
    for _, gem in ipairs(t.objects) do
        gem.y = gem.y + (gem.speed and -gem.speed or 2)
    end
    if t.release and t.frame >= t.release then shoot(t) end
    if t.wait <= 0 then
        local ratio = t.b.hp / t.b.unit.hp
        if t:rand(100) < 90 - math.floor(50 * ratio + .5) then
            t.objects[#t.objects + 1] = { x = 14 + t:rand(190), y = -10, color = t:rand(7) + 1 }
        end
        t.wait = 6 + math.floor(20 * ratio + .5)
    end
    for i = moving, 1, -1 do
        local g = t.objects[i]
        if g.speed then
            g.speed = g.speed - 3
            if g.target and not g.target.broken and g.y - g.speed < g.target.y then
                g.y = g.target.y + 10
                g.target.broken, g.broken = true, true
                t:hit()
            elseif g.y < 10 then
                g.broken = true
                t:hurt(t.damage)
            end
        elseif not g.broken and g.y > 200 then
            g.broken = true
            t:hurt(t.damage)
        end
        if g.broken then
            remove(t.c.GemField, g.sprite)
            Actions.Play(t.c.Trial8, "GemBreak", g.x + 8, g.y + 3)
            table.remove(t.objects, i)
        end
    end
end
local function drawGems(t)
    for _, gem in ipairs(t.objects) do
        local prefix = gem.speed and "GemThrown" or "GemStone"
        local offset = (gem.speed and -gem.speed or 2) * t.elapsed
        gem.sprite = loop(t.c.GemField, gem.sprite, prefix .. gem.color, gem.x, gem.y + offset)
    end
end

function Elite.begin(t)
    t.shots = {}
    -- Only the bomb timer is present on frame 1. The other three timers
    -- enter on frame 2, including the warrior's initial 25-count delay.
    t.wait = t.kind == 5 and 1 or t.kind == 8 and 27 or 2
    if t.kind == 6 then
        t.scroll = 0
    elseif t.kind == 7 then
        t.ward = t:rand(2) == 0 and 1 or 3
        t.raise = 2
        t.view:playAnimation("Caster", "MageActors")
    end
end
function Elite.press(t, value)
    if t.kind == 5 then
        pressBomb(t, value)
    elseif t.kind == 6 then
        shield(t)
    elseif t.kind == 7 then
        cast(t, value)
    else
        insert(t, value)
    end
end
local steps = { [5] = stepBombs, [6] = stepRoad, [7] = stepMagic, [8] = stepGems }
local draws = { [5] = drawBombs, [6] = drawRoad, [7] = drawMagic, [8] = drawGems }
function Elite.step(t)
    steps[t.kind](t)
end
function Elite.draw(t)
    draws[t.kind](t)
end
return Elite
