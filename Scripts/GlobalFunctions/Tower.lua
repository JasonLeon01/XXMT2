-- Project-specific pins shared by the tower event graphs. No per-actor mixins.
local Tower = {}
local Item = require("Enums.GeneralData.Item")
local Inventory = require("Source.XX2.Inventory")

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
function Tower.OpenTool(mode, slot)
    scene().tower:open(mode, nil, slot > 0 and slot or nil)
end
function Tower.CheckBooks(mode)
    local player = scene().player
    for _, book in ipairs(require("Source.XX2.Skills").books(mode)) do
        if not player:hasItem(book.item) then return end
    end
    Tower.Prize(mode == "Blade" and "n7" or "n8")
end
function Tower.Add(field, delta)
    local v = state()
    if field == "HP" and (delta == 150 or delta == 400) and scene().player.attributes.HP < 300 then
        Tower.Prize("g4")
    end
    if v[field] ~= nil then
        v[field] = v[field] + delta
        if field=="princessDef" and v.princessDef>260 then Tower.Prize("n23") end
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
function Tower.JoinPrincess()
    local v = state()
    v.princess = true
    v.princessHP = 500
    scene()._playerHUD:refresh()
end

-- The top floor changes off-screen after the king is defeated.
function Tower.Rebuild(map)
    local catalog = require("Source.XX2.Catalog")
    local current = scene()
    local inst = current.inst
    local change = catalog.rebuild[map]
    local path = map .. ".json"
    for _, tag in ipairs(change.remove) do
        -- Returning immediately after the mage must not remove the princess.
        if tag ~= "M25_6_10_h9" or inst:getVariable("princess") then
            inst:recordDestroyedActorTag(path, tag)
        end
    end
    for _, tile in ipairs(change.tiles) do
        inst:recordTerrainDestruction(path, "floor", sf.Vector2i.new(tile[1], tile[2]), tile[3])
    end
    for _, item in ipairs(change.add) do
        inst:recordAddedActor(path, newActor(item[3], item[4], item[1], item[2]), "default")
    end
    current:clearFloorMapPreviewCache()
end
function Tower.DragonReady()
    local v = state()
    if v.dragonTransformed or v.dragonDead then return 1 end
    local map = scene():getGameMap()
    for _, dragon in ipairs(map:getActorsAt(2, 4)) do
        if dragon:getMapTag() == "M17_3_5_m2" and not dragon:isDestroyed() then return 0 end
    end
    return 1
end

local function clearDragonTiles(transform)
    local current = scene()
    local remove = transform and "M17_3_5_m2" or "M17_3_6_f5"
    for _, actor in ipairs(current:getGameMap():getAllActors()) do
        local tag = actor:getMapTag() or ""
        if tag:match("^M17_[234]_[345]_w%d+$") or tag == remove then
            current:recordDestroyedActor(actor)
            actor:destroy()
        end
    end
    current:clearFloorMapPreviewCache()
end
-- Each successor has a new persistent tag so removing its predecessor
-- cannot remove the new actor when a save is restored.
function Tower.Drop(code)
    local current = scene()
    local old = owner()
    local cell = old:getMapCell()
    ---@type string | nil
    local folder = ({ i = "Items", m = "Enemies", s = "Doors" })[code:sub(1, 1)]
    local path = code == "f4" and "Events/BP_Lava" or assert(folder) .. "/BP_" .. code
    local replacement = newActor(path, assert(old:getMapTag()) .. "_" .. code, cell.x, cell.y)
    current:getGameMap():spawnActor(replacement, "default")
    current:recordAddedActor(replacement)
    current:clearFloorMapPreviewCache()
end
local function place(path, tag, x, y)
    local current = scene()
    local obj = newActor(path, tag, x, y)
    current:getGameMap():spawnActor(obj, "default")
    current:recordAddedActor(obj)
    current:clearFloorMapPreviewCache()
