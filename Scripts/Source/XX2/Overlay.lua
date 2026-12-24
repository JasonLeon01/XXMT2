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
local pages = { "Npc", "Self", "Tip", "Blade", "Guard", "Trophy", "Help", "Choice", "Combat", "Death" }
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
function Controller:bind()
    self.c = self.ui.controls
    self:display(nil)
end
function Controller:display(mode)
    for _, name in ipairs(pages) do
        self.c[name]:setVisible(name == mode)
    end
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
function Controller:notice(text, itemID)
    Actions.Sound(157)
    self.model._playerHUD:refresh()
    if itemID then
        local inst = self.model.inst
        if inst:getCachedNewItem(itemID) then return end
        inst:setCachedNewItem(itemID)
    end
    self:begin("Tip")
    self:setText("TipLabel", tr(text))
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
    self:setText("Yes", (self.yes and "▶ " or "") .. loc("YES"))
    self:setText("No", (not self.yes and "▶ " or "") .. loc("NO"))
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
    self.medalTime = 3
    self.model._playerHUD:setMedal(string.format(loc("ACHIEVED"), achievement(key, false)))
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
        if v.door > 0 and x >= 0 and x < 11 and y >= 0 and y < 11 then
            for _, a in ipairs(self.model:getGameMap():getActorsAt(x, y)) do
                local tag = a:getMapTag()
                if tag and tag:match("_s1$") and not v[tag] then
                    self:ask(loc("USE"), function (ok)
                        if ok then
                            v.door = v.door - 1
                            v[tag] = true
                            self:reveal(a)
                            self.model._playerHUD:refresh()
                        end
                    end)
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
        local rows = {}
        for line in loc("HELP"):gmatch("[^|]+") do
            rows[#rows + 1] = line
        end
        if p:hasItem("Teleport") then rows[#rows+1]=loc("FLY") end
        if v.book then rows[#rows+1]=loc("W") end
        if v.shield then rows[#rows+1]=loc("H") end
        for i = 0, 15 do
            self:setText("HelpLine" .. i, rows[i + 1] or "")
        end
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
function Controller:reveal(actor)
    if actor:getMap()~=self.model:getGameMap() then return end
    actor:setTexture(Core.TextureManager.load("/Game/Assets/Characters/XX2/d1.png"), true)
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
function Controller:input()
    local m = self.mode
    if not m then
        if self.model._windows:canOpenMenu() then
            if Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getX(), true) then
                self.model:showEnemyBook()
                return true
            end
            if Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getY(), true) then
                self.model:showFloorTeleporter()
                return true
            end
            if Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getRB(), true) then
                self:open("Door")
                return true
            end
            if Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getLB(), true) then
                self.model:showShopRecords()
                return true
            end
            local pos = Input.getMousePosition()
            if pos.x >= 466 and pos.y >= 388 and pos.y < 416 and Actions.Click() then
                self:open("Help")
                return true
            end
            if pos.x >= 32 and pos.x < 74 and pos.y >= 32 and pos.y < 74 and Actions.Click() then
                self.model:openMenu()
                return true
            end
        end
        return false
    end
    local click = Actions.Click()
    local pos = Input.getMousePosition()
    local ok = Actions.Confirm()
    local cancel = Actions.Back()
    if self.delay>0 then return true end
    if m == "Combat" or m == "Death" then
        assert(self.fight):input(ok, cancel, click, pos)
        return true
    end
    if m == "Self" or m == "Npc" then
        if ok or click then
            if self.line + 4 <= #self.lines then
                self.line = self.line + 4
                self:refreshMessage()
            else
                self:finish(true)
            end
        end
    elseif m == "Choice" then
        if Actions.Step() ~= 0 then
            self.yes = not self.yes
            self:choiceLabels()
        end
        if click then
            click = pos.x >= 217 and pos.x <= 519 and pos.y >= 207 and pos.y < 261
            self.yes = pos.x < 368
        end
        if ok or click or cancel then self:finish(self.yes and not cancel) end
    elseif m == "Trophy" then
        local diff = Actions.Step()
        if click and pos.y>194 then diff=pos.x<369 and -1 or 1 end
        if diff ~= 0 then
            self.index = math.max(1, math.min(45, self.index + diff))
            self:renderMedal()
            Actions.Sound(3917)
        elseif cancel or ok or click or pressed(K.P) then
            self:finish()
        end
    elseif m == "Blade" or m == "Guard" then
        if cancel or pressed(m == "Blade" and K.W or K.H) then
            self:finish()
        elseif ok or (click and pos.x >= 210 and pos.x <= 533 and pos.y >= 128 and pos.y <= 291) then
            local v = self.model.inst:getVariables()
            local p = self.model.player
            if click and pos.x >= 450 and pos.y >= 158 then
                self:finish()
            elseif m == "Blade" and v.book and p.attributes.HP > 50 and p.attributes.LEVEL >= 1 then
                if not v.equipped then
                    p:addAttr("HP", -50)
                    v.equipped = true
                end
                self:finish()
            else
                Actions.Sound(3919)
            end
        end
    elseif ok or click or cancel or (m == "Help" and pressed(K.L)) then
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
        if a.HP>5000 then self:award("g3") end
        if a.EXP>280 then self:award("n37") end
        if a.GOLD>1000 then self:award("n38") end
        if a.ATK>100 and a.DEF>100 then self:award("n25") end
        if p:getItemCount("KEY_R")>9 then self:award("n10") end
        if p.xx.kills>1200 then self:award("n36") end
    end
    if self.medalTime then
        self.medalTime = self.medalTime - dt
        if self.medalTime <= 0 then
            self.medalTime = nil
            self.model._playerHUD:setMedal("")
        end
    end
    if self.mode=="Combat" or self.mode=="Death" then assert(self.fight):tick(dt) end
end
return Ui.Define(View, Controller)
