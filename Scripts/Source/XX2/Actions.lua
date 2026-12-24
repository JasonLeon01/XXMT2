local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Input = Engine.Input
local Actions = {}
function Actions.Confirm()
    return Input.getKeyPressed(sf.Keyboard.Key.Enter, true) or Input.getKeyPressed(sf.Keyboard.Key.Space, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getA(), true)
end
function Actions.Back()
    return Input.isActionTriggered(Input.getCancelKeys(), true)
end
function Actions.Step()
    if Input.isActionTriggered(Input.getLeftKeys(), true) or Input.isActionTriggered(Input.getUpKeys(), true) then
        return -1
    end
    if Input.isActionTriggered(Input.getRightKeys(), true) or Input.isActionTriggered(Input.getDownKeys(), true) then
        return 1
    end
    return 0
end
function Actions.Sound(id)
    GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/XX2/" .. id .. ".mp3")
end
function Actions.Click()
    return Input.isMouseButtonTriggered(sf.Mouse.Button.Left, true) or Input.isTouchTap(true)
end
return Actions
