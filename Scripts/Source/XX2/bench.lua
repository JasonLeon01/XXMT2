-- This module is loaded only by the opt-in review harness.
local Log = require("Global.Utils.Logging")
local Ability = require("Source.Gameplay.MotaBattleAbility")
local Catalog = require("Source.XX2.Catalog")
local function expect(actual, expected, label)
    assert(actual == expected, string.format("%s expected %s, got %s", label, tostring(expected), tostring(actual)))
end
local Test = {}
local function expected(s)
    local strike = s.atk - s.mdf
    if strike<=0 then strike=(-strike>s.pierce and 0 or 1) end
    local counter = s.mat - s.def
    if s.magic == 1 then
        counter = s.mat
    elseif counter <= 0 then
        counter = (-counter > s.guard and 0 or 1)
    end
    local rounds = math.ceil(s.hp / math.max(strike, 1)) - 1
    ---@type number
    local critical = 0
    if strike == 0 then
        critical = s.mdf - s.pierce
    elseif rounds > 0 then
        critical = s.mdf + math.ceil(s.hp / rounds)
    end
    return {
        strike = strike,
        counter = counter,
        rounds = rounds,
        critical = critical,
        loss = rounds * counter * s.hits,
    }
end
local function exchange(i)
    local hp = math.floor(math.max(0, i.hp - i.hit))
    ---@type number
    local inflicted = 0
    if hp>0 then inflicted=i.counter*i.hits end
    return {
        left = hp,
        received = inflicted,
        lifeAfter = math.max(0, i.life - inflicted),
        fatigueAfter = i.fatigue + (inflicted > 0 and i.sticky or 0),
    }
end
local function compare(id, fn, input)
    local lhs = fn(input)
    local rhs = Ability.Evaluate(id, copy(input))
    for k, value in pairs(lhs) do
        assert(value == rhs[k], string.format("case %s / %s %s vs %s", id, k, tostring(value), tostring(rhs[k])))
    end
end
local function percentile(sample, p)
    table.sort(sample)
    return sample[math.ceil(#sample * p)]
end
local function report(label, samples)
    Log.info(
        "XX2 timing %s n=%d median=%.4f p95=%.4f p99=%.4f max=%.4f ms", label, #samples, percentile(samples, .5),
        percentile(samples, .95), percentile(samples, .99), samples[#samples]
    )
end
local totalGraphs = 0
local ticks = {}
local function frames(label, _scene, count, operation)
    local before = totalGraphs
    ticks = {}
    local samples = {}
    for i = 1, count do
        local start = perfCounter()
        if operation then operation(i) end
        asyncio.sleep(0)
        samples[i] = (perfCounter() - start) * 1000
    end
    report(label, samples)
    if #ticks>0 then report(label.." scene",ticks) end
    Log.info("XX2 %s forecast calls=%d", label, totalGraphs - before)
end
function Test.Run(scene, capture, _touch, _dismiss)
    local p = scene.player
    local seed = p.xx.seedtimes
    local count = 0
    for _, id in ipairs(table.orderedStringKeys(Catalog.units)) do
        local unit = Ability.Stats(id)
        for _, atk in ipairs(
            { 1, unit.defense - 11, unit.defense - 10, unit.defense, unit.defense + 1, unit.defense + unit.hp, 70 }
        ) do
            for _, def in ipairs({ 10, unit.atk, unit.atk + 40, unit.atk + 41 }) do
                local s = Ability.Snapshot(id, p)
                s.atk = atk
                s.def = def
                compare("Forecast", expected, s)
                local basic = expected(s)
                compare("Exchange", exchange, {
                    life = 900,
                    hp = unit.hp,
                    hit = basic.strike,
                    hits = unit.hits,
                    counter = basic.counter,
                    fatigue = 3,
                    sticky = id == "m14" and 1 or 0,
                })
                count = count + 2
            end
        end
    end
    Log.info("XX2 comparison passed %d cases", count)
    local originalEval = Ability.Evaluate
    local originalTick = scene._tickMap
    local function counted(name, input)
        if name=="Forecast" then totalGraphs=totalGraphs+1 end
        return originalEval(name, input)
    end
    local function selectEvaluation(module, fn)
        module.Evaluate = fn
    end
    selectEvaluation(Ability, counted)
    scene._tickMap = function (self, delta)
        local before = perfCounter()
        originalTick(self, delta)
        ticks[#ticks + 1] = (perfCounter() - before) * 1000
    end
    scene:gotoMapAndPos("M10.json", sf.Vector2i.new(4, 6), true)
    asyncio.sleep(0.5)
    capture("Tower10")
    local batch = {}
    for _, st in ipairs(scene:getGameMap():getAllActors()) do
        if st.ID and Catalog.units[st.ID] then batch[#batch+1]=Ability.Snapshot(st.ID,p) end
    end
    assert(#batch == 20, "map count " .. #batch)
    local function time(fn)
        local start = perfCounter()
        local total = 0
        for _, s in ipairs(batch) do
            local answer = fn(copy(s))
            total = total + answer.loss + answer.critical
        end
        return (perfCounter() - start) * 1000, total
    end
    local function graph(s)
        return originalEval("Forecast", s)
    end
    local a, b = {}, {}
    for i = 1, 220 do
        local tg, sg, tl, sl
        if i % 2 == 0 then
            tg, sg = time(graph)
            tl, sl = time(expected)
        else
            tl, sl = time(expected)
            tg, sg = time(graph)
        end
        expect(sg, sl, "batch total")
        if i > 20 then
            a[#a + 1] = tg
            b[#b + 1] = tl
        end
        if i%20==0 then asyncio.sleep(0) end
    end
    report("20 x graph", a)
    report("20 x Lua", b)
    frames("idle", scene, 120)
    frames("refresh", scene, 120, function (i) p:setAttr("ATK", 10 + i % 2) end)
    assert(p.xx.seedtimes == seed)
    assert(scene:showEnemyBook())
    asyncio.sleep(.5)
    capture("Book")
    frames("EnemyBook", scene, 60)
    scene._tickMap = originalTick
    selectEvaluation(Ability, originalEval)
    Log.info("XX2 benchmark passed")
end
return Test
