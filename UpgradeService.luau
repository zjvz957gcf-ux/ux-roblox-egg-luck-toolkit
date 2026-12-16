--!strict
-- Pure server-side upgrade helpers. Persist the returned values with your profile system.
local UpgradeService = {}

export type Config = { baseCost: number, costGrowth: number, bonusPerLevel: number, maxLevel: number }
export type PurchaseResult = { ok: boolean, reason: string?, balance: number, level: number, luck: number, cost: number? }

function UpgradeService.costForNextLevel(level: number, config: Config): number?
    if level >= config.maxLevel then return nil end
    return math.floor(config.baseCost * (config.costGrowth ^ level))
end

function UpgradeService.purchase(balance: number, currentLevel: number, config: Config): PurchaseResult
    local cost = UpgradeService.costForNextLevel(currentLevel, config)
    if cost == nil then
        return { ok = false, reason = "MAX_LEVEL", balance = balance, level = currentLevel, luck = currentLevel * config.bonusPerLevel }
    end
    if balance < cost then
        return { ok = false, reason = "NOT_ENOUGH_CURRENCY", balance = balance, level = currentLevel, luck = currentLevel * config.bonusPerLevel, cost = cost }
    end
    local nextLevel = currentLevel + 1
    return { ok = true, balance = balance - cost, level = nextLevel, luck = nextLevel * config.bonusPerLevel, cost = cost }
end

return UpgradeService
