---@meta Source.XX2.Catalog

---@class Source.XX2.Stair
---@field x          integer
---@field y          integer
---@field target     string
---@field up         boolean
---@field side       integer
---@field targetSide integer
---@field tag        string

---@class Source.XX2.Catalog
---@field units   table<string, boolean>
---@field stairs  table<string, Source.XX2.Stair[]>
---@field spawn   table<string, string>
---@field dragon  table<string, [integer, integer, string, string][]>
---@field rebuild table<string, { remove: string[], tiles:[integer, integer, integer][], add:[integer, integer, string, string][] }>
local Catalog = {}
return Catalog
