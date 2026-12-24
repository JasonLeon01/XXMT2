---@meta Source.XX2.TestKeys

local TestKeys = {}

---@param name   string
---@param shift? boolean
function TestKeys.Send(name, shift) end

---@param scene   Source.Scenes.SceneMap.SceneMap
---@param capture fun(key: string)
function TestKeys.Run(scene, capture) end

return TestKeys
