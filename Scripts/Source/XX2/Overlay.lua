local Engine = require("Engine")
local Core = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.TowerOverlay")
local Locale = require("Source.Locale.Core")
local Actions = require("Source.XX2.Actions")
---@class Source.XX2.Overlay: Internal.UIBase.UiController
local Controller = {}
local K = sf.Keyboard.Key
local Input = Engine.Input
local pages = { "Npc", "Self", "Tip", "Door", "Blade", "Guard", "Trophy", "Help", "Choice", "Combat", "Death" }
local function loc(key)
    return Locale.GetContent("XX_" .. key)
end
local function tr(text)
    return Locale.ApplyStringLocaleFormat(text)
end
local function pressed(key)
    return Input.getKeyPressed(key, true)
end
---@return string[]
local function wrap(text, width)
    local lines = { "" }
    local count = 0
    for _, code in utf8.codes(text) do
        local char = utf8.char(code)
        local w = code < 128 and 1 or 2
        if char == "\n" or count + w > width then
            lines[#lines + 1] = ""
            count = 0
        end
        if char ~= "\n" then
            lines[#lines] = lines[#lines] .. char
            count = count + w
        end
    end
    return lines
end
local shortcuts = { "Book", "Flight", "Shop", "Door" }
local pad = Engine.JoystickButton
local shortcutKeys = { pad.getX, pad.getY, pad.getLB, pad.getRB }
local function padShortcut()
    for i, key in ipairs(shortcutKeys) do
        if Input.isAnyJoystickButtonTriggered(key(), true) then return shortcuts[i] end
    end
end
function Controller:bind()
    self.c = self.ui.controls
    self.c.Unlock:setVisible(false)
    local function bind(name, command)
        Actions.BindButton(self, name, function (owner) owner:input(command) end)
    end
    for _, control in ipairs({ "Continue", "BladeApply", "BladeEnter", "GuardApply", "GuardEnter" }) do
        bind(control, "Confirm")
    end
    for _, control in ipairs({ "HelpClose", "HelpBody", "TrophyClose", "BladeQuit", "GuardQuit" }) do
        bind(control, "Cancel")
    end
    for _, control in ipairs({ "Previous", "Next", "Retreat", "Critical", "SwordSkill", "Breathe" }) do
        bind(control, control)
    end
    for i, shortcut in ipairs(shortcuts) do
        bind("ShortcutButton" .. (i - 1), shortcut)
    end
    for control, yes in pairs({ DoorUse = true, DoorCancel = false, ConfirmYes = true, ConfirmNo = false }) do
        Actions.BindButton(
            self, control,
            function (owner)
                owner:input(yes and "Yes" or "No")
            end,
            function (owner)
                if owner.yes ~= yes then
                    owner.yes = yes
                    owner:choiceLabels()
                end
            end
        )
    end
    self:display(nil)
end
function Controller:display(mode)
    for _, name in ipairs(pages) do
        self.c[name]:setVisible(name == mode)
    end
    self.c.Continue:setVisible(mode == "Npc" or mode == "Self" or mode == "Tip" or mode == "Death")
    self.mode = mode
end
function Controller:begin(mode, back)
    local p = self.model.player
    if not self.mode then self.restore=p:getMoveEnabled() end
    p:setMoveEnabled(false)
    self.back = back
    self.delay = 0.08
    self:display(mode)
    self.model:blockMapInput(3)
end
function Controller:finish(result)
    local op, back = self.op, self.back
    self.op, self.back = nil, nil
    self:display(nil)
    self.model.player:setMoveEnabled(self.restore ~= false)
    self.model:blockMapInput(3)
    if back then back(result~=false) end
    if op then op:complete(result~=false) end
end
function Controller:message(name, text, face)
    local prefix = face == "hero" and "Self" or "Npc"
    self:begin(prefix)
    self.op = Engine.AsyncOperation.new()
    self:setText(prefix .. "Name", tr(name))
    self:setProperty(prefix .. "Face", "texture", "/Game/Assets/Characters/XX2/" .. face .. ".png")
    self.c[prefix .. "Face"]:setTextureRect(sf.IntRect.new(0, 0, 32, 32))
    self.portraitTime = 0
    self.portraitInterval = (face == "h11" and 5 or 4) / 26
    local content = tr(text):gsub("@charge", tostring(self.model.inst:getVariable("maxcharge")))
    self.lines = wrap(content, 32)
    self.line = 1
    self:refreshMessage()
    return self.op
end
function Controller:refreshMessage()
    for j = 0, 3 do
        self:setText(self.mode .. "Line" .. j, self.lines[self.line + j] or "")
    end
end
function Controller:showTip(text)
    self:begin("Tip")
    self:setText("TipLabel", text)
end
function Controller:notice(text, itemID)
    Actions.Sound(157)
    self.model._playerHUD:refresh()
    if itemID then
        local inst = self.model.inst
        if inst:getCachedNewItem(itemID) then return end
        inst:setCachedNewItem(itemID)
    end
    self:showTip(tr(text))
    if not itemID then
        self.op = Engine.AsyncOperation.new()
        return self.op
    end
end
function Controller:saved(slot)
    self:showTip((Locale.GetContent("QUICK_SAVE"):gsub("{slot}", tostring(slot))))
end
function Controller:ask(text, action)
    self:begin("Choice", action)
    self.op = Engine.AsyncOperation.new()
    self.yes = true
    self:setText("ChoiceText", tr(text))
    self:choiceLabels()
    return self.op
end
function Controller:choiceLabels()
    if self.mode == "Door" then
        self.c.DoorFrame:setVisible(self.yes)
        self.c.DoorNo:setVisible(not self.yes)
        return
    end
    self:setText("Yes", (self.yes and "▶ " or "") .. loc("YES"))
    self:setText("No", (not self.yes and "▶ " or "") .. loc("NO"))
    self.view:reflow()
end
local function awardKey(i)
    if i<=6 then return "g"..(i-1) end
    return "n" .. (i - 7)
end
local function achievement(key, desc)
    return loc(key:sub(1, 1) .. "achievement" .. (desc and "_desc_" or "_") .. key:sub(2))
end
function Controller:award(key)
    local v = self.model.inst:getVariables()
    if v.achievements[key] then return end
    v.achievements[key] = true
    v.pendingAwards = v.pendingAwards or {}
    v.pendingAwards[#v.pendingAwards + 1] = key
end

local unlockFrames = require("Source.XX2.UnlockFrames")
local function showLayer(image, cfg, frame)
    image:setVisible(frame <= cfg.count)
    if frame > cfg.count then return end
    local index = frame - 1
    image:setTextureRect(sf.IntRect.new(index % cfg.cols * cfg.w, index // cfg.cols * cfg.h, cfg.w, cfg.h))
end

function Controller:updateUnlock(dt)
    local inst = self.model.inst
    if self.unlockOwner ~= inst then
        self.unlockOwner = inst
        self.unlock = nil
        self.c.Unlock:setVisible(false)
    end
    local queue = inst:getVariables().pendingAwards
    if not self.unlock then
        if not queue or #queue == 0 or self.mode or self.model._windows:isBlocking()
            or self.model:isDialogueBlocking() or self.model._maps:isTransferInProgress() then return end
        -- Flash uses pending_achievement.pop(). Preserve the in-flight entry in saves.
        local slot = #queue
        local key = queue[slot]
        local icon = assert(tonumber(key:sub(2))) + (key:sub(1,1) == "g" and 1 or 7)
        self.unlock = { frame = 0, elapsed = 0, slot = slot, key = key }
        self:setProperty("UnlockBadge", "texture", "/Game/Assets/System/XX2/Achievement" .. icon .. ".png")
        self:setText("UnlockName", "「" .. achievement(key, false) .. "」")
        self.view:reflow()
        self.c.Unlock:setVisible(true)
    end
    local anim = self.unlock
    anim.elapsed = anim.elapsed + dt
    local frame = math.min(103, 1 + math.floor(anim.elapsed * 26))
    if frame == anim.frame then return end
    for n = anim.frame + 1, frame do
        local id = unlockFrames.sounds[tostring(n)]
        if id then Actions.Sound(id) end
    end
    anim.frame = frame
    local visible = frame >= 19 and frame < 93
    self.c.UnlockName:setVisible(visible)
    self.c.UnlockBadge:setVisible(visible)
    showLayer(self.c.UnlockBack, unlockFrames.layers.Back, frame)
    showLayer(self.c.UnlockFront, unlockFrames.layers.Front, frame)
    if frame == 103 then
        self.c.Unlock:setVisible(false)
        table.remove(queue, anim.slot)
        self.unlock = nil
    end
end
function Controller:renderMedal()
    local earned = self.model.inst:getVariables().achievements
    local i = self.index
    local key = awardKey(i)
    local count = 0
    for j = 1, 45 do
        if earned[awardKey(j)] then count=count+1 end
    end
    self:setText("Count", count .. " / 45")
    self:setText("Number", "#" .. i)
    self:setText("AwardTitle", earned[key] and "「" .. achievement(key, false) .. "」" or loc("UNKNOWN"))
    local lines = wrap(achievement(key, true), 34)
    self:setText("AwardDesc", lines[1] or "")
    self:setText("AwardDesc2", lines[2] or "")
    self:setProperty("MedalIcon", "texture", "/Game/Assets/System/XX2/Achievement" .. i .. ".png")
    self.c.MedalIcon:setColour(sf.Color.new(255, 255, 255, earned[key] and 255 or 26))
end
function Controller:open(mode, back)
    local v = self.model.inst:getVariables()
    local p = self.model.player
    if mode == "Transfer" then
        Actions.Sound(3919)
        return
    end
    if mode == "Music" then
        Core.AudioManager.setMusicOn(not Core.AudioManager.getMusicOn())
        return
    end
    if mode == "Reset" then
        self:ask(loc("RESET"), function (ok)
            if ok then
                local Title = require("Source.Scenes.SceneTitle")
                Core.SceneManager.setScene(Title.new())
            end
        end)
        return
    end
    if mode == "Door" then
        local cell = p:getMapCell()
        local x, y = cell.x + (p.faceX or 0), cell.y + (p.faceY or -1)
        if x >= 0 and x < 11 and y >= 0 and y < 11 then
            for _, a in ipairs(self.model:getGameMap():getActorsAt(x, y)) do
                local tag = a:getMapTag()
                if tag and tag:match("_s1$") and not a:isDestroyed() then
                    self:begin("Door", function (ok)
                        if ok and v.door > 0 and self.model:replaceDoorWall(a) then
                            v.door = v.door - 1
                            self.model._playerHUD:refresh()
                        end
                    end)
                    self.yes = true
                    self:setText("DoorCount", tostring(v.door))
                    self:choiceLabels()
                    return
                end
            end
        end
        Actions.Sound(3919)
        return
    end
    self:begin(mode, back)
    if mode == "Trophy" then
        self.index = 1
        self:renderMedal()
    elseif mode == "Help" then
        local device = Input.getInputHintDevice()
        local gamepad = device == Engine.InputHintDevice.Gamepad
        local touch = device == Engine.InputHintDevice.Touch or LUDORK_MOBILE and not gamepad
        local rows = {}
        for line in loc(gamepad and "HELP_PAD" or touch and "HELP_TOUCH" or "HELP"):gmatch("[^|]+") do
            rows[#rows + 1] = line
        end
        if not gamepad and not touch then
            if p:hasItem("Teleport") then rows[#rows+1]=loc("FLY") end
            if v.book then rows[#rows+1]=loc("W") end
            if v.shield then rows[#rows+1]=loc("H") end
        end
        for i = 0, 13 do
            self:setText("HelpLine" .. i, rows[i + 1] or "")
        end
        local keys = gamepad and { "X", "Y", "LB", "RB" } or { "D", "F", "V", "T" }
        local flight = p:hasItem("Teleport")
        local available = { p:hasItem("EnemyBook"), flight, flight and #self.model.inst:getShops() > 0, v.door > 0 }
        local i = 0
        for label in loc("SHORTCUTS"):gmatch("[^|]+") do
            local enabled = available[i + 1]
            self.c["ShortcutButton" .. i]:setActive(enabled)
            self.c["Shortcut" .. i]:setColour(enabled and sf.Color.new(255, 243, 83) or sf.Color.new(164, 164, 164))
            self:setText("Shortcut" .. i, touch and label or keys[i + 1] .. "  " .. label)
            i = i + 1
        end
        self.view:reflow()
    else
        local learned = mode == "Blade" and v.book == true
        self.c[mode .. "Icon"]:setVisible(learned == true)
        self:setText(mode .. "Equipped", learned and v.equipped and loc("EQUIPPED") or "")
        self:setText(mode .. "Name", learned and loc("BLADE_NAME") or "")
        self:setText(mode .. "Need", learned and loc("NEED") or "")
        self:setText(mode .. "Cost", learned and loc("COST") or "")
        local lv = p.attributes.LEVEL
        local lines = wrap(learned and string.format(loc("BLADE_DESC"), lv, math.floor(lv * 1.5 + 0.5), lv) or "", 40)
        for j = 0, 3 do
            self:setText(mode .. "Desc" .. j, lines[j + 1] or "")
        end
    end
end
function Controller:shop(actor, kind)
    local mota = require("GlobalFunctions.Mota")
    local offers = {
        gold = { { HP = 400, ATK = 3, DEF = 3 }, "ShopPrice", 1, "GOLD" },
        xp = { { LEVEL = 1, ATK = 1, DEF = 2 }, { 70, 20, 20 }, 0, "EXP" },
        door = { { HP = 1 }, 30, 0, "GOLD" },
        blue = { { DEF = 4 }, 50, 0, "GOLD" },
    }
    if kind=="door" then self.model._playerHUD:refresh() end
    local item = offers[kind]
    return mota.OpenAttrShop(
        actor, "{XX_" .. kind:upper() .. "}", "{XX_" .. kind:upper() .. "_DESC}", table.unpack(item)
    )
end
function Controller:battle(actor, onResolved)
    local Battle = require("Source.XX2.Battle")
    self:begin("Combat", onResolved)
    self.fight = Battle.new(self, actor)
end
function Controller:shortcut(action)
    if action == "Book" then
        self.model:showEnemyBook()
    elseif action == "Flight" then
        self.model:showFloorTeleporter()
    elseif action == "Shop" then
        self.model:showShopRecords()
    elseif action == "Door" then
        self:open("Door")
    end
end
function Controller:input(command)
    local m = self.mode
    if not m then
        if command or not self.model._windows:canOpenMenu() then return false end
        if Input.isAnyJoystickButtonTriggered(pad.getView(), true) then
            self:open("Help")
            return true
        end
        local shortcut = padShortcut()
        if not shortcut then return false end
        self:shortcut(shortcut)
        return true
    end
    local ok = command == "Confirm" or Actions.Confirm()
    local cancel = command == "Cancel" or Actions.Back()
    if self.delay>0 then return true end
    if m == "Combat" or m == "Death" then
        assert(self.fight):input(ok, cancel, command)
        return true
    end
    if m == "Self" or m == "Npc" then
        if ok then
            if self.line + 4 <= #self.lines then
                self.line = self.line + 4
                self:refreshMessage()
            else
                self:finish(true)
            end
        end
    elseif m == "Choice" or m == "Door" then
        if command == "Yes" or command == "No" then
            self.yes = command == "Yes"
            ok = true
        elseif Actions.Step() ~= 0 then
            self.yes = not self.yes
            self:choiceLabels()
        end
        if m == "Door" and ok and self.yes and self.model.inst:getVariable("door") <= 0 then
            Actions.Sound(3919)
            return true
        end
        if ok or cancel then self:finish(self.yes and not cancel) end
    elseif m == "Trophy" then
        local diff = command == "Previous" and -1 or command == "Next" and 1 or Actions.Step()
        if diff ~= 0 then
            self.index = math.max(1, math.min(45, self.index + diff))
            self:renderMedal()
            Actions.Sound(3917)
        elseif cancel or ok or pressed(K.P) then
            self:finish()
        end
    elseif m == "Blade" or m == "Guard" then
        if cancel or pressed(m == "Blade" and K.W or K.H) then
            self:finish()
        elseif ok then
            local v = self.model.inst:getVariables()
            local p = self.model.player
            if m == "Blade" and v.book and p.attributes.HP > 50 and p.attributes.LEVEL >= 1 then
                if not v.equipped then
                    p:addAttr("HP", -50)
                    v.equipped = true
                end
                self:finish()
            else
                Actions.Sound(3919)
            end
        end
    elseif m == "Help" then
        local shortcut = command or padShortcut()
        if not shortcut then
            if pressed(K.D) then
                shortcut = "Book"
            elseif pressed(K.F) then
                shortcut = "Flight"
            elseif pressed(K.V) then
                shortcut = "Shop"
            elseif pressed(K.T) then
                shortcut = "Door"
            end
        end
        if ok or cancel or pressed(K.L) or Input.isAnyJoystickButtonTriggered(pad.getView(), true) then
            self:finish()
        elseif shortcut then
            self:finish()
            self:shortcut(shortcut)
        end
    elseif ok or cancel then
        self:finish()
    end
    return true
end
function Controller:update(dt)
    if self.delay then self.delay=self.delay-dt end
    if self.mode == "Npc" then
        -- The two poses are at opposite ends of each four-cell NPC strip.
        local interval = self.portraitInterval
        local prev = self.portraitTime
        self.portraitTime = (prev + dt) % (2 * interval)
        if (prev < interval) ~= (self.portraitTime < interval) then
            self.c.NpcFace:setTextureRect(sf.IntRect.new(self.portraitTime < interval and 0 or 96, 0, 32, 32))
        end
    end
    self.check = (self.check or 0) + dt
    if self.check >= 0.5 then
        self.check = 0
        local p = self.model.player
        local a = p.attributes
        if a.HP>5000 then self:award("g3") end
        if a.EXP>280 then self:award("n37") end
        if a.GOLD>1000 then self:award("n38") end
        if a.ATK>100 and a.DEF>100 then self:award("n25") end
        if p:getItemCount("KEY_R")>9 then self:award("n10") end
        if p.xx.kills>1200 then self:award("n36") end
    end
    self:updateUnlock(dt)
    if self.mode=="Combat" or self.mode=="Death" then assert(self.fight):tick(dt) end
end
return Ui.Define(View, Controller)
