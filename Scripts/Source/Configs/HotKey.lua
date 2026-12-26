local SceneMap = require("Source.Scenes.SceneMap")

---@cast SceneMap Source.Scenes.SceneMap.SceneMap & Class.ClassType<Source.Scenes.SceneMap.SceneMap>

---@class Source.Configs.HotKey.Binding
---@field Scene                Class.ClassType<Source.Scenes.SceneMap.SceneMap>
---@field Filter               string[] | nil
---@field FunctionWhenPressed  (fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil) | nil
---@field FunctionWhenReleased (fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil) | nil

---@param action  fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil
---@param filter? string[]
---@return Source.Configs.HotKey.Binding
local function key(action, filter)
    return { Scene = SceneMap, Filter = filter or { "casual" }, FunctionWhenPressed = action }
end

local function show(mode)
    return key(function (scene)
        if not scene._windows:canOpenMenu() then return false end
        scene.tower:open(mode)
        return true
    end)
end

local function battle(command)
    return key(function (scene)
        return scene.tower:input(command)
    end, { "battle" })
end

local function tool(mode)
    return key(function (scene)
        if not scene._windows:canOpenMenu() then return false end
        scene.tower:shortcut(mode)
        return true
    end)
end

local K = sf.Keyboard.Key
---@type table<sf.Keyboard.Key, Source.Configs.HotKey.Binding | nil>
local HotKey = {
    [K.Escape] = key(SceneMap.openMenu),
    [K.D] = key(SceneMap.showEnemyBook),
    [K.F] = key(SceneMap.showFloorTeleporter),
    [K.V] = key(function (scene)
        if scene.tower.mode == "Combat" then
            return scene.tower:input("Breathe")
        end
        return scene:showShopRecords()
    end, { "casual", "battle" }),
    [K.I] = key(SceneMap.openItemUI),
    [K.LBracket] = key(SceneMap.openSaveUI),
    [K.RBracket] = key(SceneMap.openLoadUI),
    [K.W] = show("Blade"),
    [K.H] = show("Guard"),
    [K.B] = tool("Bag"),
    [K.P] = show("Trophy"),
    [K.L] = show("Help"),
    [K.R] = show("Reset"),
    [K.T] = tool("Door"),
    [K.G] = tool("Transfer"),
    [K.S] = show("Music"),
    [K.C] = battle("Critical"),
    [K.Z] = battle("SwordSkill"),
    [K.X] = battle("ShieldSkill"),
    [K.Q] = battle("Retreat"),
    [K.Space] = DEBUG
        and key(function (scene)
            local fight = scene.tower.fight
            if not fight then
                return false
            end
            fight:fastForward()
            return true
        end, { "battle" }) or nil,
}

return HotKey
