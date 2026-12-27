local Engine = require("Engine")
local Core = require("GlobalCore")
local Item = require("Enums.GeneralData.Item")
local Inventory = require("Source.XX2.Inventory")
local Catalog = require("Source.XX2.Catalog")
local SceneNodes = require("GlobalFunctions.Scene")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.TowerOverlay")
local Locale = require("Source.Locale.Core")
local MapDisplayName = require("Source.Utils.MapDisplayName")
local FaceBook = require("Source.XX2.FaceBook")
local Actions = require("Source.XX2.Actions")
---@class Source.XX2.Overlay: Internal.UIBase.UiController
local Controller = {}
local TowerFlight = require("Source.Configs.TowerFlight")
local Skills = require("Source.XX2.Skills")
local K = sf.Keyboard.Key
local Input = Engine.Input
local pages = {
    "Npc",
    "Self",
    "Tip",
    "VaultNotice",
    "Door",
    "Blade",
    "Guard",
    "Trophy",
    "Help",
    "Choice",
    "FaceBook",
    "SilverGuide",
    "Bag",
    "Transfer",
    "Combat",
    "Death",
}
local function loc(key)
    return Locale.GetContent("XX_" .. key)
end
local function tr(text)
    return Locale.ApplyStringLocaleFormat(text)
end
local function pressed(key)
    return Input.getKeyPressed(key, true)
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
    require("Source.XX2.Silver").Bind(self)
    FaceBook.Bind(self)
    for i = 1, 5 do
        Actions.BindButton(
            self, "GuideHit" .. i,
            function (owner)
                owner:input("GuideRow" .. i)
            end,
            function (owner)
                if owner.mode == "SilverGuide" then owner:selectGuide(i) end
            end
        )
    end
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
    for _, control in ipairs({ "Previous", "Next", "Retreat", "Critical", "SwordSkill", "ShieldSkill", "Breathe" }) do
        bind(control, control)
    end
    for _, mode in ipairs({ "Blade", "Guard" }) do
        for i in ipairs(Skills.books(mode)) do
            bind(mode .. "Slot" .. (i - 1), "Skill" .. i)
        end
    end
    bind("BagQuit", "Cancel")
    bind("BagConfirm", "Confirm")
    for _, name in ipairs({ "BagHerb", "BagTonic", "BagHero", "BagPrincess", "BagBack" }) do
        bind(name, name)
    end
    bind("TransferConfirm", "Confirm")
    bind("TransferQuit", "Cancel")
    bind("AddLife", "Previous")
    bind("LessLife", "Next")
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
    local battleDefeat = mode == "Death" and self.fight ~= nil
    for _, name in ipairs(pages) do
        self.c[name]:setVisible(name == mode or (battleDefeat and name == "Combat"))
    end
    self.c.Continue:setVisible(
        mode == "Npc" or mode == "Self" or mode == "Tip" or mode == "VaultNotice" or mode == "Death"
    )
    self.c.CombatNumbers:setVisible(mode == "Combat")
    self.mode = mode
    if mode == "Death" then
        self.delay = 0.2
        Core.AudioManager.stopMusic("BGM")
        Core.AudioManager.stopMusic("BGS")
        Core.AudioManager.stopSound()
        self:playAnimation("Defeat", "Death", function ()
            if self.mode == "Death" then Actions.Sound("defeat") end
        end)
        self:playAnimation("Defeat", "Over", function ()
            if self.mode == "Death" then self:finishDefeat() end
        end)
    end
end
function Controller:finishDefeat()
    if self.fight then
        self.fight.state = "done"
    end
    local Title = require("Source.Scenes.SceneTitle")
    Core.SceneManager.setScene(Title.new())
end
function Controller:showRecovery(name, amount)
    if amount <= 0 then return end
    local control = self:requireControl(name)
    self:setText(name, "+" .. amount)
    control:setVisible(true)
    self:playAnimation("Recover", name, function ()
        control:setVisible(false)
    end)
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
    if op then op:complete(result == nil or result) end
