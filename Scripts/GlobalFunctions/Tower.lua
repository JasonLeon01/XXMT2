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
function Tower.LevelAtLeast(level)
    return scene().player.attributes.LEVEL >= level and 0 or 1
end
local function newActor(path, tag, x, y)
    local Data = require("Global.Data")
    local actor = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2." .. path:gsub("/", "."), tag))
    actor:setMapPosition(sf.Vector2f.new(x, y))
    return actor
end
function Tower.Place(kind, x, y)
    local catalog = require("Source.XX2.Catalog")
    local current = scene()
    local actor = newActor(assert(catalog.spawn[kind]), "XX2_" .. kind, x, y)
    current:getGameMap():spawnActor(actor, "default")
    current:recordAddedActor(actor)
    current:clearFloorMapPreviewCache()
end
-- The two rewritten floors use ordinary saved terrain and actor changes, so the
-- teleporter, saves and live maps all resolve the same physical floor.
function Tower.Rebuild(map)
    local catalog = require("Source.XX2.Catalog")
    local current = scene()
    local inst = current.inst
    local change = catalog.rebuild[map]
    local path = map .. ".json"
    for _, tag in ipairs(change.remove) do
        inst:recordDestroyedActorTag(path, tag)
    end
    for _, tile in ipairs(change.tiles) do
        inst:recordTerrainDestruction(path, "floor", sf.Vector2i.new(tile[1], tile[2]), tile[3])
    end
    for _, item in ipairs(change.add) do
        inst:recordAddedActor(path, newActor(item[3], item[4], item[1], item[2]), "default")
    end
    if map == "M1" then state().princessHP = 500 end
    current:clearFloorMapPreviewCache()
end
function Tower.ClearDragon()
    local current = scene()
    for _, actor in ipairs(current:getGameMap():getAllActors()) do
        local tag = actor:getMapTag() or ""
        if tag:match("^M17_%d+_%d+_w%d+$") or tag == "M17_3_6_f5" then
            current:recordDestroyedActor(actor)
            actor:destroy()
        end
    end
    current:clearFloorMapPreviewCache()
end
function Tower.Clear(status)
    state()[status] = false
end
-- d5 opens on contact only when both cells below the gate are clear.
function Tower.GuardsCleared()
    local current = scene()
    local cell = owner():getMapCell()
    for _, dx in ipairs({ -1, 1 }) do
        for _, actor in ipairs(current:getGameMap():getActorsAt(cell.x + dx, cell.y + 1)) do
            if actor ~= current.player and actor:getCollisionEnabled() and not actor:isDestroyed() then return 1 end
        end
    end
    return 0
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
function Tower.Lava()
    local current = scene()
    local cell = owner():getMapCell()
    Tower.EnterTile(cell.x, cell.y)
    local player = current.player
    player:setAttr("HP", math.max(0, player.attributes.HP - 50))
    current._playerHUD:refresh()
    current.tower:burn(cell)
end
function Tower.Travel(step)
    local current = scene()
    local cell = owner():getMapCell()
    local floor = assert(tonumber((assert(current.inst:getCurrentMapPath()):match("M(%d+)"))))
    if floor + step > 25 or floor + step < 1 then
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
function Tower.MessageBox(text)
    return scene().tower:notice(text)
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