end
local function floorAt(x, y, id)
    require("GlobalFunctions.Scene").DestroyTerrain("floor", sf.Vector2i.new(x, y), id)
end
function Tower.SlimePresent()
    return scene():getGameMap():getActorByTag("R25_1_3_m33") and 0 or 1
end
function Tower.RevealSlimeExit()
    local current = scene()
    for _, tag in ipairs({ "R25_1_3_m33", "R25_1_4_f5" }) do
        local actor = current:getGameMap():getActorByTag(tag)
        if actor then
            current:recordDestroyedActor(actor)
            actor:destroy()
        end
    end
    floorAt(0, 0, 0)
    floorAt(0, 1, 0)
    place("Events/BP_SlimeExit", "R25_1_1_f10", 0, 0)
end
function Tower.HolyWater()
    local player = scene().player
    player:addAttr("HP", math.floor((player.attributes.HP + 1) / 2))
    Tower.Prize(state().achievements.n28 and "n29" or "n28")
end
function Tower.CheckRelics(complete)
    return Inventory.HasRelics(scene().player, complete) and 0 or 1
end
function Tower.Relic()
    if Inventory.HasRelics(scene().player, true) then Tower.Prize("n6") end
end
function Tower.Attune(kind)
    state().blessing = kind
end
function Tower.Orb(kind)
    local current = scene()
    for i, pos in ipairs({ { 10, 5 }, { 0, 5 }, { 5, 10 } }) do
        if i ~= kind then
            local other = current:getGameMap():getActorByTag("X7_" .. (pos[1] + 1)
                    .. "_" .. (pos[2] + 1)
                    .. "_i" .. (i + 24))
            if other then
                current:recordDestroyedActor(other)
                other:destroy()
            end
            floorAt(pos[1], pos[2], 16)
        end
    end
end
function Tower.Forge()
    local pos = owner():getMapCell()
    place("Items/BP_i14", "X16_2_6_i14", pos.x - 4, pos.y + 5)
end
function Tower.IceReward()
    if state().frozenDrop == owner():getMapTag() then
        state().frozenDrop = nil
        Tower.Drop("i40")
    end
end
function Tower.ClearPoisonDragon()
    local current = scene()
    for _, part in ipairs(current:getGameMap():getAllActors()) do
        if (part:getMapTag() or ""):match("^X5_%d+_%d+_w%d+$") then
            current:recordDestroyedActor(part)
            part:destroy()
        end
    end
    current:clearFloorMapPreviewCache()
end
function Tower.Spread(code)
    local current = scene()
    local map = current:getGameMap()
    local tile = owner():getMapCell()
    local tag = assert(owner():getMapTag())
    local x, y = tag:match("^X%d+_(%d+)_(%d+)_")
    local col, row = assert(tonumber(x)), assert(tonumber(y))
    local path = code == "s4" and "Doors/BP_s4" or "Events/BP_Lava"
    for j = -1, 1 do
        for i = -1, 1 do
            local pos = sf.Vector2i.new(tile.x + i, tile.y + j)
            if i == 0 and j == 0 then
                Tower.Drop(code)
            elseif col + i >= 1 and col + i <= 11
                and row + j >= 1 and row + j <= 11
                and map:getTerrainTile("floor", pos) == 0 and #map:getActorsAt(pos.x, pos.y) == 0 then
                place(path, tag .. "_" .. (i + 1) .. (j + 1) .. "_" .. code, pos.x, pos.y)
            end
        end
    end
end
function Tower.ClearOctopus()
    local current = scene()
    for _, part in ipairs(current:getGameMap():getAllActors()) do
        if (part:getMapTag() or ""):match("^R11_%d+_%d+_w2[2-9]$") then
            current:recordDestroyedActor(part)
            part:destroy()
        end
    end
    current:clearFloorMapPreviewCache()
end
function Tower.FaceBook(welcome, rescue)
    return scene().tower:openBook(welcome, rescue)
