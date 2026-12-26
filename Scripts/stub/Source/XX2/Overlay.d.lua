---@meta Source.XX2.Overlay

--- Modal pages share the authored TowerOverlay view and return to the calling scene or menu.
---@class Source.XX2.Overlay: Internal.UIBase.UiController
---@field root             Engine.Canvas
---@field model            Source.Scenes.SceneMap.SceneMap
---@field ui               Internal.UI.TowerOverlay
---@field c                Internal.UIBase.GeneratedControls.TowerOverlay
---@field new              fun(model: Source.Scenes.SceneMap.SceneMap): Source.XX2.Overlay
---@field mode             string | nil
---@field back             (fun(result: boolean)) | (fun()) | nil
---@field restore          boolean
---@field delay            number | nil
---@field op               Engine.AsyncOperation | nil
---@field lines            string[]
---@field line             integer
---@field portraitTime     number
---@field portraitInterval number
---@field yes              boolean
---@field bookIndex        integer
---@field rescueBook       boolean
---@field index            integer
---@field fight            Source.XX2.Battle | nil
---@field check            number | nil
---@field unlockOwner      Source.GameInstance.GameInstance | nil
---@field unlock           { animation: GlobalCore.Animation, rate: integer, show: integer, hide: integer, slot: integer, key: string } | nil
---@field skill            integer
---@field amount           integer
---@field bagItem          integer
---@field bagTarget        integer | nil
local Controller = {}
function Controller:renderBag() end
---@param command string | nil
---@param ok      boolean
---@param cancel  boolean
function Controller:bagInput(command, ok, cancel) end
function Controller:renderSkill() end
---@param command? string
---@param ok       boolean
function Controller:chooseSkill(command, ok) end
---@param step    integer
---@param confirm boolean
function Controller:transfer(step, confirm) end
function Controller:poisonStep() end
---@param cell sf.Vector2i
function Controller:burn(cell) end

function Controller:updateUnlock() end

function Controller:bind() end

---@param mode string | nil
function Controller:display(mode) end

---@param mode  string
---@param back? fun(result: boolean) ) | (fun())
function Controller:begin(mode, back) end

---@param result? boolean | integer
function Controller:finish(result) end

---@param name string
---@param text string
---@param face string
---@return Engine.AsyncOperation
function Controller:message(name, text, face) end

function Controller:refreshMessage() end

---@param text string
function Controller:showTip(text) end

---@param cell sf.Vector2i
function Controller:showVaultNotice(cell) end

---@param text    string
---@param itemID? string Stable first-acquisition key. Non-pickup messages omit it.
---@return Engine.AsyncOperation | nil
function Controller:notice(text, itemID) end

---@param slot integer
function Controller:saved(slot) end

---@param text    string
---@param action? fun(result: boolean)
---@return Engine.AsyncOperation
function Controller:ask(text, action) end

---@param greeting string
---@param rescue   boolean
---@return Engine.AsyncOperation
function Controller:openBook(greeting, rescue) end

---@param index integer
function Controller:selectGuide(index) end

---@param rest boolean
---@return Engine.AsyncOperation
function Controller:openSilverGuide(rest) end

function Controller:choiceLabels() end

---@param key string
function Controller:award(key) end

function Controller:renderMedal() end

---@param mode  string
---@param back? fun()
---@param slot? integer
function Controller:open(mode, back, slot) end

---@param actor Engine.Actor
---@param kind  string
---@return Engine.AsyncOperation
function Controller:shop(actor, kind) end

---@param actor      Source.MapActors.Enemy
---@param onResolved fun(won: boolean)
function Controller:battle(actor, onResolved) end

---@param action string
function Controller:shortcut(action) end

---@param command? string
---@return boolean
function Controller:input(command) end

---@param dt number
function Controller:update(dt) end

return Controller
