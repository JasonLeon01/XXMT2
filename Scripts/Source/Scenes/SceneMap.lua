local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local PlayerChangeKind = require("Enums.PlayerChangeKind")
local MotaEventKey = require("Enums.MotaEventKey")
local MapSceneBase = require("Source.Scenes.MapSceneBase")
local GameplayScene = require("Source.Gameplay.GameplayScene")
local MapClickAutoPath = require("Source.SceneComponents.MapClickAutoPath")
local MapSession = require("Source.Mota.MapSession")
local Actions = require("Source.XX2.Actions")
local Dialogue = require("Source.Scenes.SceneMap.Dialogue")
local Windows = require("Source.Scenes.SceneMap.Windows")
local RegionTitleController = require("Source.Scenes.SceneMap.RegionTitle.Controller")
local PlayerAttrHUD = require("Source.Windows.HUDPlayerAttr")
local TutorialController = require("Source.SceneComponents.Tutorial")

local Display = GlobalCore.Display
local SceneManager = GlobalCore.SceneManager
local Transition = GlobalCore.Transition
local Input = Engine.Input

---@param sceneRef Source.Scenes.SceneMap.SceneMap[]
---@param action   fun(scene: Source.Scenes.SceneMap.SceneMap): boolean
---@return fun(): boolean
local function bindSceneShortcut(sceneRef, action)
    return function ()
        local scene = sceneRef[1]
        if scene ~= nil and scene._maps:canQueueTransfer() then
            return action(scene)
        end
        return false
    end
end

---@class Source.Scenes.SceneMap.SceneMap: Source.Gameplay.GameplayScene
local Scene = {}

function Scene:_createMapServices()
    self._gameOverRequest = nil
    self._mapClickMoveBlockedUntilLateTick = false
    self._regionTitleUI = RegionTitleController.new(Display.getGameSize())
    self._regionTitleUI:prepare()
    self._maps = MapSession.new(self, self._environment, self._regionTitleUI, self._preparedEntry)
    self._dialogue = Dialogue.new(self)
    self._windows = Windows.new(self)
    self._tutorials = TutorialController.new(self)
    ---@type Source.Scenes.SceneMap.SceneMap[]
    local sceneRef = setmetatable({ self }, { __mode = "v" })
    self._playerHUD = PlayerAttrHUD.new(
        self.inst,
        function ()
            local scene = sceneRef[1]
            if scene ~= nil and scene._maps:canQueueTransfer() then
                scene:openMenu()
            end
        end,
        {
            enemyBook = bindSceneShortcut(sceneRef, Scene.showEnemyBook),
            floorTeleporter = bindSceneShortcut(sceneRef, Scene.showFloorTeleporter),
            shopRecords = bindSceneShortcut(sceneRef, Scene.showShopRecords),
            bag = bindSceneShortcut(sceneRef, function (scene)
                if not scene._windows:canOpenMenu() then return false end
                scene.tower:shortcut("Bag")
                return true
            end),
            transfer = bindSceneShortcut(sceneRef, function (scene)
                if not scene._windows:canOpenMenu() then return false end
                scene.tower:shortcut("Transfer")
                return true
            end),
            help = bindSceneShortcut(sceneRef, function (scene)
                if not scene._windows:canOpenMenu() then return false end
                scene.tower:open("Help")
                return true
            end),
        }
    )
    self._playerHUD:mount(assert(self:getUIManager()))
    local Overlay = require("Source.XX2.Overlay")
    self.tower = Overlay.new(self)
    self.tower:mount(assert(self:getUIManager()), Display.getGameSize())
    self.tower.root:setZOrder(5)
end

function Scene:cancelAutoPath()
    MapClickAutoPath.CancelForMap(self:getGameMap())
end

function Scene:_interruptGameClear(resumePlay)
    local session = self._gameClear
    if session == nil then
        return
    end
    session.operation:cancel()
    asyncio.cancel_task(session.task)
    self._gameClear = nil
    if resumePlay and self:canSubmitScore() then
        self.inst:beginPlayTime()
    end
end

