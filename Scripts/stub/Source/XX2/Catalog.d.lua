---@meta Source.XX2.Catalog

---@class Source.XX2.Stair
---@field x      integer
---@field y      integer
---@field target string
---@field up     boolean
---@field tag    string

---@class Source.XX2.Landing
---@field up   [integer, integer]
---@field down [integer, integer]

---@class Source.XX2.Catalog
---@field units    table<string, boolean>
---@field stairs   table<string, Source.XX2.Stair[]>
---@field floors   table<string, integer>
---@field landings table<string, Source.XX2.Landing[]>
---@field spawn table<string, string>
---@field rebuild table<string, {remove:string[],tiles:[integer,integer,integer][],add:[integer,integer,string,string][]}>
local Catalog = {}
return Catalog
