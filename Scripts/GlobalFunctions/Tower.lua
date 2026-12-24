-- Project-specific pins shared by the tower event graphs. No per-actor mixins.
local Tower = {}

local function context()
    return require("GlobalFunctions.Context")
end
local function scene()
    return context().RequireSceneMap()
end
local function owner()
    return context().RequireGraphParent()
end
local function state()
    return scene().inst:getVariables()
end
function Tower.Field(key)
    return (assert(owner().payload[key], key))
end
function Tower.Store(key, value)
    owner().payload[key] = value
end
function Tower.Minus(a, b)
    return a - b
end
function Tower.Plus(a, b)
    return a + b
end
function Tower.Times(a, b)
    return a * b
end
function Tower.CeilDiv(a, b)
    return (a + b - 1) // b
end
function Tower.Min(a, b)
    return math.min(a, b)
end
function Tower.Max(a, b)
    return math.max(a, b)
end
function Tower.Less(a, b)
    return a < b
end
function Tower.Pick(test, yes, no)
    if test then return yes end
    return no
end
function Tower.Flag(key)
    return state()[key] and 0 or 1
end
function Tower.SetFlag(key)
    state()[key] = true
end
function Tower.Give(item, count)
    scene().player:addItem(item, count)
end
function Tower.Add(field, delta)
    local v = state()
    if field == "HP" and (delta == 150 or delta == 400) and scene().player.attributes.HP < 300 then
        Tower.Prize("g4")
    end
    if v[field] ~= nil then
        v[field] = v[field] + delta
        if field=="maxcharge" then v.charge=math.min(v.charge,v.maxcharge) end
    else
        scene().player:addAttr(field, delta)
    end
end
function Tower.Clear(status)
    state()[status] = false
end
function Tower.PayKey(key)
    local player = scene().player
    if not player:hasItem(key) then return 1 end
    player:removeItem(key, 1)
    return 0
end
function Tower.DoorReady(code)
    if code=="s1" then return Tower.Flag(owner():getMapTag()) end
    local cell = owner():getMapCell()
    for _, dx in ipairs({ -1, 1 }) do
        for _, actor in ipairs(scene():getGameMap():getActorsAt(cell.x + dx, cell.y + 1)) do
            if actor~=scene().player and not actor:isDestroyed() then return 1 end
        end
    end
    return 0
end
function Tower.DoorSound()
    local system = require("Source.System")
    system.PlaySE(system.GetConfigValue("Audio", "gateSE"))
end
function Tower.EnterTile(x, y)
    local player = scene().player
    player:setMapPosition(sf.Vector2f.new(x, y))
    scene():getGameMap():updateActorOccupancy(player)
end
function Tower.Remove()
    scene():recordDestroyedActor(owner())
    owner():destroy()
end
function Tower.Travel(step)
    local current = scene()
    local cell = owner():getMapCell()
    local floor = assert(tonumber((assert(current.inst:getCurrentMapPath()):match("M(%d+)"))))
    if floor + step > 10 then
        current.tower:notice("{XX_END}")
        return
    end
    local actions = require("Source.XX2.Actions")
    actions.Sound(3914)
    current.xxDestination = { map = "M" .. (floor + step) .. ".json", x = cell.x, y = cell.y }
    current.player:setMoveEnabled(false)
end
function Tower.Say(speaker, text, face)
    local current = scene()
    return current.tower:message(speaker, text, face)
end
function Tower.Ask(text)
    return scene().tower:ask(text)
end
function Tower.Prize(key)
    scene().tower:award(key)
end
function Tower.NotifyPickup(itemID, text)
    scene().tower:notice(text, "XX2." .. itemID)
end
function Tower.Shop(kind)
    return scene().tower:shop(owner(), kind)
end
return Tower
