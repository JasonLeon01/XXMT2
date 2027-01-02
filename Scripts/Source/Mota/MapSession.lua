local ConditionalActor = require("Source.MapActors.ConditionalActor")
local EnemyDamageUpdates = require("Source.MapActors.EnemyDamageUpdates")
local StairDirection = require("Enums.StairDirection")
local RegionDict = require("Source.Configs.RegionDict")
local GameSystem = require("Source.System")
local Teleporter = require("Source.MapActors.Teleporter")
local MapPath = require("Global.Utils.MapPath")
local MapConstants = require("Source.Configs.MapConstants")
local Base = require("Source.Scenes.SceneMap.MapSession")
local MapBuilder = require("Source.Mota.MapBuilder")
local FloorPreparation = require("Source.Mota.FloorPreparation")

local MAP_TRANSFER_WORK_SECONDS = 0.004

---@class (partial) Source.Mota.MapSession
local MapSession = {}

function MapSession:init(scene, environment, cover, preparedEntry)
    Base.init(self, scene, environment, preparedEntry, MapBuilder.new())
    self._cover = cover
    self._floors = FloorPreparation.new(self._mapBuilder)
    self._pendingTeleporterTransfer = nil
    self._currentRegion = nil
end

function MapSession:invalidateLoadedMap()
    Base.invalidateLoadedMap(self)
    self._currentRegion = nil
end

function MapSession:cancelPendingTransfers()
    self._floors:clear()
    if self._pendingTeleporterTransfer ~= nil then
        self:_cancelTeleporterTransfer(
            self._pendingTeleporterTransfer.player, self._pendingTeleporterTransfer.moveEnabled
        )
    else
        Base.cancelPendingTransfers(self)
    end
end

function MapSession:replaceMap(mapPath, initialPosition)
    if self._pendingTeleporterTransfer ~= nil then
        if self._pendingTeleporterTransfer.entering then
            self._pendingTeleporterTransfer.entering = nil
        else
            self:cancelPendingTransfers()
        end
    end
    return Base.replaceMap(self, mapPath, initialPosition)
end

function MapSession:updateFloorPreparation()
    if self:canQueueTransfer() then
        self._floors:warm(self:getCurrentRegionMap(), self._currentRegion and RegionDict[self._currentRegion])
    end
end

local function collectAfterFloorChange()
    if collectgarbage("isrunning") then
        -- A single incremental step can exceed the budget. Never start
        -- another step once the budget is spent or the cycle finishes.
        local deadline = perfCounter() + 0.0002
        for _ = 1, 2 do
            if collectgarbage("step") or perfCounter() >= deadline then
                break
            end
        end
    end
end

function MapSession:processCoveredTransfer()
    if not self._pendingTeleporterTransfer or self._pendingTeleporterTransfer.preparation then
        return false
    end
    return self:_advanceFloor(self._pendingTeleporterTransfer)
end

function MapSession:_advanceFloor(pending)
    if pending.arrived then
        if pending.floor then
            collectAfterFloorChange()
        end
        return false
    end
    -- Build detached actors during departure. Switch only after the opaque cover has been presented.
    if not pending.covered and (not pending.floor or pending.prepared) then
        return false
    end
    local resume = pending.floor ~= nil and collectgarbage("isrunning")
    if resume then
        collectgarbage("stop")
    end
    local ok, arrived = pcall(function ()
        if pending.floor and not pending.prepared then
            pending.prepared = self._floors:advance(pending.floor, not pending.covered)
            if not pending.prepared then
                return false
            end
        end
        return pending.covered and self._pendingTeleporterTransfer == pending
            and self:_processTeleporterTransfer(pending)
    end)
    if resume then
        collectgarbage("restart")
    end
    if not ok then
        if self._pendingTeleporterTransfer == pending then
            self:cancelPendingTransfers()
        end
        error(arrived, 0)
    end
    return arrived
end

function MapSession:updateRegion()
    local region = MapSession.FindRegionForMap(assert(self._mapFile, "Scene map path is not loaded"))
    self._scene:getGameInstance():setCurrentRegion(region or "")
    self._floors:clear()
    if region == self._currentRegion then
        return nil
    end
    self._currentRegion = region
    return region
end

function MapSession:resolveRegionMapPath(mapKey)
    return self._mapBuilder:resolveRegionMapPath(mapKey, self:getCurrentRegionMap())
end

function MapSession:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker)
    return self._mapBuilder:buildFloorMapPreview(
        self._scene:getGameInstance(), self:getCurrentRegionMap(), mapKey, telepoint, previewSize, previewScale,
        showTelepointMarker, self:getGameMap()
    )