function Scene:_cancelInteractions()
    if self.tower.fight then
        self.tower.fight:finish(false)
    end
    self:_interruptGameClear(false)
    self:_updateVirtualJoystickMovement(false)
    MapSceneBase._cancelInteractions(self)
    self._gameOverRequest = nil
    self._dialogue:cancel()
    self._windows:cancelAsyncOperations()
    self._tutorials:cancel()
end

function Scene:_disposeMapServices()
    self._tutorials:dispose()
    self._dialogue:dispose()
    -- An open feather selector may query the map as it releases focus.
    self._windows:dispose()
    self._maps:dispose()
    self.tower:dispose()
    self._playerHUD:dispose()
    self._regionTitleUI:dispose()
end

function Scene:refreshLocale()
    MapSceneBase.refreshLocale(self)
    self._tutorials:refreshLocale()
    self._dialogue:refreshLocale()
    self._windows:refreshLocale()
end

function Scene:onTick(deltaTime)
    if self._gameClear ~= nil and not self:canSubmitScore() then
        self:_interruptGameClear(false)
    end
    local progress = self.player.xx
    if progress.journeySeconds and progress.journeySeconds < 28800 and not progress.achievements.n22 then
        progress.journeySeconds = progress.journeySeconds + deltaTime / math.max(1, GlobalCore.TimeManager.getSpeed())
    end
    self.tower:update(deltaTime)
    self._tutorials:update()
    return MapSceneBase.onTick(self, deltaTime)
end

function Scene:_tickMap(deltaTime)
    self._dialogue:update()
    self._regionTitleUI:update(deltaTime)
    if LUDORK_ENABLE_VIRTUAL_JOYSTICK then
        self._playerHUD:setVirtualJoystickBounds(Input.getVirtualJoystickBounds())
    end
    if self._maps:isTransferInProgress() then
        self:_updateVirtualJoystickMovement(false)
        self:blockMapInput(1)
        return
    end
    self._mapClickMoveBlockedUntilLateTick = self:_isMapClickMoveBlocked()
    self:_updateVirtualJoystickMovement(not self._mapClickMoveBlockedUntilLateTick)
    MapSceneBase._tickMap(self, deltaTime)
    self:updatePrincess(deltaTime)
    if self._maps:canQueueTransfer() and self._windows:canOpenMenu() and Scene.IsMenuOpenTriggered() then
        self:openMenu()
    end
end

-- The princess walks to the hero's previous cell. Spawn on the floor layer
-- so the player always draws in front, including after stairs and flight.
function Scene:updatePrincess(dt)
    if not self.inst:getVariable("princess") then return end
    local map = self:getGameMap()
    local hero = self.player:getStepOriginCell()
    if not self.companion then
        local actor = assert(Data.GenActorFromClassPath("Data.Blueprints.XX2.Events.BP_Princess", "XX2_Companion"))
        actor:setMapPosition(sf.Vector2f.new(hero.x, hero.y))
        local layer = "floor"
        if self.inst:getCurrentMapPath() == "M1.json" then
            layer = self.inst:getVariable("flightReady") and "departure" or "gledi"
        end
        map:spawnActor(actor, layer)
        self.companion = { actor = actor, hero = hero, target = hero, x = hero.x, y = hero.y, elapsed = 1, row = 0 }
    end
    local f = self.companion
    if f.hero ~= hero then
        local dx, dy = f.hero.x - f.target.x, f.hero.y - f.target.y
        f.row = dx < 0 and 1 or dx > 0 and 2 or dy < 0 and 3 or 0
        f.x, f.y = f.target.x, f.target.y
        f.target, f.hero, f.elapsed = f.hero, hero, 0
    end
    if f.elapsed < .4 then
        -- Sprite 4128 places the footfall four source frames into each walk.
        local footfall = 4 / 26
        if f.elapsed < footfall and f.elapsed + dt >= footfall and (f.x ~= f.target.x or f.y ~= f.target.y) then
            Actions.Sound("princess")
        end
        f.elapsed = f.elapsed + dt
        local a = math.min(1, f.elapsed * 5)
        f.actor:setMapPosition(sf.Vector2f.new(f.x + (f.target.x - f.x) * a, f.y + (f.target.y - f.y) * a))
        map:updateActorOccupancy(f.actor)
        local phase = f.elapsed < .1 and 1 or f.elapsed < .2 and 3 or 0
        f.actor:setTextureRect(sf.IntRect.new(phase * 32, f.row * 32, 32, 32))
    end
