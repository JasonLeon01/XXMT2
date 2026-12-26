local Engine = require("Engine")
local MotaEventKey = require("Enums.MotaEventKey")
local MapGameInstance = require("Source.MapGameInstance")
local GameInstanceShops = require("Source.Utils.GameInstance.Shops")
local MapPath = require("Global.Utils.MapPath")
---@type string[]
local palaceMaps = require("Source.Configs.RegionDict").Palace

---@class (partial) Source.GameInstance.GameInstance
local GameInstance = {
    EnableShopRecord = true,
}

local function initMagic(v)
    v.princessDef = v.princessDef or 100
    v.MagicPrice = v.MagicPrice or 50
    v.rescues = v.rescues or 0
    -- Actor conditions require a definite boolean, including on pre-palace saves.
    v.westGuard = v.westGuard or false
    v.eastGuard = v.eastGuard or false
    v.palaceCleared = v.palaceCleared or false
end

function GameInstance:init(skipDefaultPlayer)
    MapGameInstance.init(self, skipDefaultPlayer)
    self._cachedNewItem = {}
    self._cachedTelepoints = {}
    self._shops = {}
    self._triggeredTutorials = list()
    if not skipDefaultPlayer then
        local v = self:getVariables()
        v.criatk, v.cridef, v.charge, v.maxcharge, v.ki, v.regen = 10, 40, 0, 40, 0, 5
        v.seedtimes, v.addseed, v.kills = 0, math.random(0, 999), 0
        v.maxtired = 20
        v.journeySeconds = 0
        initMagic(v)
        v.achievements = {}
        local player = self:getPlayer()
        player.xx = v
        player:addItem("KEY_Y", 5)
        player:addItem("KEY_B", 1)
        player:addItem("EnemyBook", 1)
    end
end

local function savedVector2u(position)
    local x = position[1]
    local y = position[2]
    ---@cast x integer
    ---@cast y integer
    local result = sf.Vector2u.new(x, y)
    ---@cast result sf.Vector2u
    return result
end

