---@meta Source.XX2.Battle

---@class Source.XX2.StrikeEffect
---@field animation GlobalCore.Animation
---@field canvas    Engine.Canvas
---@field duration  number
---@field time      number
---@field ricochet? { damage: integer, next: integer, times: number[] }

--- State for one fight. The enemy owns victory rewards and removal.
---@class Source.XX2.Battle
---@field new            fun(view: Source.XX2.Overlay, actor: Source.MapActors.Enemy): Source.XX2.Battle
---@field trial?         Source.XX2.Trial
---@field frozenDrop?    boolean
---@field fx             Source.XX2.StrikeEffect | nil
---@field view           Source.XX2.Overlay
---@field scene          Source.Scenes.SceneMap.SceneMap
---@field p              Source.MapActors.Player.Player
---@field v              Source.XX2.Progress
---@field rules          Source.XX2.MonsterRules
---@field partyHP        integer
---@field ward           integer
---@field weak           boolean
---@field poison         boolean
---@field weakAtk        integer
---@field weakDef        integer
---@field unit           Source.XX2.EnemyStats
---@field initial        table<string, integer>
---@field id             string
---@field actor          Source.MapActors.Enemy
---@field seedtimes      integer
---@field awards         string[]
---@field hp             integer
---@field atk            integer
---@field def            integer
---@field life           integer
---@field turn           integer
---@field total          integer
---@field shield         boolean
---@field freeze         boolean
---@field skillTurn      integer
---@field skipHero       boolean
---@field fatigue        integer
---@field tired          integer
---@field charge         integer
---@field ki             integer
---@field energy         integer
---@field combo          integer
---@field action         integer
---@field cooldown       number
---@field previousSpeed? number
---@field state          string
---@field c              Internal.UIBase.GeneratedControls.TowerOverlay
local Battle = {}

---@param view  Source.XX2.Overlay
---@param actor Source.MapActors.Enemy
function Battle:init(view, actor) end

function Battle:fastForward() end

function Battle:refreshBars() end

function Battle:refresh() end

---@param limit? integer
---@return integer
function Battle:roll(limit) end

---@param key string
function Battle:queueAward(key) end

---@param amount integer
function Battle:gain(amount) end

---@param action integer
function Battle:command(action) end

---@param damage   integer
---@param critical boolean
function Battle:counterEffects(damage, critical) end

function Battle:strike() end

---@param name     string
---@param left     boolean
---@param critical boolean
---@param damage   integer
function Battle:animate(name, left, critical, damage) end

---@param target "HitLeft" | "HitRight" | "HitParty"
---@param amount integer
function Battle:showDamage(target, amount) end

---@param clip   string
---@param x      number
---@param y      number
---@param left   boolean
---@param damage integer
---@param party? boolean
function Battle:playStrike(clip, x, y, left, damage, party) end

---@param dt number
function Battle:tick(dt) end

---@param won boolean
function Battle:finish(won) end

---@param ok       boolean
---@param cancel   boolean
---@param command? string
function Battle:input(ok, cancel, command) end

return Battle