end

function MapSession:getFloorMapPreviewState(mapKey)
    local currentMap = self:getCurrentRegionMap()
    if self._previewPaths == nil or self._previewPaths.mapKey ~= mapKey or self._previewPaths.currentMap ~= currentMap then
        self._previewPaths = {
            mapKey = mapKey,
            currentMap = currentMap,
            mapPath = self._mapBuilder:resolveMapPath(mapKey, currentMap),
            currentPath = self._mapBuilder:resolveMapPath(currentMap, nil),
        }
    end
    local revision = self._previewPaths.mapPath == self._previewPaths.currentPath
        and self:getGameMap():getVisibilityRevision()
        or 0
    return self._previewPaths.mapPath, revision,
        self._mapBuilder:getFloorMapPreviewConditionRevision(self._scene:getGameInstance())
end

function MapSession:clearFloorMapPreviewCache()
    self._previewPaths = nil
    self._mapBuilder:clearFloorMapPreviewCache()
end

function MapSession.FindRegionForMap(mapFile)
    local currentName = MapSession.NormaliseRegionMapName(mapFile)
    local currentBaseName = os.path.basename(currentName)
    for region, regionMaps in pairs(RegionDict) do
        for _, regionMap in ipairs(regionMaps) do
            local regionMapName = MapSession.NormaliseRegionMapName(regionMap)
            if regionMapName == currentName
                or (not regionMapName:find("/", 1, true) and regionMapName == currentBaseName) then
                return region
            end
        end
    end
    return nil
end

function MapSession.NormaliseRegionMapName(mapPath)
    return (os.path.splitext(MapPath.Normalise(mapPath)))
end

function MapSession:canQueueTransfer()
    return self._pendingTeleporterTransfer == nil and Base.canQueueTransfer(self)
end

function MapSession:_canRequestTeleporterTransfer(teleporter)
    if not self._scene:isGameplayRequestActive() or not self:canQueueTransfer() or self._gameMap == nil
        or teleporter:isDestroyed() or not teleporter:isVisibleInHierarchy() or teleporter:getMap() ~= self._gameMap then
        return false
    end
    return self._gameMap:getPlayer() ~= nil and bool(self._mapFile)
end

function MapSession:requestFloorStep(teleporter, step)
    assert(step == 1 or step == -1, "Floor transfer step must be 1 or -1")
    if not self:_canRequestTeleporterTransfer(teleporter) then
        return false
    end
    ---@cast self._mapFile string
    local region = MapSession.FindRegionForMap(self._mapFile)
    local regionMaps = region ~= nil and RegionDict[region] or {}
    local currentIndex = Teleporter.FindCurrentMapIndex(regionMaps, self._mapFile)
    if currentIndex == nil then
        return false
    end
    local targetIndex = currentIndex + step
    if targetIndex < 1 or targetIndex > #regionMaps then
        return false
    end
    local targetMapKey = regionMaps[targetIndex]
    ---@cast targetMapKey string
    local anchorPosition = teleporter:getTeleportPosition()
    local targetMap = self:resolveRegionMapPath(targetMapKey)
    local targetStairDirection = step == 1 and StairDirection.Down or StairDirection.Up
    return self:_startTeleporterTransfer(teleporter, targetMap, anchorPosition, true, true, targetStairDirection)
end

function MapSession:requestMapTransfer(teleporter, mapPath, position, record)
    if not self:_canRequestTeleporterTransfer(teleporter) or not bool(mapPath) then
        return false
    end
    local targetMap, targetPosition = self._mapBuilder:resolveMapDestination(
        mapPath, self:getCurrentRegionMap(), position
    )
    assert(targetPosition ~= nil, "Teleporter transfer requires a target position")
    return self:_startTeleporterTransfer(teleporter, targetMap, targetPosition, false, record ~= false)
end

function MapSession:_startTeleporterTransfer(
    teleporter, targetMap, targetPosition, findNearest, record, targetStairDirection
)
    local player = self:getGameMap():getPlayer()
    assert(player ~= nil, "Teleporter transfer requires a player")
    ---@cast player Source.MapActors.Player.Player
    local moveEnabled = player:getMoveEnabled()
    if not self:requestTeleporterTransfer(
        targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection
    ) then
        return false
    end
    if record then
        local sourcePosition = teleporter:getTeleportPosition()
        local sourceTelepoint = sf.Vector2u.new(sourcePosition.x, sourcePosition.y)
        ---@cast sourceTelepoint sf.Vector2u
        self._scene:getGameInstance():recordTelepoint(assert(self._mapFile), sourceTelepoint, teleporter:getMapTag())
    end
    GameSystem.PlaySE(teleporter.stairSE)
    return true
