---@meta Source.Gameplay.MotaBattleAbility

---@class Source.Gameplay.MotaCriticalResult: GlobalCore.GameplayAbilityResult
---@field code Enums.CriticalResultCode
---@field data { value?: integer }

---@class Source.Gameplay.MotaBattleData
---@field damage          integer | nil                                                     Nil if the player cannot damage the enemy.
---@field critical        Source.Gameplay.MotaCriticalResult
---@field handbookDefense integer
---@field playerAttack    { attackerATK: integer, defenderDEF: integer, hitCount: integer }
---@field enemyAttack     { attackerATK: integer, defenderDEF: integer, hitCount: integer }

---@class Source.Gameplay.MotaBattleResult: GlobalCore.GameplayAbilityResult
---@field code Enums.BattleResultCode
---@field data Source.Gameplay.MotaBattleData

---@class Source.XX2.EnemyStats
---@field hp              integer
---@field atk             integer
---@field defense         integer
---@field hits            integer
---@field limit           integer
---@field magic           boolean
---@field fx              string
---@field sticky          boolean
---@field criticalPercent integer

---@class Source.XX2.ForecastInput
---@field hp     integer
---@field mat    integer
---@field mdf    integer
---@field hits   integer
---@field magic  integer
---@field atk    integer
---@field def    integer
---@field pierce integer
---@field guard  integer
---@field fixed  integer

---@class Source.XX2.Forecast: Source.XX2.ForecastInput
---@field strike   integer
---@field counter  integer
---@field rounds   integer
---@field loss     integer
---@field critical integer

---@class Source.XX2.ExchangeInput
---@field life    integer
---@field hp      integer
---@field hit     integer
---@field counter integer
---@field hits    integer
---@field fatigue integer
---@field sticky  integer

---@class Source.XX2.Exchange: Source.XX2.ExchangeInput
---@field left         integer
---@field received     integer
---@field lifeAfter    integer
---@field fatigueAfter integer

---@class Source.Gameplay.MotaBattleAbility: GlobalCore.GameplayAbility
---@field id  string
---@field new fun(): Source.Gameplay.MotaBattleAbility
local MotaBattleAbility = {}

--- Run one synchronous common graph on its event payload.
---@overload fun(name: "Forecast", input: Source.XX2.ForecastInput): Source.XX2.Forecast
---@overload fun(name: "Exchange", input: Source.XX2.ExchangeInput): Source.XX2.Exchange
---@param name  string
---@param input table
---@return table
function MotaBattleAbility.Evaluate(name, input) end

--- Read a live enemy's attributes or the General Data definition.
---@param unit   string
---@param actor? Source.MapActors.Enemy
---@return Source.XX2.EnemyStats
function MotaBattleAbility.Stats(unit, actor) end

---@param unit   string
---@param player Source.MapActors.Player.Player
---@param actor? Source.MapActors.Enemy
---@return Source.XX2.ForecastInput
function MotaBattleAbility.Snapshot(unit, player, actor) end

--- Compute the map readout without constructing an ability or settlement Effects.
---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return integer | nil damage                        Nil when the player cannot damage the enemy.
---@return Source.Gameplay.MotaCriticalResult critical
function MotaBattleAbility.PreviewDamage(enemy, player) end

---@param abilitySystem GlobalCore.AbilitySystemComponent
---@param eventData     GlobalCore.GameplayEventData
---@return Source.Gameplay.MotaBattleResult
function MotaBattleAbility:calculate(abilitySystem, eventData) end

---@param abilitySystem GlobalCore.AbilitySystemComponent
---@param eventData     GlobalCore.GameplayEventData
---@return Source.Gameplay.MotaBattleResult
function MotaBattleAbility:activate(abilitySystem, eventData) end

---@param attacker Source.MapActors.Player.Player | Source.MapActors.Enemy
---@param defender Source.MapActors.Player.Player | Source.MapActors.Enemy
---@return integer
function MotaBattleAbility.CalculateDamagePerRound(attacker, defender) end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return Source.Gameplay.MotaCriticalResult
function MotaBattleAbility.CalculateCriticalValue(enemy, player) end

return MotaBattleAbility
