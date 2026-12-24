-- Explicit opt-in test entry. Isolated from normal launches.
local Engine = require("Engine")
local Teleporter = require("Source.MapActors.Teleporter")
local Logging = require("Global.Utils.Logging")
local function expect(actual, expected, label)
    assert(actual == expected, string.format("%s expected %s, got %s", label, tostring(expected), tostring(actual)))
end
local Review = {}
local function actor(scene, tag)
    return assert(scene:getGameMap():getActorByTag(tag), tag)
end
local function touch(scene, tag)
    local target = actor(scene, tag)
    local event = Class.isInstance(target, Teleporter) and "onOverlap" or "onCollision"
    Engine.Actor.BlueprintEvent(target, Engine.Actor, event, { other = { scene.player } })
end
local function dismiss(scene)
    local count = 0
    while scene.tower.mode and count < 30 do
        scene.tower:finish(true)
        count = count + 1
        asyncio.sleep(0.04)
    end
    assert(count < 30)
    return count
end
function Review.Run(scene, capture)
    local mode = os.getenv("XX2_TEST")
    if mode ~= "smoke" then
        local tests = require("Source.XX2.Scenarios")
        return tests.Run(scene, capture, touch, dismiss, mode)
    end
    local t = scene.tower
    touch(scene, "M1_8_2_h2")
    asyncio.sleep(0.2)
    capture("Talk")
    local first = dismiss(scene)
    touch(scene, "M1_8_2_h2")
    asyncio.sleep(0.2)
    capture("Again")
    local second = dismiss(scene)
    Logging.info("Elder: %d + %d", first, second)
    expect(first, 8, "first visit")
    expect(second, 1, "second visit")
    for _, key in ipairs({ "Blade", "Guard", "Trophy", "Help" }) do
        t:open(key)
        asyncio.sleep(0.18)
        capture(key)
        t:finish(true)
    end
    asyncio.sleep(0.2)
    scene:openMenu()
    asyncio.sleep(0.4)
    capture("Menu")
    Logging.info("XX2 smoke OK")
end
return Review
