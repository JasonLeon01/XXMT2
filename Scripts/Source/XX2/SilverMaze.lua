-- Frame 131 carves one corridor. An extra connection between non-consecutive
-- cells would let the player reach the hole without fighting every slime.
local Maze = {}
local SIDE = 11
local function available(used, x, y)
    -- The starting cell alone may be on the north or west edge.
    if x < 1 or y < 1 or x >= SIDE or y >= SIDE then return false end
    local cell = y * SIDE + x
    if used[cell] then return false end
    local neighbours = 0
    if used[cell - 1] then neighbours = neighbours + 1 end
    if x + 1 < SIDE and used[cell + 1] then neighbours = neighbours + 1 end
    if used[cell - SIDE] then neighbours = neighbours + 1 end
    if used[cell + SIDE] then neighbours = neighbours + 1 end
    return neighbours == 1
end

local function corridor(required)
    local path
    repeat
        local first = math.random(0, SIDE * SIDE - 1)
        path = { first }
        local used = { [first] = true }
        for _ = 1, 40 do
            local cell = path[#path]
            local x, y = cell % SIDE, cell // SIDE
            local nextCells = {}
            if available(used, x - 1, y) then nextCells[#nextCells + 1] = cell - 1 end
            if available(used, x + 1, y) then nextCells[#nextCells + 1] = cell + 1 end
            if available(used, x, y - 1) then nextCells[#nextCells + 1] = cell - SIDE end
            if available(used, x, y + 1) then nextCells[#nextCells + 1] = cell + SIDE end
            if #nextCells == 0 then break end
            local nextCell = nextCells[math.random(#nextCells)]
            path[#path + 1] = nextCell
            used[nextCell] = true
        end
    until #path - 1 > required + 3
    return path
end

local function roll()
    return math.random(0, 99)
end

local function monster(floor, standalone)
    local function scale(value)
        return math.floor(value * floor / (standalone and 30 or 15) + .5)
    end
    local pick = roll()
    -- The second roll chooses a pool, keeping the first roll for the species.
    if standalone and floor > 5 and roll() < 5 + scale(45) then
        local warrior = 30 - scale(5)
        local bomb = warrior + 20 + scale(25)
        if pick < warrior then return "m87" end
        if pick < bomb then return "m88" end
        if pick < bomb + 5 + scale(10) then return "m89" end
        return "m86"
    end
    local gold = 30 - scale(15)
    local king = gold + 10 + scale(35)
    if pick < gold then return "m37" end
    if pick < king then return "m60" end
    if pick < king + 5 + scale(25) then return "m61" end
    return "m36"
end

---@param floor      integer
---@param standalone boolean
---@param rank       integer
---@return table<integer, string>, integer, integer, integer
function Maze.Generate(floor, standalone, rank)
    local count = 2 + floor // 5
    local potions = standalone and roll() < 30 and 1 or 0
    for _ = 1, rank do
        if roll() < (standalone and 10 or 20) then potions = potions + 1 end
    end
    local path = corridor(count + potions)
    local start = table.remove(path, 1)
    local exit = table.remove(path)
    local cells = { [start] = "f37", [exit] = "f14" }
    local wall = math.random(0, 4)
    for _, cell in ipairs(path) do
        cells[cell] = "f3"
    end
    for _ = 1, count do
        cells[table.remove(path, math.random(#path))] = monster(floor, standalone)
    end
    for _ = 1, potions do
        cells[table.remove(path, math.random(#path))] = math.random(4) == 1 and "i8" or "i7"
    end
    for cell = 0, SIDE * SIDE - 1 do
        if not cells[cell] then
            cells[cell] = (wall == 0 or wall > 1 and math.random(2) == 1) and "w45" or "w46"
        end
    end
    return cells, start, count, potions
end

---@param loss     number
---@param monsters integer
---@return integer
function Maze.Rank(loss, monsters)
    if loss < 50 * monsters then return 4 end
    if loss < 200 * monsters then return 3 end
    if loss < 400 * monsters then return 2 end
    if loss < 600 * monsters then return 1 end
    return 0
end

return Maze