end

function Scene:onLateTick(deltaTime)
    if self._maps:isTransferInProgress() then
        if self._maps:processCoveredTransfer() and self.companion then
            -- A same-world jump keeps the companion alive. Move her under
            -- the cover, before the first frame of the destination is shown.
            local f, hero = self.companion, self.player:getMapCell()
            f.hero, f.target, f.x, f.y, f.elapsed = hero, hero, hero.x, hero.y, 1
            f.actor:setMapPosition(sf.Vector2f.new(hero.x, hero.y))
            self:getGameMap():updateActorOccupancy(f.actor)
            f.actor:setTextureRect(sf.IntRect.new(0, f.row * 32, 32, 32))
        end
        return super(Scene, self).onLateTick(deltaTime)
    end
    if self._mapClickMoveBlockedUntilLateTick or self:_isMapClickMoveBlocked() then
        Scene.ConsumeMapClickMoveInput()
        self._mapClickMoveBlockedUntilLateTick = false
    end
    if self._mapInputBlockFrames > 0 then
        Scene.ConsumeMapClickMoveInput()
    end
    return super(Scene, self).onLateTick(deltaTime)
end

function Scene:loadMap(mapPath, initialPosition)
    self.companion = nil
    local from = self._maps:getMapFile()
    local mapFile = MapSceneBase.loadMap(self, mapPath, initialPosition)
    if self._maps:getMapFile() ~= mapFile then
        return assert(self._maps:getMapFile())
    end
    local region = self._maps:updateRegion()
    if region ~= nil then self._region=region end
    -- Only commit the one-way flight once the destination has loaded.
    if from == "M1.json" and mapFile == "O1.json" then self.inst:clearShops() end
    local elapsed = self.player.xx.journeySeconds
    if elapsed and elapsed < 28800 and mapFile:match("^Palace%d+/") then
        self.tower:award("n22")
    end
    Engine.publish(MotaEventKey.PlayerChanged, { owner = self.player, kind = PlayerChangeKind.Map })
    return mapFile
end

function Scene:_renderMap(deltaTime)
    self._maps:updateFloorPreparation()
    self._tutorials:updateUI(deltaTime)
    MapSceneBase._renderMap(self, deltaTime)
end

function Scene:_bindPlayer()
    MapSceneBase._bindPlayer(self)
    self._windows:rebindPlayer()
    self._playerHUD:setInstance(self.inst)
end

function Scene:applyPrimaryPlayer()
    self:_cancelPendingRequests()
    self:_cancelInteractions()
    self:_bindPlayer()
    local mapPath = assert(self.inst:getCurrentMapPath(), "Primary player has no stored map")
    self:gotoMapAndPos(mapPath, self.player:getMapCell())
end

function Scene:_drawCommonTipOverlay()
    super(Scene, self)._drawCommonTipOverlay()
    if self._regionTitleUI:getVisible() then
        self._regionTitleUI:draw()
    end
    self._tutorials:draw()
end

function Scene.IsMenuOpenTriggered()
    return Input.isMouseButtonTriggered(sf.Mouse.Button.Right, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getMenu(), true)
end

function Scene.ConsumeMapClickMoveInput()
    Input.isMouseButtonTriggered(sf.Mouse.Button.Left, true)
    Input.isTouchTap(true)
    Input.isTouchTriggered(true)
end

function Scene:_isMapClickMoveBlocked()
    return self:isTutorialBlocking() or self:isDialogueBlocking()
        or self._windows:isBlocking() or self._mapInputBlockFrames > 0
end

function Scene:_updateVirtualJoystickMovement(mapInputEnabled)
    if LUDORK_ENABLE_VIRTUAL_JOYSTICK then
        Input.setVirtualJoystickMovementEnabled(mapInputEnabled and not self:isInputBlocked()
                and self.player:getMoveEnabled() and not self.player:getForbiddenMoving()
                and not Transition.isTransitionPending() and not Transition.isInTransition())
        self.player:setVirtualJoystickMoveOffset(Input.getVirtualJoystickMoveOffset())
    end
