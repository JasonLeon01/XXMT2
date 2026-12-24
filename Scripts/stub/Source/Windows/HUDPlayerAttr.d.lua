---@meta

---@alias Source.Windows.PlayerAttrHUD.ShortcutKey "enemyBook" | "floorTeleporter" | "shopRecords" | "help"

---@class Source.Windows.PlayerAttrHUD.ShortcutDefinition
---@field action Source.Windows.PlayerAttrHUD.ShortcutKey
---@field items  string[] | nil
---@field icon   string | nil

---
--- Shows the current floor, status, attributes, charge, keys and notifications.
---@class Source.Windows.PlayerAttrHUD.Controller: Internal.UIBase.UiController
---@field _joystickBounds    sf.FloatRect | nil
---@field host               Source.Windows.PlayerAttrHUD
---@field _inst              Source.GameInstance.GameInstance
---@field _shortcutCallbacks table<Source.Windows.PlayerAttrHUD.ShortcutKey, (fun(): boolean) | nil>
---@field _openMenuCallback  function | nil
---@field ui                 Internal.UI.PlayerAttrHUD
---@field refreshEvents      string[]
local Controller = {}

--- Construct the player HUD and its optional shortcut actions.
---@param inst              Source.GameInstance.GameInstance
---@param openMenuCallback  function | nil
---@param shortcutCallbacks table<Source.Windows.PlayerAttrHUD.ShortcutKey, fun(): boolean> | nil
function Controller:init(inst, openMenuCallback, shortcutCallbacks) end

function Controller:bind() end

--- Rebind the game instance and its primary player, including after loading a save.
---@param inst Source.GameInstance.GameInstance
function Controller:setInstance(inst) end

---@return Source.MapActors.Player.Player
function Controller:getPlayer() end

function Controller:refresh() end

--- Update the achievement line.
---@param label string
function Controller:setMedal(label) end

---@param bounds sf.FloatRect | nil
function Controller:setVirtualJoystickBounds(bounds) end
