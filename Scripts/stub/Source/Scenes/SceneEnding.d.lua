---@meta Source.Scenes.SceneEnding

---@class Source.Scenes.SceneEnding: GlobalCore.SceneBase
---@field new       fun(): Source.Scenes.SceneEnding
---@field _ui       Source.Scenes.SceneEnding.Controller
---@field _leaving? boolean
local Scene = {}

function Scene:onCreate() end
---@param dt number
function Scene:onTick(dt) end
function Scene:onInput() end
function Scene:finish() end
function Scene:onQuit() end
function Scene:onDestroy() end
return Scene
