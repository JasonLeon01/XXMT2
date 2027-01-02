---@meta Source.Mota.MapSession

---@class Source.Mota.MapSession.PendingTeleporterTransfer
---@field arrived?             boolean
---@field entering?            boolean
---@field floor?               Source.Mota.FloorPreparation.Floor
---@field preparation?         AsyncioTask
---@field prepared?            Source.SceneComponents.SceneMapBuilder.PreparedEntry
---@field player               Source.MapActors.Player.Player
---@field targetMap            string
---@field targetPosition       sf.Vector2i
---@field moveEnabled          boolean
---@field findNearest          boolean
---@field record               boolean
---@field covered              boolean
---@field targetStairDirection Enums.StairDirection | nil

---@class Source.Mota.MapSession: Source.Scenes.SceneMap.MapSession
---@field private _cover                     Source.Scenes.SceneMap.RegionTitle.Controller
---@field private _floors                    Source.Mota.FloorPreparation
---@field private _currentRegion             string | nil
---@field private _previewPaths              { mapKey: string, currentMap: string, mapPath: string, currentPath: string } | nil
---@field private _pendingTeleporterTransfer Source.Mota.MapSession.PendingTeleporterTransfer | nil
---@field protected _mapBuilder              Source.Mota.MapBuilder
local MapSession = {}

---@param scene          Source.Scenes.SceneMap.SceneMap
---@param environment    Source.Scenes.SceneMap.Environment
---@param cover          Source.Scenes.SceneMap.RegionTitle.Controller
---@param preparedEntry? Source.SceneComponents.SceneMapBuilder.PreparedEntry
---@return Source.Mota.MapSession
function MapSession.new(scene, environment, cover, preparedEntry) end

---@param mapPath         string
---@param initialPosition sf.Vector2i | nil
---@return string, Global.GameMap.MapData | Global.WorldGameMap.WorldMapData
function MapSession:replaceMap(mapPath, initialPosition) end

---@param mapPath          string
---@param pos              sf.Vector2i | nil
---@param blockTransition? boolean
function MapSession:gotoMapAndPos(mapPath, pos, blockTransition) end

--- Update the instance region and return a newly entered named region for its title.
---@return string | nil
function MapSession:updateRegion() end

--- Switch maps after the outgoing cover has reached the screen.
---@return boolean arrived
function MapSession:processCoveredTransfer() end

---@private
---@param pending Source.Mota.MapSession.PendingTeleporterTransfer
---@return boolean arrived
function MapSession:_advanceFloor(pending) end

--- Prepare adjacent terrain before drawing.
function MapSession:updateFloorPreparation() end

---@param mapKey string
---@return string
function MapSession:resolveRegionMapPath(mapKey) end

---@param mapKey              string
---@param telepoint           sf.Vector2u
---@param previewSize         integer
---@param previewScale        number
---@param showTelepointMarker boolean
---@return sf.Texture
function MapSession:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker) end

---@param mapKey string
---@return string, integer, integer
function MapSession:getFloorMapPreviewState(mapKey) end

function MapSession:clearFloorMapPreviewCache() end

---@param mapFile string
---@return string | nil
function MapSession.FindRegionForMap(mapFile) end

---@param mapPath string
---@return string
function MapSession.NormaliseRegionMapName(mapPath) end

---@private
---@param teleporter Source.MapActors.Teleporter.Teleporter
---@return boolean
function MapSession:_canRequestTeleporterTransfer(teleporter) end

---@param teleporter Source.MapActors.Teleporter.Teleporter
---@param step       integer
---@return boolean
function MapSession:requestFloorStep(teleporter, step) end

---@param teleporter Source.MapActors.Teleporter.Teleporter
---@param mapPath    string
---@param position   sf.Vector2i
---@param record     boolean | nil
---@return boolean
function MapSession:requestMapTransfer(teleporter, mapPath, position, record) end

---@private
---@param teleporter           Source.MapActors.Teleporter.Teleporter
---@param targetMap            string
---@param targetPosition       sf.Vector2i
---@param findNearest          boolean
---@param record               boolean
---@param targetStairDirection Enums.StairDirection | nil
---@return boolean
function MapSession:_startTeleporterTransfer(
    teleporter, targetMap, targetPosition, findNearest, record, targetStairDirection
) end

---@param targetMap             string
---@param targetPosition        sf.Vector2i
---@param moveEnabled           boolean
---@param findNearest           boolean
---@param record                boolean
---@param targetStairDirection? Enums.StairDirection
---@param prepared?             Source.SceneComponents.SceneMapBuilder.PreparedEntry
---@return boolean
function MapSession:requestTeleporterTransfer(
    targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection, prepared
) end

---@private
---@param transferData Source.Mota.MapSession.PendingTeleporterTransfer
---@return boolean arrived
function MapSession:_processTeleporterTransfer(transferData) end

---@private
---@param player      Source.MapActors.Player.Player
---@param moveEnabled boolean
function MapSession:_cancelTeleporterTransfer(player, moveEnabled) end

---@return boolean
function MapSession:tryCenterSymmetricTeleport() end

---@param step integer
---@return boolean
function MapSession:tryAdjacentFloorSamePos(step) end

---@private
---@param mapPath  string
---@param actor    Engine.Actor
---@param position sf.Vector2i
---@return boolean
function MapSession:_isMapPositionPassable(mapPath, actor, position) end

return MapSession
