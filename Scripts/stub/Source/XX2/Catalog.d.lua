---@meta Source.XX2.Catalog

---@class Source.XX2.Stair
---@field x          integer
---@field y          integer
---@field target     string
---@field up         boolean
---@field side       integer
---@field targetSide integer
---@field tag        string

---@class Source.XX2.MonsterRules
---@field archer?     boolean
---@field area?       boolean
---@field dark?       boolean
---@field slime?      boolean
---@field poison?     integer
---@field weaken?     integer
---@field amount?     integer
---@field drain?      integer
---@field tire?       integer
---@field chance?     integer
---@field suppress?   integer
---@field armorBreak? integer
---@field frenzy?     integer

---@class Source.XX2.Catalog
---@field sfx         table<string, string | nil>
---@field noSave      table<string, boolean | nil>
---@field legacyItems table<string, string>
---@field tokenHP     table<string, integer>
---@field units       table<string, Source.XX2.MonsterRules | nil>
---@field shops       table<string, string | nil>
---@field travelNames table<string, string | nil>
---@field vaultPoints table<string, table<string, string | nil> | nil>
---@field worlds      table<string, table<string, [integer, integer]> | nil>
---@field eyes        table<string, string[]>
---@field stairs      table<string, Source.XX2.Stair[]>
---@field spawn       table<string, string>
---@field dragon      table<string, [integer, integer, string, string][]>
---@field rebuild     table<string, { remove: string[], tiles:[integer, integer, integer][], add:[integer, integer, string, string][] }>
local Catalog = {}
return Catalog
