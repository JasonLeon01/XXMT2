local Log = require("Global.Utils.Logging")
local Save = require("Source.Save")
local Test = {}
function Test.Run(scene, cap)
    local t = scene.tower
    local pause = asyncio.sleep
    local function sample(key, frame, name)
        -- Sample by elapsed time so a 120 or 144 Hz display cannot exhaust the wait early.
        for _ = 1, 400 do
            local anim = t.unlock
            local current = anim and math.floor(anim.animation:getFrameIndex() * 26 / anim.rate + .5) + 1 or 0
            if anim and anim.key == key and current >= frame then
                assert(current < frame + 6)
                cap(name)
                Log.info("XX2 %s frame %d %s", key, current, name)
                return
            end
            pause(.02)
        end
        error(name)
    end
    t:showTip("Test")
    t:award("n18")
    t:award("n18")
    t:award("g2")
    pause(.3)
    assert(not t.c.Unlock:getVisible())
    t:finish(true)
    sample("g2", 12, "Flash")
    sample("g2", 27, "Rays")
    assert(t.c.UnlockName:getString() == "「大难不死」")
    sample("g2", 60, "Medal")
    t:award("n26")
    local path = os.getenv("XX2_OUT") .. "/pending.json"
    Save.SaveGame(path, scene.inst)
    sample("g2", 97, "Fade")
    sample("n26", 52, "Sword")
    sample("n18", 55, "Flight")
    pause(2.2)
    assert(not t.c.Unlock:getVisible() and #scene.inst:getVariable("pendingAwards") == 0)
    scene:applyLoadedGame(assert(Save.LoadGame(path)))
    pause(.4)
    sample("n26", 44, "Restore")
    Log.info("XX2 achievement timeline passed")
end
return Test
