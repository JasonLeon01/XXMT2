---@meta Source.XX2.Effects

--- Frame extents and timeline of one effect imported from the SWF.
---@class Source.XX2.Effect
---@field w      integer
---@field h      integer
---@field cols integer
---@field count  integer
---@field crit   integer                      First frame of the critical hit sequence.
---@field normalStop integer First frame skipped on the normal attack branch.
---@field sounds table<string, integer | nil> Sound IDs indexed by Flash frame number.

---@type table<string, Source.XX2.Effect>
local Effects = {}
return Effects
