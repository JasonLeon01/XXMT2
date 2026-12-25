---@meta Source.XX2.FaceBook
local Book = {}
---@param view Source.XX2.Overlay
function Book.Bind(view) end
---@param view     Source.XX2.Overlay
---@param greeting string
---@param rescue   boolean
---@return Engine.AsyncOperation
function Book.Open(view, greeting, rescue) end
---@param view     Source.XX2.Overlay
---@param command? string
function Book.Input(view, command) end
return Book