end

function Scene:isTutorialBlocking()
    return self._tutorials:isBlocking()
end

function Scene:isDialogueBlocking()
    return self._maps:isTransferInProgress() or (self.tower ~= nil and self.tower.mode ~= nil)
        or self._gameClear ~= nil or self._dialogue:isBlocking()
end

function Scene:canSubmitScore()
    return self:isGameplayRequestActive() and self._gameOverRequest == nil
        and not self.player:isDestroyed() and self.player.attributes.HP > 0
        and (self._gameClear == nil or self._gameClear.operation:getStatus() == Engine.AsyncOperation.PENDING)
end

function Scene:runGameClear(settle)
    if self._gameClear ~= nil then
        return self._gameClear.operation
    end
    local operation = Engine.AsyncOperation.new()
    if not self:canSubmitScore() then
        operation:cancel()
        return operation
    end
    local task = asyncio.create_required_task(function ()
        local enabled = self.player:getMoveEnabled()
        self.player:setMoveEnabled(false)
        local _ <close> = setmetatable({}, {
            __close = function ()
                self._gameClear = nil
                if not self.player:isDestroyed() then
                    self.player:setMoveEnabled(enabled)
                    self:blockMapInput(2)
                end
                if operation:getStatus() == Engine.AsyncOperation.PENDING then
                    operation:cancel()
                end
            end,
        })
        if self:canSubmitScore() then
            settle(self, self._windows, self._dialogue)
            if self:canSubmitScore() then
                operation:complete(true)
            end
        end
    end)
    self._gameClear = { operation = operation, task = task }
    return operation
end

function Scene:requestGameOver(player, delay)
    assert(math.isFinite(delay) and delay >= 0, "Game over delay must be finite and non-negative")
    local gameMap = self._maps:peekGameMap()
    if not self:isGameplayRequestActive() or gameMap == nil or player ~= self.player or gameMap:getPlayer() ~= player
        or player:isDestroyed() or player:getMap() ~= gameMap or self._gameOverRequest ~= nil then
        return
    end
    local request = { player = player, gameMap = gameMap }
    self._gameOverRequest = request
    self:_interruptGameClear(false)
    local function finishGameOver()
        if not self:isGameplayRequestActive() or self._gameOverRequest ~= request or self.player ~= request.player
            or self._maps:peekGameMap() ~= request.gameMap or request.gameMap:getPlayer() ~= request.player
            or request.player:isDestroyed() or request.player:getMap() ~= request.gameMap then
            return
        end
        local SceneGameOver = require("Source.Scenes.SceneGameOver")

        self._gameplayRequestsActive = false
        self._gameOverRequest = nil
        SceneManager.setScene(SceneGameOver.new())
    end
    if delay == 0 then
        finishGameOver()
    else
        self:addTimer(delay, finishGameOver)
    end
end

function Scene:showMessage(name, message, refActor, localeArgs)
    return self:showMessageWithContext(name, message, refActor, localeArgs, Dialogue.CaptureLocalVars())
end

function Scene:showMessageWithContext(name, message, refActor, localeArgs, localVars)
    self:_interruptGameClear(true)
    return self._dialogue:showMessage(name, message, refActor, localeArgs, localVars)
end

function Scene:showVoiceMessage(name, message, voiceFileName, refActor, minDistance, spatial)
    return self:showVoiceMessageWithContext(
        name, message, voiceFileName, refActor, minDistance, spatial, Dialogue.CaptureLocalVars()
    )
end

function Scene:showVoiceMessageWithContext(name, message, voiceFileName, refActor, minDistance, spatial, localVars)
    self:_interruptGameClear(true)
    return self._dialogue:showVoiceMessage(name, message, voiceFileName, refActor, minDistance, spatial, localVars)
end

function Scene:showSelection(name, options, refActor, allowCancel, localeArgs)
    return self:showSelectionWithContext(name, options, refActor, allowCancel, localeArgs, Dialogue.CaptureLocalVars())
end

