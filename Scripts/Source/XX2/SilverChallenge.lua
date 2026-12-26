-- Both entrances use the same Ludork map template. Run state belongs to the
-- current GameInstance so a rest-room save is self-contained.
local Actions = require("Source.XX2.Actions")
local MapBuilder = require("Source.SceneComponents.MapBuilder")
local Maze = require("Source.XX2.SilverMaze")
local Inventory = require("Source.XX2.Inventory")
local Challenge = {}
local mazePath = "Z.json"
local walls = { w45 = "XX2Silver", w46 = "XX2Gold" }

---@param inst Source.GameInstance.GameInstance
function Challenge.Start(inst)
    local v = inst:getVariables()
    v.silver = { standalone = true, floor = 1, rank = 0 }
    for _, id in ipairs(Inventory.Relics) do inst:getPlayer():addItem(id) end
    inst:getPlayer():setAttr("HP", 5000)
    inst:applyMapInfo("X21.json", sf.Vector2i.new(5, 10))
end

local function actorPath(code)
    if code == "f14" then return "Data.Blueprints.XX2.Events.BP_SilverFall" end
    return "Data.Blueprints.XX2." .. (code:sub(1, 1) == "m" and "Enemies" or "Items") .. ".BP_" .. code
end

-- Prepare the same detached terrain and Actors as a normal map transfer.
-- Assemble before spawning so collision, previews and pathfinding all agree.
local function prepareFloor(scene, run)
    local file, data = MapBuilder.new():loadMapData(mazePath, nil)
    ---@cast data Global.GameMap.MapData
    local cells, start, monsters, potions = Maze.Generate(run.floor, run.standalone, run.rank)
    run.startHP = scene.player.attributes.HP
    run.monsters = monsters
    run.potionCredit = run.standalone and potions * 100 or 0
    if not run.standalone then data.bgm = "/Game/Assets/Musics/3684.mp3" end
    local ground = data.layers.floor
    local autoTiles = assert(ground.autoTiles)
    local actors = data.actors.default
    for cell = 0, 120 do
        local x, y = cell % 11, cell // 11
        local code = cells[cell]
        local wall = walls[code]
        if wall then
            assert(ground.tiles[y + 1])[x + 1] = nil
            assert(autoTiles[y + 1])[x + 1] = wall
        elseif code == "f37" then
            assert(ground.tiles[y + 1])[x + 1] = 1 -- f6 and f37 share the rubble tile
        elseif code ~= "f3" then
            actors[#actors + 1] = {
                bp = actorPath(code),
                tag = string.format("Z%d_%d_%d_%s", run.floor, x + 1, y + 1, code),
                position = sf.Vector2u.new(x, y),
            }
        end
    end
    local entry = {
        file = file,
        data = data,
        tilemap = MapBuilder.GenerateTilemap(data.layers, data.layerOrder, data.width, data.height),
        actors = MapBuilder.GenerateActors(data),
    }
    return sf.Vector2i.new(start % 11, start // 11), entry
end

local function travel(scene, target, sound)
    local position, entry
    if target == mazePath then
        local run = scene.player.xx.silver
        position, entry = prepareFloor(scene, run)
        if run.rank == 4 and run.floor > 15 then scene.tower:award("b0") end
    else
        position = sf.Vector2i.new(5, 10)
    end
    if scene:requestTeleporterTransfer(target, position, true, false, false, nil, entry) then
        scene.player:setMoveEnabled(false)
        Actions.Sound(sound)
    end
end

---@param scene Source.Scenes.SceneMap.SceneMap
function Challenge.EnterCave(scene)
    local v = scene.player.xx
    v.silver = { standalone = false, floor = 1, rank = 0, entryHP = scene.player.attributes.HP }
    travel(scene, mazePath, "fall")
end

---@param scene Source.Scenes.SceneMap.SceneMap
function Challenge.Step(scene)
    travel(scene, mazePath, "step")
end

---@param scene Source.Scenes.SceneMap.SceneMap
function Challenge.Descend(scene)
    local v = scene.player.xx
    local run = assert(v.silver)
    -- Rate the previous floor now, before the player can heal in X22.
    local loss = assert(run.startHP) - scene.player.attributes.HP + assert(run.potionCredit)
    run.rank = Maze.Rank(loss, assert(run.monsters))
    run.floor = run.floor + 1
    scene.inst:discardSilverFloor()
    if run.floor > (run.standalone and 30 or 15) then
        travel(scene, run.standalone and "X24.json" or "X23.json", "fall")
    elseif run.standalone and run.floor % 5 == 0 then
        v.helpBook = run.floor % 10 == 0
        travel(scene, "X22.json", "fall")
    else
        travel(scene, mazePath, "fall")
    end
end

return Challenge