end
function Controller:message(name, text, face)
    local prefix = (face == "hero" or face == "h9") and "Self" or "Npc"
    self:begin(prefix)
    self.op = Engine.AsyncOperation.new()
    self:setText(prefix .. "Name", tr(name))
    local path = "/Game/Assets/Characters/XX2/" .. face .. ".png"
    if prefix == "Self" then
        self:setProperty("SelfFace", "texture", path)
        self.c.SelfFace:setTextureRect(sf.IntRect.new(0, 0, 32, 32))
    else
        self.c.NpcFace:setCharacter(
            Core.TextureManager.load(path), sf.IntRect.new(0, 0, 32, 32), sf.Vector2f.new(1, 1), face ~= "i23",
            (face == "h11" and 2.5 or 2) / 26
        )
    end
    local content = tr(text):gsub("@charge", tostring(self.model.inst:getVariable("maxcharge")))
    content = content:gsub("@(%a+)", function (field)
        return tostring(self.model.inst:getVariable(field))
    end)
    local body = self.c[prefix .. "Body"]
    self.lines = string.split(Engine.TextLayout.wrapPlainText(content, 235, body), "\n")
    self.line = 1
    self:refreshMessage()
    return self.op
end
function Controller:refreshMessage()
    local last = math.min(#self.lines, self.line + 3)
    self:setText(self.mode .. "Body", table.concat(self.lines, "\n", self.line, last))
    self.view:reflow()
end
function Controller:showTip(text)
    self:begin("Tip")
    self:setText("TipLabel", text)
    self.view:reflowControl("Tip", self.c.Tip:getSize())
end
function Controller:showVaultNotice(cell)
    self:begin("VaultNotice")
    local map = self.model:getGameMap()
    local current = assert(self.model.inst:getCurrentMapPath())
    local name = MapDisplayName.GetCached(current, current, Locale.DEFAULT_LANGUAGE)
    self:setText("VaultMessage", string.format(loc("VAULT_HINT"), name))
    self.view:reflow()
    -- Keep the first point's animation visible, even at the lower edge of the map.
    local pos = map:worldToUIScreenPosition(sf.Vector2f.new(cell.x * 32 + 16, cell.y * 32 + 16))
    if pos.y > 275 then
        self:playAnimation("Above", "VaultNotice")
    else
        self:stopAnimation("Above", "VaultNotice")
    end
end
function Controller:notice(text, itemID)
    Actions.Sound("message")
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
function Controller:openBook(greeting, rescue)
    return FaceBook.Open(self, greeting, rescue)
end
local GUIDE_ROWS = 5
function Controller:selectGuide(index)
    self.index = index
    self:playAnimation("Row" .. index, "GuideCursor")
end
function Controller:openSilverGuide(rest)
    self:begin("SilverGuide")
    self.op = Engine.AsyncOperation.new()
    self.c.GuideFace:resetAnimation()
    self.c.CaveLabels:setVisible(not rest)
    self.c.AdviceLabels:setVisible(rest)
    local text = loc(rest and "wsilvertalk2" or "wsilvertalk")
    self:setText("GuideWelcome", Engine.TextLayout.wrapPlainText(text, 140, self.c.GuideWelcome))
    self.view:reflow()
    self:selectGuide(1)
    return self.op
end
-- Let each slot centre its own glyph bounds, even when a line ends in punctuation.
local function setCenteredLines(view, name, text, width)
    local control = view:requireControl(name)
    ---@cast control Engine.PlainText
    local lines = string.split(Engine.TextLayout.wrapPlainText(text, width, control), "\n")
    view:setText(name, lines[1] or "")
    view:setText(name .. "2", table.concat(lines, "\n", 2))
end

function Controller:ask(text, action)
    self:begin("Choice", action)
    self.op = Engine.AsyncOperation.new()
    self.yes = true
    setCenteredLines(self, "ChoiceText", tr(text), 282)
    self:choiceLabels()
    return self.op
end
function Controller:choiceLabels()
    if self.mode == "Door" then
        self.c.DoorFrame:setVisible(self.yes)
        self.c.DoorNo:setVisible(not self.yes)
        return
    end
    self:setText("Yes", loc("YES"))
    self:setText("No", loc("NO"))
    self.view:reflow()
    self:stopAnimation("Focus", self.yes and "No" or "Yes")
    self:playAnimation("Focus", self.yes and "Yes" or "No")
    if self.yes then
        self:stopAnimation("No", "ChoiceArrow")
    else
        self:playAnimation("No", "ChoiceArrow")
    end
end
local function awardKey(i, standalone)
    if i<=6 then return "g"..(i-1) end
    return (standalone and "b" or "n") .. (i - 7)
end
local function awardIcon(key)
    local offsets = { g = 1, n = 7, b = 46 }
    return assert(tonumber(key:sub(2))) + offsets[key:sub(1, 1)]
end
local function standaloneRun(v)
    return v.silver and v.silver.standalone
end
local function achievement(key, desc)
    return loc(key:sub(1, 1) .. "achievement" .. (desc and "_desc_" or "_") .. key:sub(2))
end
function Controller:award(key)
    local v = self.model.inst:getVariables()
    if standaloneRun(v) and key:sub(1, 1) == "n" then return end
    if v.achievements[key] then return end
    v.achievements[key] = true
    v.pendingAwards = v.pendingAwards or {}
    v.pendingAwards[#v.pendingAwards + 1] = key
end

function Controller:updateUnlock()
    local inst = self.model.inst
    if self.unlockOwner and self.unlockOwner ~= inst then
        self:stopAnimation("Award", "Unlock")
        self:stopAnimation("Award", "UnlockFlash")
        self:stopAnimation("Award", "UnlockGlow")
        self.unlockOwner = nil
        self.c.Unlock:setVisible(false)
    end
    if self.unlockOwner then
        self.c.Unlock:setVisible(not self.mode and not self.model._windows:isBlocking())
        return
    end
    local queue = inst:getVariables().pendingAwards
    if not queue or #queue == 0 or self.mode or self.model._windows:isBlocking() or self.model:isDialogueBlocking()
        or self.model._maps:isTransferInProgress() then
        return
    end
    -- Preserve the in-flight award in saves, including when a menu covers it.
    local slot = #queue
    local key = assert(queue[slot])
    self.unlockOwner = inst
    self:setProperty("UnlockBadge", "texture", "/Game/Assets/System/XX2/Achievement" .. awardIcon(key) .. ".png")
    self:setText("UnlockName", "「" .. achievement(key, false) .. "」")
    self.view:reflow()
    self.c.Unlock:setVisible(true)
    self:playAnimation("Award", "UnlockContent")
    self:playAnimation("Award", "UnlockFlare")
    self:playAnimation("Award", "UnlockSpark")
    self:playAnimation("Award", "UnlockRing")
    self:playAnimation("Award", "UnlockHalo")
    self:playAnimation("Award", "Unlock", function ()
        if self.c.Unlock:getVisible() then Actions.Sound("awardFlash") end
    end)
    self:playAnimation("Award", "UnlockFlash", function ()
        if self.c.Unlock:getVisible() then Actions.Sound("awardBadge") end
    end)
    self:playAnimation("Award", "UnlockGlow", function ()
        if self.c.Unlock:getVisible() and self.model:getGameInstance() == inst then
            table.remove(queue, slot)
        end
        self.c.Unlock:setVisible(false)
        self.unlockOwner = nil
    end)
end
function Controller:renderMedal()
    local v = self.model.inst:getVariables()
    local earned = v.achievements
    local standalone = standaloneRun(v)
    local total = standalone and 11 or 45
    local i = self.index
    local key = awardKey(i, standalone)
    local count = 0
    for j = 1, total do
        if earned[awardKey(j, standalone)] then count=count+1 end
    end
    self:setText("Count", "(" .. count .. ")")
    self:setText("Number", tostring(i))
    self:setText("AwardTotal", tostring(total))
    self:setText("AwardTitle", earned[key] and "「" .. achievement(key, false) .. "」" or loc("UNKNOWN"))
    local description = "「" .. achievement(key, true) .. "」"
    setCenteredLines(self, "AwardDesc", description, 234)
    local colour = earned[key] and sf.Color.Yellow or sf.Color.White
    self.c.AwardTitle:setColour(colour)
    self.c.AwardDesc:setColour(colour)
    self.c.AwardDesc2:setColour(colour)
    self:setProperty("MedalIcon", "texture", "/Game/Assets/System/XX2/Achievement" .. awardIcon(key) .. ".png")
    self.view:reflowControl("Trophy", self.c.Trophy:getSize())
    if i == 1 then
        self:playAnimation("EndPage", "PrevArrow")
    else
        self:stopAnimation("EndPage", "PrevArrow")
    end
    if i == total then
        self:playAnimation("EndPage", "NextArrow")
    else
        self:stopAnimation("EndPage", "NextArrow")
    end
    if earned[key] then
        self:stopAnimation("Locked", "MedalIcon")
    else
        self:playAnimation("Locked", "MedalIcon")
    end
end
function Controller:open(mode, back, slot)
    local v = self.model.inst:getVariables()
    local p = self.model.player
    if mode == "Bag" then
        if not p:hasItem(Item.AdventureBag) then
            Actions.Sound("error")
            return
        end
        self:begin("Bag", back)
        self.bagItem = 1
        self.bagTarget = nil
        self:renderBag()
        return
    end
    if mode == "Transfer" then
        if not Inventory.CanUse(p, Item.LifeConverter) then
            Actions.Sound("error")
            return
        end
        self:begin(mode, back)
        self.amount = 0
        self:transfer(0, false)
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
        local wall = Inventory.FrontWall(p)
        if not wall or not p:hasItem(Item.TowerDoorSpell) then
            Actions.Sound("error")
            return
        end
        self:begin("Door", function (ok)
            if not ok or p ~= self.model:getPlayer() or Inventory.FrontWall(p) ~= wall then return end
            if not p:removeItem(Item.TowerDoorSpell, 1) then return end
            Actions.Sound("ok")
            SceneNodes.RecordAndDestroyActor(wall)
            self.model:clearFloorMapPreviewCache()
            self.model._playerHUD:refresh()
        end)
        self.yes = true
        self:setText("DoorCount", tostring(p:getItemCount(Item.TowerDoorSpell)))
        self.view:reflowControl("Door", self.c.Door:getSize())
        self:choiceLabels()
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
            if Skills.next(p, "Blade", 0, 1) > 0 then rows[#rows+1]=loc("W") end
            if Skills.next(p, "Guard", 0, 1) > 0 then rows[#rows+1]=loc("H") end
        end
        if p:hasItem(Item.LifeConverter) then
            rows[#rows + 1] = gamepad and loc("TRANSFER_PAD") or touch and loc("TRANSFER_TOUCH") or loc("TRANSFER")
        end
        for i = 0, 13 do
            self:setText("HelpLine" .. i, rows[i + 1] or "")
        end
        local keys = gamepad and { "X", "Y", "LB", "RB" } or { "D", "F", "V", "T" }
        local flight = p:hasItem(Item.Teleport) and TowerFlight.CanDepart(self.model.inst)
        local available = {
            p:hasItem(Item.EnemyBook),
            flight,
            flight and #self.model.inst:getShops() > 0,
            p:hasItem(Item.TowerDoorSpell),
        }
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
        self.skill = slot or Skills.equipped(v, mode) or Skills.next(p, mode, 0, 1)
        self:renderSkill()
    end
end
function Controller:renderSkill()
    local v = self.model.inst:getVariables()
    local m = assert(self.mode)
    local equipped = Skills.equipped(v, m)
    local entry = Skills.books(m)[self.skill]
    self:setText(m .. "Name", entry and loc(entry.key .. "_NAME") or loc("EMPTY"))
    self:setText(m .. "Need", entry and string.format(loc("SKILL_LEVEL"), entry.level) or "")
    self:setText(m .. "Cost", entry and string.format(loc("SKILL_COST"), entry.ki) or "")
    self:setText(m .. "Fatigue", entry and string.format(loc("SKILL_FATIGUE"), entry.fatigue) or "")
    local lv = self.model.player.attributes.LEVEL
    local content = entry and loc(entry.key .. "_DESC") or ""
    if entry and entry.key=="BLADE" then content=string.format(content,lv,math.floor(lv*1.5+.5),lv) end
    if entry and entry.key == "REFLECT" then
        content = string.format(content, math.floor(self.model.player.attributes.ATK / 10 + .5))
    elseif entry and entry.key == "SPIRIT" then
        content = string.format(content, Skills.spiritBoost(self.model.player))
    end
    if entry then content = string.format(loc("SKILL_EFFECT"), content) end
    local desc = self:requireControl(m .. "Desc")
    ---@cast desc Engine.PlainText
    self:setText(m .. "Desc", Engine.TextLayout.wrapPlainText(content, m == "Blade" and 187 or 182, desc))
    for i, book in ipairs(Skills.books(m)) do
        local owned = self.model.player:hasItem(book.item)
        self.c[m .. "Icon" .. (i - 1)]:setVisible(owned)
        self.c[m .. "Slot" .. (i - 1)]:setActive(owned)
    end
    self.c[m .. "Cursor"]:setVisible(entry ~= nil)
    self.c[m .. "Equipped"]:setVisible(equipped ~= nil)
    self.view:reflow()
    if entry then self:playAnimation("Slot" .. self.skill, m .. "Cursor") end
    if equipped then self:playAnimation("Slot" .. equipped, m .. "Equipped") end
end
function Controller:chooseSkill(command, ok)
    local v = self.model.inst:getVariables()
    local m = assert(self.mode)
    local step = Actions.Step()
    local selected = command and tonumber(command:match("^Skill(%d+)$"))
    if step~=0 then selected=Skills.next(self.model.player,m,self.skill,step) end
    if selected and selected ~= self.skill then
        self.skill = selected
        self:renderSkill()
        Actions.Sound("option")
        return
    end
    if not ok and not (selected and step==0) then return end
    local entry = Skills.books(m)[self.skill]
    local p = self.model.player
    local free = v.blessing == 3 or (m == "Blade" and v.blessing == 1) or (m == "Guard" and v.blessing == 2)
    if not entry or not p:hasItem(entry.item)
        or (not free and p.attributes.HP <= 50) or p.attributes.LEVEL < entry.level then
        Actions.Sound("error")
        return
    end
    if Skills.equipped(v, m) ~= self.skill then
        if not free then p:addAttr("HP", -50) end
        if m == "Blade" then
            v.blade, v.equipped = self.skill, true
        else
            v.guard = self.skill
        end
    end
    Actions.Sound("cancel")
    self:finish()
end
function Controller:renderBag()
    local player = self.model.player
    self:setText("HerbCount", tostring(player:getItemCount("Herb")))
    self:setText("TonicCount", tostring(player:getItemCount("StrongHerb")))
    local effect = ""
    if self.bagTarget == 1 then
        effect = loc(self.bagItem == 1 and "BAG_HERB" or "BAG_TONIC")
    elseif self.bagTarget == 2 then
        effect = string.format(loc("BAG_LIFE"), self.bagItem == 1 and 80 or 180)
    elseif self.bagTarget == 3 then
        effect = loc("BAG_BACK")
    end
    self:setText("BagEffect", effect)
    self.view:reflow()
    self:playAnimation("Row" .. self.bagItem, "BagArrow")
    self.c.BagTarget:setVisible(self.bagTarget ~= nil)
    if self.bagTarget then self:playAnimation("Row" .. self.bagTarget, "BagTarget") end
end
function Controller:bagInput(command, ok, cancel)
    if cancel then
        Actions.Sound("cancel")
        self:finish()
        return
    end
    local v = self.model.inst:getVariables()
    local step = Actions.Step()
    if command == "BagHerb" or command == "BagTonic" then
        self.bagItem = command == "BagHerb" and 1 or 2
        self.bagTarget = nil
        ok = true
    elseif self.bagTarget and (command == "BagHero" or command == "BagPrincess" or command == "BagBack") then
        self.bagTarget = command == "BagHero" and 1 or command == "BagPrincess" and 2 or 3
        ok = true
    elseif step ~= 0 then
        local previous = self.bagTarget or self.bagItem
        if self.bagTarget then
            self.bagTarget = math.max(1, math.min(self.bagTarget + step, 3))
        else
            self.bagItem = math.max(1, math.min(self.bagItem + step, 2))
        end
        if previous ~= (self.bagTarget or self.bagItem) then Actions.Sound("option") end
    end
    if ok then
        local player = self.model.player
        local item = self.bagItem == 1 and "Herb" or "StrongHerb"
        if self.bagTarget == 3 then
            Actions.Sound("cancel")
            self.bagTarget = nil
        elseif not player:hasItem(item) or (self.bagTarget == 2 and not v.princess) then
            Actions.Sound("error")
        elseif not self.bagTarget then
            Actions.Sound("cancel")
            self.bagTarget = 1
        else
            if self.bagTarget == 2 then
                if not player:removeItem(item, 1) then return end
                v.princessHP = v.princessHP + (self.bagItem == 1 and 80 or 180)
                Actions.Sound("regen")
            else
                local result = player:activateItem(item)
                if not result.ok then return end
            end
            if not player:hasItem(item) then self.bagTarget=nil end
            self.model._playerHUD:refresh()
        end
    end
    self:renderBag()
end
function Controller:transfer(step, confirm)
    local p = self.model.player
    local v = p.xx
    if confirm then
        if self.amount <= 0 or 2 * self.amount >= p.attributes.HP then
            Actions.Sound("error")
            return
        end
        p:addAttr("HP", -2 * self.amount)
        v.princessHP = v.princessHP + self.amount
        self.amount = 0
        self.model._playerHUD:refresh()
        Actions.Sound("regen")
    elseif step ~= 0 then
        local previous = self.amount
        self.amount = math.max(0, math.min((p.attributes.HP - 1) // 100 * 50, self.amount - step * 50))
        if self.amount ~= previous then Actions.Sound("option") end
    end
    self:setText("PrincessAmount", tostring(self.amount))
    self:setText("HeroAmount", tostring(self.amount * 2))
    self.view:reflow()
end
-- The player runs this once per completed step, after floor effects.
function Controller:poisonStep()
    local player = self.model.player
    local v = player.xx
    if not v.poison or player.attributes.HP <= 0 then return end
    player:setAttr("HP", math.max(0, player.attributes.HP - 5))
    v.poisonLoss = (v.poisonLoss or 0) + 5
    if v.poisonLoss > 100 then self:award("n34") end
    self.model._playerHUD:refresh()
    if player.attributes.HP <= 0 then
        self:begin("Death")
    end
end
function Controller:burn(cell)
    local pos = self.model:getGameMap():worldToUIScreenPosition(sf.Vector2f.new(cell.x * 32 + 16, cell.y * 32 + 16))
    Actions.Play(
        self.c.FieldEffects, self.model.player:hasItem(Item.TowerIceCharm) and "FieldIce" or "FieldFire", pos.x, pos.y
    )
    if self.model.player.attributes.HP <= 0 then
        self:begin("Death")
    end
end
function Controller:shop(actor, kind)
    local mota = require("GlobalFunctions.Mota")
    local offers = {
        lastgold = { { HP = 1200, ATK = 8, DEF = 8 }, "MagicPrice", 2, "GOLD" },
        lastxp = { { LEVEL = 3, ATK = 4, DEF = 6 }, { 190, 40, 40 }, 0, "EXP" },
        lastkeys = { { ATK = 1, DEF = 1 }, { 50, 200 }, 0, "GOLD" },
        sellkeys = { { ATK = 10, DEF = 50, HP = 200 }, { 0, 0, 0 }, 0, "GOLD" },
        mgold = { { HP = 800, ATK = 6, DEF = 6 }, "MagicPrice", 2, "GOLD" },
        mxp = { { LEVEL = 3, ATK = 3, DEF = 5 }, { 190, 40, 40 }, 0, "EXP" },
        trade = { { EXP = 190 }, 190, 0, "GOLD" },
        herbs = { { HP = 10 }, 300, 0, "GOLD" },
        doctor = { { HP = 1 }, 100, 0, "GOLD" },
        coins = { Catalog.tokenHP, { 0, 0, 0, 0 }, 0, "GOLD" },
        gold = { { HP = 400, ATK = 3, DEF = 3 }, "ShopPrice", 1, "GOLD" },
        xp = { { LEVEL = 1, ATK = 1, DEF = 2 }, { 70, 20, 20 }, 0, "EXP" },
        door = { { HP = 1 }, 30, 0, "GOLD" },
        blue = { { DEF = 4 }, 50, 0, "GOLD" },
        keys = { { ATK = 1, DEF = 1 }, { 20, 80 }, 0, "GOLD" },
        heal = { { HP = 800 }, 50, 0, "GOLD" },
    }
    if kind=="door" then self.model._playerHUD:refresh() end
    local item = offers[kind]
    return mota.OpenAttrShop(
        actor, "{XX_" .. kind:upper() .. "}", "{XX_" .. kind:upper() .. "_DESC}", table.unpack(item)
    )
end
function Controller:battle(actor, onResolved)
    local rule = Catalog.units[actor.ID]
    if rule and rule.slime and not Inventory.HasRelics(self.model.player, true) then
        self:notice("{XX_TRINITY}")
        return
    end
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
    else
        local id = Inventory.Tools[action]
        local player = self.model.player
        if not id or not Inventory.CanUse(player, id) then
            Actions.Sound("error")
            return
        end
        local result = player:activateItem(id)
        assert(result.ok, "Item Ability failed: " .. tostring(result.code))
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
        if Input.isAnyJoystickButtonTriggered(pad.getLS(), true) then
            self:shortcut("Bag")
            return true
        end
        if Input.isAnyJoystickButtonTriggered(pad.getRS(), true) then
            self:shortcut("Transfer")
            return true
        end
        local shortcut = padShortcut()
        if not shortcut then return false end
        self:shortcut(shortcut)
        return true
    end
    if m == "FaceBook" then
        if self.delay<=0 then FaceBook.Input(self,command) end
        return true
    end
    local ok = command == "Confirm" or Actions.Confirm()
    local cancel = command == "Cancel" or Actions.Back()
    -- The inventory has already closed before these buttons are shown.
    -- An explicit tap is distinct from a held keyboard or gamepad confirm.
    local doorTap = m == "Door" and (command == "Yes" or command == "No")
    if self.delay > 0 and not doorTap then return true end
    if m == "Death" then
        if ok then self:finishDefeat() end
        return true
    end
    if m == "Combat" then
        assert(self.fight):input(ok, cancel, command)
        return true
    end
    if m == "SilverGuide" then
        local clicked = command and tonumber(command:match("^GuideRow(%d+)$"))
        if clicked then self:selectGuide(math.floor(clicked)) end
        if ok or cancel or clicked then
            local leave = cancel or self.index == 5
            if leave then Actions.Sound("cancel") end
            self:finish(leave and 0 or self.index)
        else
            local step = Actions.Step()
            if step ~= 0 then
                self:selectGuide((self.index - 1 + step) % GUIDE_ROWS + 1)
                Actions.Sound("option")
            end
        end
    elseif m == "Self" or m == "Npc" then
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
            if m == "Door" then Actions.Sound("option") end
            self:choiceLabels()
        end
        if m == "Door" and ok and self.yes and not self.model.player:hasItem(Item.TowerDoorSpell) then
            Actions.Sound("error")
            return true
        end
        if ok or cancel then
            if m == "Door" and (cancel or not self.yes) then Actions.Sound("cancel") end
            self:finish(self.yes and not cancel)
        end
    elseif m == "Trophy" then
        local diff = command == "Previous" and -1 or command == "Next" and 1 or Actions.Step()
        if diff ~= 0 then
            local previous = self.index
            local total = standaloneRun(self.model.player.xx) and 11 or 45
            self.index = math.max(1, math.min(total, self.index + diff))
            self:renderMedal()
            if self.index ~= previous then Actions.Sound("option") end
        elseif cancel or ok or pressed(K.P) then
            Actions.Sound("cancel")
            self:finish()
        end
    elseif m == "Blade" or m == "Guard" then
        if cancel or pressed(m == "Blade" and K.W or K.H) then
            Actions.Sound("cancel")
            self:finish()
        else
            self:chooseSkill(command, ok)
        end
    elseif m == "Bag" then
        self:bagInput(command, ok, cancel or pressed(K.B))
    elseif m == "Transfer" then
        if cancel or pressed(K.G) then
            Actions.Sound("cancel")
            self:finish()
        else
            local diff = command == "Previous" and -1 or command == "Next" and 1 or Actions.Step()
            if diff~=0 or ok then self:transfer(diff,ok) end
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
    self.check = (self.check or 0) + dt
    if self.check >= 0.5 then
        self.check = 0
        local p = self.model.player
        local a = p.attributes
        local v = p.xx
        if Inventory.SlimeTokens(p) > 90 then self:award("g1") end
        if a.HP>5000 then self:award("g3") end
        if a.EXP>280 then self:award("n37") end
        if a.GOLD>1000 then self:award("n38") end
        if a.ATK>100 and a.DEF>100 then self:award("n25") end
        if p:getItemCount("KEY_R")>9 then self:award("n10") end
        if v.kills>1200 then self:award("n36") end
    end
    self:updateUnlock()
    if self.fight then self.fight:tick(dt) end
end
return Ui.Define(View, Controller)
