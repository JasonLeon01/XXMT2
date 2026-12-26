---@meta Source.XX2.Silver

--- One fixed-step challenge. The parent battle owns all damage until it resolves.
---@class Source.XX2.Trial
---@field b         Source.XX2.Battle
---@field c         Internal.UIBase.GeneratedControls.TowerOverlay
---@field view      Source.XX2.Overlay
---@field textures  table<string, string | nil>
---@field cues      table<string, string | nil>
---@field kind      integer
---@field frame     integer
---@field wait      number
---@field elapsed   number
---@field bonus     integer
---@field damage    integer
---@field stun      number
---@field lane      number
---@field impact    number
---@field waveClip? GlobalCore.Animation
---@field pulse?    string
---@field strikeAt  integer
---@field restartAt integer
---@field timeLimit number
---@field shooting  number
---@field length    number
---@field assembled number
---@field nextPart  integer
---@field shield    number
---@field wave?     integer
---@field power     number
---@field waveStart integer
---@field answer?   integer
---@field won       boolean
---@field growth    number
---@field balls     table<integer, any>
---@field reserve   table<integer, any>
---@field leaving   table<integer, any>
---@field aim?      number
---@field ward      number
---@field combo     integer[]
---@field objects   table<integer, any>
local Trial = {}
function Trial:finish() end
function Trial:input(ok) end
function Trial:press(value) end
function Trial:steer(lane) end
function Trial:draw() end
---@param name     string
---@param target   string
---@param looping? boolean
function Trial:playCue(name, target, looping) end
---@param target string
function Trial:stopCue(target) end
---@param name "Hurt" | "Delay"
function Trial:flashPanel(name) end
function Trial:tick(dt) end
function Trial:step() end
function Trial:hit() end
function Trial:hurt(value) end
---@return integer
function Trial:rand(n) end
function Trial:sword() end
---@return Engine.Image
function Trial:art(name, file, x, y, w, h) end

local Silver = {}
---@param view Source.XX2.Overlay
function Silver.Bind(view) end
---@param b Source.XX2.Battle
---@return Source.XX2.Trial
function Silver.Begin(b) end
return Silver