end

function MapSession:gotoMapAndPos(mapPath, pos, blockTransition)
    if self._pendingTeleporterTransfer then
        self:cancelPendingTransfers()
    end
    -- Scripted travel uses the same cover. Initial placement and loading a save
    -- have no outgoing map and keep the normal scene lifecycle.
    if not blockTransition and self._mapFile and pos and bool(mapPath) then
        local target, cell = self._mapBuilder:resolveMapDestination(mapPath, self:getCurrentRegionMap(), pos)
        self:requestTeleporterTransfer(target, assert(cell), self._scene:getPlayer():getMoveEnabled(), false, false)
        return
    end
    Base.gotoMapAndPos(self, mapPath, pos, blockTransition)
end

function MapSession:requestTeleporterTransfer(
    targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection, prepared
)
    if not self:canQueueTransfer() then
        return false
    end
    local savedPosition = targetPosition:copy()
    ---@type Source.Mota.MapSession.PendingTeleporterTransfer
    local pending = {
        player = self._scene:getPlayer(),
        prepared = prepared,
        targetMap = targetMap,
        targetPosition = savedPosition,
        moveEnabled = moveEnabled,
        findNearest = findNearest,
        record = record,
        covered = false,
        targetStairDirection = targetStairDirection,
    }
    self._pendingTeleporterTransfer = pending
    if not prepared and findNearest and targetMap ~= self._mapFile and not self:getGameMap():isWorldMap() then
        local ok, floor = pcall(self._floors.take, self._floors, targetMap)
        if not ok then
            self:cancelPendingTransfers()
            error(floor, 0)
        end
        pending.floor = floor
    end
    self._mapTransferInProgress = true
    pending.player:setMoveEnabled(false)
    self._cover:showDeparture(function () pending.covered = true end)
    if not prepared and PLATFORM == "web" and targetMap ~= self._mapFile
        and os.path.basename(targetMap) ~= MapConstants.WORLD_MANIFEST_FILE then
        ---@async
        local function prepareTransfer()
            pending.prepared = self._mapBuilder:prepareInitialMap(targetMap, MAP_TRANSFER_WORK_SECONDS)
            pending.preparation = nil
        end
        pending.preparation = asyncio.create_required_task(prepareTransfer)
    end
    return true
end

function MapSession:_processTeleporterTransfer(transferData)
    transferData.covered = false
    local targetMap = transferData.targetMap
    local targetPos = transferData.targetPosition
    local moveEnabled = bool(transferData.moveEnabled)
    local sourceMap = self:getMapFile()
    local sourcePosition
    if transferData.findNearest and not transferData.player:isDestroyed() then
        sourcePosition = transferData.player:getMapCell()
    end
    -- Silver Challenge replaces the layout even when the file stays the same.
    if transferData.prepared and self._mapFile == targetMap then
        Base.invalidateLoadedMap(self)
    end
    self._preparedEntry = transferData.prepared
    transferData.entering = true
    Base.gotoMapAndPos(self, targetMap, targetPos, true)
    if self._pendingTeleporterTransfer ~= transferData then
        return false
    end
    transferData.entering = nil
    transferData.prepared = nil
    local targetGameMap = self:getGameMap()
    local targetPlayer = targetGameMap:getPlayer()
    local targetTeleporter
    if targetPlayer ~= nil and transferData.findNearest then
        targetTeleporter = Teleporter.FindNearestTeleporter(
            targetGameMap:getAllActors(), targetPlayer:getMapCell(), transferData.targetStairDirection
        )
    end
    if targetPlayer == nil or (transferData.findNearest and targetTeleporter == nil) then
        if sourceMap ~= nil and sourcePosition ~= nil then
            transferData.entering = true
            Base.gotoMapAndPos(self, sourceMap, sourcePosition, true)
            if self._pendingTeleporterTransfer ~= transferData then
                return false
            end
        end
        self:cancelPendingTransfers()
        return false
    end
    local targetTag = ""
    if targetTeleporter ~= nil then
        targetPos = targetTeleporter:getTeleportPosition()
        targetTag = targetTeleporter:getMapTag()
        Base.gotoMapAndPos(self, targetMap, targetPos, true)
    end
    targetGameMap:updateActorOccupancy(targetPlayer)
    if transferData.record and self._mapFile ~= nil then
        local savedTelepoint = sf.Vector2u.new(targetPos.x, targetPos.y)
        ---@cast savedTelepoint sf.Vector2u
        self._scene:getGameInstance():recordTelepoint(self._mapFile, savedTelepoint, targetTag)
    end
    ---@cast targetPlayer Source.MapActors.Player.Player
    transferData.arrived = true
    self._cover:showArrival(function ()
        if self._pendingTeleporterTransfer ~= transferData then return end
        self._pendingTeleporterTransfer = nil
        self._mapTransferInProgress = false
        targetPlayer:setMoveEnabled(moveEnabled)
        self._scene:blockMapInput(2)
    end)
    return true
