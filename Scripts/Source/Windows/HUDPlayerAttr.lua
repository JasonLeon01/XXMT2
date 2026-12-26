local Engine = require("Engine")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.PlayerAttrHUD")
local Actions = require("Source.XX2.Actions")
local Inventory = require("Source.XX2.Inventory")
local Locale = require("Source.Locale.Core")
local EventKey = require("Enums.EventKey")
local MotaEventKey = require("Enums.MotaEventKey")
local MapDisplayName = require("Source.Utils.MapDisplayName")
---@class Source.Windows.PlayerAttrHUD.Controller
local Controller = {
    refreshEvents = { EventKey.LocaleChanged, MotaEventKey.PlayerChanged, MotaEventKey.AbilitySystemChanged },
}
function Controller:init(inst, openMenuCallback, shortcutCallbacks)
    self._inst = inst
    self._openMenuCallback = openMenuCallback
    self._shortcutCallbacks = shortcutCallbacks or {}
end
function Controller:bind()
    Actions.BindButton(self, "TransferButton", function (owner)
        local fn = owner._shortcutCallbacks.transfer
        if fn then fn() end
    end)
    Actions.BindButton(self, "BagButton", function (owner)
        local fn = owner._shortcutCallbacks.bag
        if fn then fn() end
    end)
    Actions.BindButton(self, "MenuButton", function (owner)
        if owner._openMenuCallback then owner._openMenuCallback() end
    end)
    Actions.BindButton(self, "HelpButton", function (owner)
        if owner._shortcutCallbacks.help then owner._shortcutCallbacks.help() end
    end)
end
function Controller:setInstance(inst)
    self._inst = inst
    self:refresh()
end
function Controller:getPlayer()
    return self._inst:getPlayer()
end
function Controller:setVirtualJoystickBounds(bounds)
    self._joystickBounds = bounds
end
function Controller:refresh()
    if not self._inst then return end
    local player = self:getPlayer()
    local v = self._inst:getVariables()
    for i, id in ipairs(Inventory.Relics) do
        self.ui.controls["Relic" .. i]:setVisible(player:hasItem(id))
    end
    self.ui.controls.BagButton:setVisible(player:hasItem(Inventory.Tools.Bag))
    self.ui.controls.Princess:setVisible(v.princess == true)
    self:setText("PartyHP", v.princess and tostring(v.princessHP or 500) or "")
    self:setText("PartyDEF", v.princess and tostring(v.princessDef) or "")
    local a = player.attributes
    self:setText("Lv", tostring(a.LEVEL))
    self:setText("Health", tostring(a.HP))
    self:setText("Attack", tostring(a.ATK - (v.weakAtk or 0)))
    self:setText("Defense", tostring(a.DEF - (v.weakDef or 0)))
    self:setText("Xp", tostring(a.EXP))
    self:setText("Gold", tostring(a.GOLD))
    self:setText(
        "Status",
        Locale.GetContent(v.weak and "XX_STATUS_WEAK" or v.poison and "XX_STATUS_POISON" or "XX_STATUS_NORMAL")
    )
    self:setText("Yellow", tostring(player:getItemCount("KEY_Y")))
    self:setText("Blue", tostring(player:getItemCount("KEY_B")))
    self:setText("Red", tostring(player:getItemCount("KEY_R")))
    local current = self._inst:getCurrentMapPath()
    if current then
        local floor = MapDisplayName.GetCached(current, current)
        if current == "Z.json" and v.silver then floor = floor .. " " .. v.silver.floor .. "F" end
        self:setText("Floor", floor)
    end
    for i = 1, 5 do
        self.ui.controls["Ki" .. i]:setVisible(v.ki >= i)
    end
    -- Recompute right anchors whenever a counter gains or loses digits.
    self.view:reflow()
    Actions.ChargeBar(self.ui.controls.Charge, v.charge, v.maxcharge, 3)
end
return Ui.DefineWindow(View, Controller, Engine.Canvas)
