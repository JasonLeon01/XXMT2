local SceneMap = require("Source.Scenes.SceneMap")
local function key(action)
    return { Scene = SceneMap, Filter = { "casual" }, FunctionWhenPressed = action }
end
local function show(mode)
    return key(function (scene)
        if not scene._windows:canOpenMenu() then return false end
        scene.tower:open(mode)
        return true
    end)
end
local K = sf.Keyboard.Key
return {
    [K.Escape] = key(SceneMap.openMenu),
    [K.D] = key(SceneMap.showEnemyBook),
    [K.F] = key(SceneMap.showFloorTeleporter),
    [K.V] = key(SceneMap.showShopRecords),
    [K.I] = key(SceneMap.openItemUI),
    [K.LBracket] = key(SceneMap.openSaveUI),
    [K.RBracket] = key(SceneMap.openLoadUI),
    [K.W] = show("Blade"),
    [K.H] = show("Guard"),
    [K.B] = show("Bag"),
    [K.P] = show("Trophy"),
    [K.L] = show("Help"),
    [K.R] = show("Reset"),
    [K.T] = show("Door"),
    [K.G] = show("Transfer"),
    [K.S] = show("Music"),
}
