-- Automated playthrough using a recorded input path. No map jumps or stat edits.
local Log = require("Global.Utils.Logging")
local Core = require("GlobalCore")
local Save = require("Source.Save")
local Path = require("Source.XX2.Walk")
local Play = {}
local pause = asyncio.sleep
local function untilTrue(predicate, context)
    for _ = 1, 220 do
        if predicate() then return end
        pause(0)
    end
    error("timeout " .. context)
end
local direction = { l = { -1, 0 }, r = { 1, 0 }, u = { 0, -1 }, d = { 0, 1 } }
local purchase = { a = "ATK", d = "DEF", h = "HP", L = "LEVEL" }
function Play.Run(scene, cap, _touch, dismiss)
    local p, t, w = scene.player, scene.tower, scene._windows
    local path = os.getenv("XX2_OUT")
    Core.TimeManager.setSpeed(10)
    local function name()
        return scene.inst:getCurrentMapPath():gsub(".json$", "")
    end
    local function issue(i, cmd)
        local c = p:getMapCell()
        return i .. ": " .. cmd .. " @ " .. name() .. " " .. c.x .. "," .. c.y .. " HP=" .. p.attributes.HP .. " state="
            .. tostring(t.mode)
    end
    local function shop()
        return w._windowAttrShop:get()
    end
    local function snapshot()
        local n = name()
        Log.info(
            "XX2 walk %s HP=%d ATK=%d DEF=%d EXP=%d GOLD=%d kills=%d", n, p.attributes.HP, p.attributes.ATK,
            p.attributes.DEF, p.attributes.EXP, p.attributes.GOLD, p.xx.kills
        )
        if n == "M10" or n == "M7" or n == "M5" then
            local slot = path .. "/Walk" .. n .. ".json"
            Save.SaveGame(slot, scene.inst)
            local reloaded = assert(Save.LoadGame(slot))
            assert(reloaded:getPlayer().attributes.ATK == p.attributes.ATK)
            cap("Walk" .. n)
        end
    end
    local seen = {}
    snapshot()
    for i, cmd in ipairs(Path) do
        if purchase[cmd] then
            untilTrue(function () return shop():getActive() end, issue(i, cmd))
            assert(shop():purchaseAttribute(purchase[cmd]), issue(i, cmd))
            if not purchase[Path[i + 1]] then
                shop():closeByCancel()
                pause(.48)
            end
        elseif cmd == "@gold" then
            pause(.25)
            assert(scene:showShopRecords(), issue(i, cmd))
            pause(.5)
            w:onShopRecordConfirm("M3.json", "M3_7_8_h6")
            pause(.5)
        else
            local steps, kind = cmd:match("(%a+):(%w+)")
            local before = name()
            assert(steps and kind, cmd)
            for j = 1, #steps do
                local v = assert(direction[steps:sub(j, j)])
                local start = p:getMapCell()
                untilTrue(function () return not p:isMoving() and p:getMoveEnabled() end, issue(i, cmd))
                local success = p:MapMove(sf.Vector2i.new(v[1], v[2]))
                if j < #steps or kind == "f3" or kind == "f6" or kind == "f5" then
                    assert(success, issue(i, cmd) .. " move #" .. j)
                    untilTrue(function () return not p:isMoving() end, issue(i, cmd))
                    local dest = p:getMapCell()
                    assert(dest.x == start.x + v[1] and dest.y == start.y + v[2], issue(i, cmd))
                end
            end
            if kind:sub(1, 1) == "m" then
                local fight = assert(t.fight, issue(i, cmd))
                local turns = 0
                while fight.state == "playing" and turns < 180 do
                    if fight.combo == 0 and fight.atk > fight.unit.defense
                        and fight.ki > 0 and fight.atk - fight.unit.defense < fight.hp
                        and fight.fatigue < 18 then
                        fight:command(1)
                    end
                    fight:tick(2)
                    turns = turns + 1
                end
                assert(fight.state == "win", issue(i, cmd) .. " enemy=" .. fight.hp)
                fight:tick(.31)
                assert(not t.fight and not t.mode, issue(i, cmd))
            elseif kind == "s1" then
                t:open("Door")
                assert(t.mode == "Door", issue(i, cmd))
                t:finish(true)
                local v = assert(direction[steps:sub(-1)])
                p:MapMove(sf.Vector2i.new(v[1], v[2]))
            elseif kind:sub(1, 1) == "f" and kind ~= "f5" and kind ~= "f3" and kind ~= "f6" then
                untilTrue(function () return name() ~= before end, issue(i, cmd))
                pause(.7)
                snapshot()
            elseif kind:sub(1, 1) == "i" then
                assert(scene.inst:getCachedNewItem("XX2." .. kind), issue(i, cmd))
                if seen[kind] then
                    assert(not t.mode, issue(i, cmd))
                else
                    assert(t.mode == "Tip", issue(i, cmd))
                    seen[kind] = true
                    dismiss(scene)
                end
            elseif t.mode then
                dismiss(scene)
            end
            if kind == "s1" or kind:sub(1, 1) == "d" then
                local delta = assert(direction[steps:sub(-1)])
                local cell = p:getMapCell()
                local target = sf.Vector2i.new(cell.x + delta[1], cell.y + delta[2])
                untilTrue(function () return scene:getGameMap():isPassable(p, target) end, issue(i, cmd))
            end
            pause(0)
        end
    end
    assert(name() == "M10")
    Log.info("XX2 natural main route complete with %d inputs", #Path)
    Core.TimeManager.setSpeed(1)
end
return Play