end

function MapSession:_cancelTeleporterTransfer(player, moveEnabled)
    if self._pendingTeleporterTransfer ~= nil then
        if self._pendingTeleporterTransfer.preparation ~= nil then
            asyncio.cancel_task(self._pendingTeleporterTransfer.preparation)
        end
        if self._preparedEntry == self._pendingTeleporterTransfer.prepared then
            self._preparedEntry = nil
        end
        self._pendingTeleporterTransfer.prepared = nil
    end
    self._pendingTeleporterTransfer = nil
    self._pendingWorldTransfer = nil
    self._mapTransferInProgress = false
    if not player:isDestroyed() then
        player:setMoveEnabled(moveEnabled)
    end
    self._cover:cancel()
end

function MapSession:tryCenterSymmetricTeleport()
    local gameMap = self:getGameMap()
    local player = gameMap:getPlayer()
    if player == nil then
        return false
    end
    local size = gameMap:getSize()
    local position = player:getMapCell()
    local targetPosition = sf.Vector2i.new(size.x - 1 - position.x, size.y - 1 - position.y)
    ---@cast targetPosition sf.Vector2i
    if not gameMap:isPassable(player, targetPosition) then
        return false
    end
    player:setMapPosition(sf.Vector2f.new(targetPosition:unpack()))
    gameMap:updateActorOccupancy(player)
    return true
end

function MapSession:tryAdjacentFloorSamePos(step)
    local gameMap = self:getGameMap()
    local player = gameMap:getPlayer()
    if player == nil then
        return false
    end
    if not bool(self._mapFile) then
        return false
    end
    local sourceMap = assert(self._mapFile)
    ---@type string[]
    local regionMaps = RegionDict[self._scene:getGameInstance():getCurrentRegion()] or {}
    local currentIndex = Teleporter.FindCurrentMapIndex(regionMaps, sourceMap)
    if currentIndex == nil then
        return false
    end
    local targetIndex = currentIndex + step
    if targetIndex < 1 or targetIndex > #regionMaps then
        return false
    end

    local targetMapKey = assert(regionMaps[targetIndex], "Adjacent region map index is unavailable")
    local targetMap = self:resolveRegionMapPath(targetMapKey)
    local sourcePosition = player:getMapCell()
    local targetPosition = sf.Vector2i.new(sourcePosition.x, sourcePosition.y)
    ---@cast targetPosition sf.Vector2i
    if not self:_isMapPositionPassable(targetMap, player, targetPosition) then
        return false
    end

    self:gotoMapAndPos(targetMap, targetPosition, true)
    local targetGameMap = self:getGameMap()
    local targetPlayer = targetGameMap:getPlayer()
    if targetPlayer == nil or not targetGameMap:isPassable(targetPlayer, targetPosition) then
        self:gotoMapAndPos(sourceMap, sourcePosition, true)
        return false
    end
    Base.RequestTransition()
    return true
end

function MapSession:_isMapPositionPassable(mapPath, actor, position)
    local mapFile, mapData = self._mapBuilder:loadMapData(mapPath, self:getCurrentRegionMap())
    if mapData.type == MapConstants.WORLD_MAP_TYPE then
        return false
    end
    ---@cast mapData Global.GameMap.MapData
    local gameMap = self._mapBuilder:generateGameMap(mapData, nil, false, true)
    self._mapBuilder:applyPersistentState(gameMap, self._scene:getGameInstance(), mapFile)
    local passable = gameMap:isPassable(actor, position)
    self:releaseMap(gameMap)
    return passable
end

function MapSession:releaseMap(gameMap)
    EnemyDamageUpdates.ReleaseMap(gameMap)
    ConditionalActor.ReleaseMapMonitors(gameMap)
    Base.releaseMap(self, gameMap)
end

function MapSession:suppressWorldActor(worldMap, actorTag)
    local actor = worldMap:getActorByTag(actorTag)
    if actor ~= nil then
        for _, listed in ipairs(actor:collectTree()) do
            if Class.isInstance(listed, ConditionalActor) then
                ---@cast listed Source.MapActors.ConditionalActor
                listed:releaseConditionMonitor()
            end
        end
    end
    Base.suppressWorldActor(self, worldMap, actorTag)
end

return class(MapSession, Base)