function Scene:showSelectionWithContext(name, options, refActor, allowCancel, localeArgs, localVars)
    self:_interruptGameClear(true)
    return self._dialogue:showSelection(name, options, refActor, allowCancel, localeArgs, localVars)
end

function Scene:requestFloorStep(teleporter, step)
    -- These landings temporarily have no opposite stair. Keep the arrival at
    -- the same cell and let MapSession record both ends of the transfer.
    local here = self.inst:getCurrentMapPath()
    if here == "R2.json" and step == -1 and not self.inst:getVariable("demonDead") then
        return self._maps:requestMapTransfer(teleporter, "R1.json", teleporter:getTeleportPosition(), true)
    end
    if here == "M24.json" and step == 1 and not self.inst:getVariable("mageDead") then
        return self._maps:requestMapTransfer(teleporter, "M25.json", teleporter:getTeleportPosition(), true)
    end
    if here == "M2.json" and step == -1 and self.inst:getVariable("mageDead") and not self.inst:getVariable("kingDead") then
        return self._maps:requestMapTransfer(teleporter, "M1.json", teleporter:getTeleportPosition(), true)
    end
    return self._maps:requestFloorStep(teleporter, step)
end

function Scene:requestMapTransfer(teleporter, mapPath, position, record)
    return self._maps:requestMapTransfer(teleporter, mapPath, position, record)
end

function Scene:requestTeleporterTransfer(
    targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection, prepared
)
    return self._maps:requestTeleporterTransfer(
        targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection, prepared
    )
end

function Scene:tryCenterSymmetricTeleport()
    return self._maps:tryCenterSymmetricTeleport()
end

function Scene:tryAdjacentFloorSamePos(step)
    return self._maps:tryAdjacentFloorSamePos(step)
end

function Scene:resolveRegionMapPath(mapKey)
    return self._maps:resolveRegionMapPath(mapKey)
end

function Scene:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker)
    return self._maps:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker)
end

function Scene:clearFloorMapPreviewCache()
    return self._maps:clearFloorMapPreviewCache()
end

function Scene:onInput()
    if self._maps:isTransferInProgress() then return end
    -- Resolve context-specific keys before a modal can consume Confirm.
    if self.tower and self.tower.mode == "Combat" and self:_dispatchHotKeys("battle") then
        return
    end
    if self.tower and self.tower:input() then return end
    if self._windows:canOpenMenu() then
        if Input.getKeyPressed(sf.Keyboard.Key.LBracket, true, false, false, true, false) then
            self:quickSave()
            return
        end
        if Input.getKeyPressed(sf.Keyboard.Key.RBracket, true, false, false, true, false) then
            self:quickLoad()
            return
        end
    end
    MapSceneBase.onInput(self)
end

function Scene:showEnemyBook()
    return self._windows:showEnemyBook()
end

function Scene:showFloorTeleporter()
    return self._windows:showFloorTeleporter()
end

function Scene:showShopRecords()
    return self._windows:showShopRecords()
end

function Scene:openMenu()
    return self._windows:openMenu()
end

function Scene:openItemUI()
    return self._windows:openItemUI()
end

function Scene:openEquipUI()
    return self._windows:openEquipUI()
end

function Scene:quickSave()
    return self._windows:quickSave()
end

function Scene:quickLoad()
    return self._windows:quickLoad()
end

function Scene:openPlayerName()
    return self._windows:openPlayerName()
end

function Scene:openShop(buyItemIDs, canSell, actor)
    return self._windows:openShop(buyItemIDs, canSell, actor)
end

function Scene:openAttrShop(actor, shopName, shopDescription, abilities, priceRef, priceIncrement, moneyName)
    return self._windows:openAttrShop(actor, shopName, shopDescription, abilities, priceRef, priceIncrement, moneyName)
end

function Scene:getFloorMapPreviewRevision(mapKey)
    return self._maps:getFloorMapPreviewState(mapKey)
end

function Scene.FindRegionForMap(mapFile)
    return MapSession.FindRegionForMap(mapFile)
end

function Scene.NormaliseRegionMapName(mapPath)
    return MapSession.NormaliseRegionMapName(mapPath)
end

return class(Scene, GameplayScene)
