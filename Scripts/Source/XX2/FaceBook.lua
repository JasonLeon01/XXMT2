-- The h11 dialogue is local. Only its confirmation pin opens a WebView.
local Engine = require("Engine")
local Actions = require("Source.XX2.Actions")
local Locale = require("Source.Locale.Core")
local Book = {}
local shareRows = { 159, 212 }
local rescueRows = { 155, 177, 198, 228 }

local function label(key)
    return Locale.GetContent("XX_BOOK_" .. key)
end

local function selectRow(view, index)
    local y = (view.rescueBook and rescueRows or shareRows)[index]
    if not y then return end
    view.bookIndex = index
    view.c.BookCursor:setPosition(sf.Vector2f.new(16, y))
end

local function welcome(view, message)
    local name = view.rescueBook and "BookRescue" or "BookWelcome"
    local control = view:requireControl(name)
    ---@cast control Engine.PlainText
    view:setText(name, Engine.TextLayout.wrapPlainText(message, 138, control))
end

function Book.Bind(view)
    for prefix, rows in pairs({ Share = shareRows, Rescue = rescueRows }) do
        for i in ipairs(rows) do
            Actions.BindButton(
                view, prefix .. "Hit" .. i,
                function (owner)
                    owner:input("BookRow" .. i)
                end,
                function (owner)
                    if owner.mode=="FaceBook" then selectRow(owner,i) end
                end
            )
        end
    end
end

function Book.Open(view, greeting, rescue)
    view:begin("FaceBook")
    view.op = Engine.AsyncOperation.new()
    view.rescueBook = rescue
    view.portraitTime = 0
    view.portraitInterval = 5 / 26
    local c = view.c
    c.BookFace:setTextureRect(sf.IntRect.new(0, 0, 32, 32))
    c.BookRescue:setVisible(rescue)
    c.BookLeft:setVisible(rescue)
    c.BookWelcome:setVisible(not rescue)
    view:setText("BookLeft", string.format(label("LEFT"), math.max(0, 3 - view.model.player.xx.rescues)))
    welcome(view, Locale.ApplyStringLocaleFormat(greeting))
    for prefix, rows in pairs({ Share = shareRows, Rescue = rescueRows }) do
        local active = (prefix == "Rescue") == rescue
        for i in ipairs(rows) do
            local control = prefix .. "Option" .. i
            view:setText(
                control, Locale.GetContent("XX_" .. (prefix == "Share" and "SHARE_BOOK_" or "HELP_BOOK_") .. i)
            )
            view:requireControl(control):setVisible(active)
            view:requireControl(prefix .. "Hit" .. i):setVisible(active)
        end
    end
    view.view:reflow()
    selectRow(view, 1)
    return view.op
end

function Book.Input(view, command)
    if Actions.Back() then
        Actions.Sound("cancel")
        view:finish(false)
        return
    end
    local clicked = command and tonumber(command:match("^BookRow(%d+)$"))
    local step = Actions.Step()
    if clicked then
        selectRow(view, clicked)
    elseif step ~= 0 then
        local count = view.rescueBook and #rescueRows or #shareRows
        selectRow(view, (view.bookIndex - 1 + step) % count + 1)
        Actions.Sound("option")
        return
    elseif not Actions.Confirm() then
        return
    end
    local index = view.bookIndex
    if not view.rescueBook or index == 3 then
        Actions.Sound(index == 1 and "ok" or "cancel")
        view:finish(index == 1)
    elseif index == 1 and view.model.player.xx.rescues < 3 then
        view:finish(true)
    else
        -- Single-player rescues resolve immediately, so no outstanding
        -- invitation can be checked or published to a wall.
        welcome(view, label(index == 1 and "EXHAUSTED" or "NO_REQUEST"))
        Actions.Sound(index == 1 and "error" or "cancel")
    end
end
return Book