local function appendUniqueTelepoint(points, position, tag)
    assert(Class.isInstance(tag, "string"), "Telepoint tag must be a string")
    for _, point in ipairs(points) do
        if point.position.x == position.x and point.position.y == position.y then
            return
        end
    end
    points[#points + 1] = { position = position:copy(), tag = tag }
end

-- Earlier XX2 saves kept one arrival per visible area, with "1"/"2" as
-- the tag. A single connection between two visited floors proves both ends.
-- When several stairs fit the same history, retain only the stored coordinates.
local function recoverStairs(points, areas)
    local stairs = require("Source.XX2.Catalog").stairs
    for from, visited in pairs(areas) do
        ---@type Source.XX2.Stair | nil
        local only
        for _, stair in ipairs(stairs[from] or {}) do
            local other = areas[stair.target]
            if stair.up and visited[stair.side] and other and other[stair.targetSide] then
                if only then
                    only = nil
                    break
                end
                only = stair
            end
        end
        if only then
            local pos = sf.Vector2u.new(only.x, only.y)
            appendUniqueTelepoint(points[from .. ".json"], pos, only.tag)
            appendUniqueTelepoint(points[only.target .. ".json"], pos, "")
        end
    end
end

local function normaliseTelepoints(telepoints)
    local result, areas = {}, {}
    for mapPath, points in pairs(telepoints) do
        local bucket = {}
        local path = MapPath.Normalise(mapPath)
        result[path] = bucket
        for _, point in ipairs(points) do
            local tag = point.tag
            if (tag == "1" or tag == "2") and path:match("^M%d+%.json$") then
                local key = MapPath.WithoutExtension(path)
                areas[key] = areas[key] or {}
                areas[key][tonumber(tag)] = true
                tag = ""
            end
            appendUniqueTelepoint(bucket, savedVector2u(point.position), tag)
        end
    end
    if next(areas) then recoverStairs(result, areas) end
    return result
end

local function serialiseTelepoints(telepoints)
    local result = {}
    for mapPath, points in pairs(telepoints) do
        local serialisedPoints = {}
        for _, point in ipairs(points) do
            serialisedPoints[#serialisedPoints + 1] = {
                position = { point.position.x, point.position.y },
                tag = point.tag,
            }
        end
        if bool(serialisedPoints) then
            result[mapPath] = serialisedPoints
        end
    end
    return result
end

local function normaliseObtainedItems(obtainedItems)
    local result = {}
    for itemID, obtained in pairs(obtainedItems) do
        if obtained then
            result[itemID] = true
        end
    end
    return result
end

local function normaliseTriggeredTutorials(triggeredTutorials)
    ---@type list<string>
    local result = list()
    assert(Class.isInstance(triggeredTutorials, "table"), "triggeredTutorials must be an array")
    local count = 0
    for index in pairs(triggeredTutorials) do
        if index ~= "n" then
            assert(
                Class.isInstance(index, "number") and math.type(index) == "integer" and index >= 1,
                "triggeredTutorials must be an array"
            )
            count = count + 1
        end
    end
    local length = rawget(triggeredTutorials, "n")
    if length ~= nil then
        assert(
            Class.isInstance(length, "number") and math.type(length) == "integer" and length == count,
            "triggeredTutorials must be a dense array"
        )
    end
    for index = 1, count do
        local key = triggeredTutorials[index]
        assert(Class.isInstance(key, "string") and bool(key), "Tutorial key must be a non-empty string")
        if not result:contains(key) then
            result:append(key)
        end
    end
    return result
end

function GameInstance:asDict(includeScreenshot)
    local data = MapGameInstance.asDict(self, includeScreenshot)
    ---@cast data Source.GameInstance.SaveData
    data.obtainedItems = deepcopy(self._cachedNewItem)
    data.telepoints = serialiseTelepoints(self._cachedTelepoints)
    local shops = list(deepcopy(self._shops)):toTable()
    ---@cast shops Source.GameInstance.ShopRecord[]
    data.shops = shops
    local tutorials = self._triggeredTutorials:toTable()
    ---@cast tutorials string[]
    data.triggeredTutorials = tutorials
    return data
end

function GameInstance:restoreFromData(data)
    MapGameInstance.restoreFromData(self, data)
    local v = self:getVariables()
    -- Older saves spawned these actors when a wall was removed. The maps
    -- now own the same tags, including streamed regions. Keep destruction records.
    if v.springFrozen == nil then
        v.springFrozen = table.contains(self:getDestroyedActors("X14.json"), "X14_6_5_f5")
        for _, records in pairs(self._cachedAddedActors) do
            for i = #records, 1, -1 do
                local tag = records[i].tag
                if tag:match("_s[1-8]_f7$") or tag:match("_s[1-8]_d1$")
                    or tag:match("_s1_i13$") or tag:match("^Spring_%d+_%d+_s4") then
                    table.remove(records, i)
                end
            end
        end
        -- The earliest pilot recorded a flag instead of destroying the cover.
        for tag, used in pairs(v) do
            local map = type(tag) == "string" and tag:match("^(M%d+)_%d+_%d+_s1$")
            if used and map then self:recordDestroyedActorTag(map .. ".json", tag) end
        end
    end
    -- Pre-layer saves carry a full M1 replacement. The authored layer uses
    -- those same actor tags, so keep the destruction history and dynamic stair.
    local added = self._cachedAddedActors["M1.json"]
    if v.mageDead and added then
        for i = #added, 1, -1 do
            if added[i].tag:match("^M1_return_") then table.remove(added, i) end
        end
        self:getTerrainDestructions("M1.json").floor = nil
    end
    v.maxtired = v.maxtired or 20
    initMagic(v)
    local player = self:getPlayer()
    player.xx = v
    require("Source.XX2.Inventory").Migrate(player)
    -- The preview stored both potions as counters. Move them exactly once.
    if (v.herb or 0) > 0 then player:addItem("Herb", v.herb) end
    if (v.tonic or 0) > 0 then player:addItem("StrongHerb", v.tonic) end
    v.herb, v.tonic = nil, nil
    -- Saves made before the entrance slime had an onDefeat graph.
    if table.contains(self:getDestroyedActors("M1.json"), "M1_4_2_m32") then
        self:recordDestroyedActorTag("R25.json", "R25_1_3_m33")
        self:recordDestroyedActorTag("R25.json", "R25_1_4_f5")
    elseif table.contains(self:getDestroyedActors("R25.json"), "R25_1_3_m33")
        and not table.contains(self:getDestroyedActors("R25.json"), "R25_1_4_f5") then
        -- In the earlier build this conversation ended before the exit was placed.
        local Data = require("Global.Data")
        local portal = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2.Events.BP_SlimeExit", "R25_1_1_f10"))
        portal:setMapPosition(sf.Vector2f.new(0, 0))
        self:recordDestroyedActorTag("R25.json", "R25_1_4_f5")
        self:recordTerrainDestruction("R25.json", "floor", sf.Vector2i.new(0, 0), 0)
        self:recordTerrainDestruction("R25.json", "floor", sf.Vector2i.new(0, 1), 0)
        self:recordAddedActor("R25.json", portal, "default")
    end
    self._cachedNewItem = normaliseObtainedItems(data.obtainedItems)
    -- Earlier pilot saves recorded consumed map actors but no pickup flags.
    for _, tags in pairs(data.destroyedActors) do
        for _, tag in ipairs(tags) do
            local code = tag:match("^[MR]%d+_%d+_%d+_(i%d+)$")
            if code then self:setCachedNewItem("XX2." .. code) end
        end
    end
    self._cachedTelepoints = normaliseTelepoints(data.telepoints)
    self._shops = GameInstanceShops.Decode(data.shops)
    -- Earlier saves carried tower shortcuts across the one-way flight.
    -- Keep shops already visited in the outskirts and palace, in visit order.
    if self:getCurrentRegion() == "Palace" or (v.silver and not v.silver.standalone) then
        for i = #self._shops, 1, -1 do
            local mapKey = MapPath.WithoutExtension(self._shops[i][1])
            if not table.contains(palaceMaps, mapKey) then table.remove(self._shops, i) end
        end
    end
    self._triggeredTutorials = normaliseTriggeredTutorials(data.triggeredTutorials)
end

-- A generated floor is never revisited. Its collected items and slain enemies
-- must not be replayed into the next instance of the same Z template.
function GameInstance:discardSilverFloor()
    self._cachedAddedActors["Z.json"] = nil
    self._cachedDestroyedActors["Z.json"] = nil
    self._cachedActorPositions["Z.json"] = nil
    self._cachedTerrainDestructions["Z.json"] = nil
end

function GameInstance:getVisitedMapPaths()
    return table.orderedStringKeys(self._cachedTelepoints)
end

function GameInstance:recordTelepoint(mapPath, position, tag)
    mapPath = MapPath.Normalise(mapPath)
    local points = self._cachedTelepoints[mapPath] or {}
    self._cachedTelepoints[mapPath] = points
    appendUniqueTelepoint(points, position, tag)
end

function GameInstance:getTelepointsForMap(mapKey)
    local target = MapPath.WithoutExtension(mapKey)
    for _, mapPath in ipairs(table.orderedStringKeys(self._cachedTelepoints)) do
        if MapPath.WithoutExtension(mapPath) == target then
            return deepcopy(self._cachedTelepoints[mapPath])
        end
    end
    return {}
end

function GameInstance:getTelepoints(mapPath)
    return self._cachedTelepoints[MapPath.Normalise(mapPath)] or {}
end

function GameInstance:getShops()
    return deepcopy(self._shops)
end

function GameInstance:clearShops()
    if #self._shops == 0 then return end
    self._shops = {}
    Engine.publish(MotaEventKey.ShopRecordsChanged, { instance = self })
end

function GameInstance:recordShop(mapPath, mapTag)
    if not GameInstance.EnableShopRecord then
        return false
    end
    local changed = GameInstanceShops.Append(self._shops, mapPath, mapTag)
    if changed then
        Engine.publish(MotaEventKey.ShopRecordsChanged, { instance = self })
    end
    return changed
end

function GameInstance:removeShop(mapPath, mapTag)
    local changed = GameInstanceShops.Remove(self._shops, mapPath, mapTag)
    if changed then
        Engine.publish(MotaEventKey.ShopRecordsChanged, { instance = self })
    end
    return changed
end

function GameInstance:getCachedNewItem(itemID)
    return self._cachedNewItem[itemID] == true
end

function GameInstance:setCachedNewItem(itemID)
    self._cachedNewItem[itemID] = true
end

function GameInstance:hasTriggeredTutorial(key)
    return self._triggeredTutorials:contains(key)
end

function GameInstance:recordTriggeredTutorial(key)
    assert(Class.isInstance(key, "string") and bool(key), "Tutorial key must be a non-empty string")
    if not self._triggeredTutorials:contains(key) then
        self._triggeredTutorials:append(key)
    end
end

return class(GameInstance, MapGameInstance)
