---@meta Source.XX2.Actions

local Actions = {}

---@return boolean
function Actions.Confirm() end

---@return boolean
function Actions.Back() end

---@return integer
function Actions.Step() end

---@param name string
---@return sf.Sound | nil
function Actions.Sound(name) end

---@param canvas Engine.Canvas
---@param name   string
---@param x      number
---@param y      number
---@return GlobalCore.Animation, integer
function Actions.Play(canvas, name, x, y) end

---@param animation GlobalCore.Animation
---@param name      string
---@return number
function Actions.Tag(animation, name) end

---@generic T: Internal.UIBase.UiController
---@param owner  T
---@param name   string
---@param click  fun(owner: T)
---@param hover? fun(owner: T)
function Actions.BindButton(owner, name, click, hover) end

---@param image  Engine.Image
---@param value  number
---@param limit  number
---@param height integer
function Actions.ChargeBar(image, value, limit, height) end

return Actions
