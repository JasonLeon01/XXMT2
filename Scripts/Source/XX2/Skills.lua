-- Indices follow the original book slots. Old saves used a single equipped flag.
local Skills = {
    Blade = {
        { flag = "book", key = "BLADE", level = 1, ki = 1, fatigue = 10 },
        { flag = "drain", key = "DRAIN", level = 20, ki = 1, fatigue = 4 },
        { flag = "crimson", key = "CRIMSON", level = 26, ki = 1, fatigue = 4 },
        { flag = "heaven", key = "HEAVEN", level = 79, ki = 2, fatigue = 8 },
        { flag = "royal", key = "ROYAL", level = 100, ki = 2, fatigue = 30 },
    },
    Guard = {
        { flag = "shield", key = "MIRROR", level = 1, ki = 1, fatigue = 3 },
        { flag = "crystal", key = "CRYSTAL", level = 18, ki = 2, fatigue = 12 },
        { flag = "reflect", key = "REFLECT", level = 28, ki = 1, fatigue = 3 },
        { flag = "spirit", key = "SPIRIT", level = 57, ki = 2, fatigue = 9 },
        { flag = "sage", key = "SAGE", level = 100, ki = 2, fatigue = 2 },
    },
}
function Skills.spiritBoost(p)
    return math.floor(p.attributes.DEF / 50 + .5 + p.attributes.HP % math.max(1, p.attributes.LEVEL))
end
function Skills.books(mode)
    if mode=="Guard" then return Skills.Guard end
    return Skills.Blade
end
function Skills.equipped(v, mode)
    if mode == "Guard" then return v.guard end
    return v.blade or (v.equipped and 1 or nil)
end
function Skills.next(v, mode, index, step)
    local list = Skills.books(mode)
    for i = index + step, step > 0 and #list or 1, step do
        if v[assert(list[i]).flag] then return i end
    end
    return index
end
return Skills