end
function Tower.SilverGuide(rest)
    return scene().tower:openSilverGuide(rest)
end
function Tower.EnterCave()
    require("Source.XX2.SilverChallenge").EnterCave(scene())
end
function Tower.EnterSilverFloor()
    require("Source.XX2.SilverChallenge").Step(scene())
end
function Tower.DescendSilver()
    require("Source.XX2.SilverChallenge").Descend(scene())
end
function Tower.RestoreCaveHP()
    local v = state()
    local run = assert(v.silver)
    scene().player:setAttr("HP", assert(run.entryHP))
    v.silver = nil
end
function Tower.SilverResult()
    local Locale = require("Source.Locale.Core")
    return scene().tower:notice(string.format(Locale.GetContent("XX_SILVER_RESULT"), state().bonus or 0))
end
function Tower.Rescue()
    if state().rescues>=3 then return end
    state().rescues = state().rescues + 1
    scene().player:addAttr("HP", 1000)
end
function Tower.ClearDragon()
    clearDragonTiles(false)
end

function Tower.DragonTiles(phase)
    local catalog = require("Source.XX2.Catalog")
    local current = scene()
    local map = current:getGameMap()
    if phase == "gold" then clearDragonTiles(true) end
    map:beginActorBatch()
    for _, entry in ipairs(catalog.dragon[phase]) do
        local actor = newActor(entry[3], entry[4], entry[1], entry[2])
        map:spawnActor(actor, "default", false)
        current:recordAddedActor(actor)
    end
    map:endActorBatch()
    map:initialiseActorsAndComponents()
    current:clearFloorMapPreviewCache()
end
function Tower.Clear(status)
    local v = state()
    v[status] = false
    if status=="poison" then v.poisonLoss=0 end
    if status == "weak" then
        v.weakAtk, v.weakDef = 0, 0
    end
    if status == "poison" or status == "weak" then scene()._playerHUD:refresh() end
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
function Tower.RemoveOnMap(mapPath, tag)
    local current = scene()
    current.inst:recordDestroyedActorTag(mapPath, tag)
    current:clearFloorMapPreviewCache()
end
function Tower.Remove()
    scene():recordDestroyedActor(owner())
    owner():destroy()
end
function Tower.ActivateVaultPoint()
    local current, marker = scene(), owner()
    local inst, cell = current.inst, marker:getMapCell()
    local position = sf.Vector2u.new(cell.x, cell.y)
    ---@cast position sf.Vector2u
    inst:recordTelepoint(assert(inst:getCurrentMapPath()), position, assert(marker:getMapTag()))
    current:clearFloorMapPreviewCache()
    if not inst:hasTriggeredTutorial("VaultPoint") then
        inst:recordTriggeredTutorial("VaultPoint")
        current:cancelAutoPath()
        current.tower:showVaultNotice(cell)
    end
end
function Tower.Lava()
    local current = scene()
    local cell = owner():getMapCell()
    local player = current.player
    local icy = player:hasItem(Item.TowerIceCharm)
    player:setAttr("HP", math.max(0, player.attributes.HP - (icy and 10 or 50)))
    if icy then Tower.Remove() end
    current._playerHUD:refresh()
    current.tower:burn(cell)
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
function Tower.FlightSupplies()
    local player = scene().player
    return player:getItemCount(Item.KEY_B) >= 3 and player:getItemCount(Item.TowerDoorSpell) >= 4 and 0 or 1
end
function Tower.SpiritFlame()
    local v = state()
    if v.ki < 5 then
        v.ki = v.ki + 1
    else
        v.charge = v.maxcharge
    end
end
function Tower.Ending()
    local core = require("GlobalCore")
    local Ending = require("Source.Scenes.SceneEnding")
    core.SceneManager.setScene(Ending.new())
end
function Tower.Shop(kind)
    return scene().tower:shop(owner(), kind)
end
return Tower
