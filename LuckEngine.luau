--!strict
-- Server-side weighted rarity rolls. Pass the game's existing rarity order and weights.
local LuckEngine = {}

export type RarityWeights = { [string]: number }
export type RollResult = { rarity: string, displayedOdds: number, luck: number }

function LuckEngine.roll(
    rng: Random,
    rarityOrder: { string },
    baseWeights: RarityWeights,
    luck: number,
    luckStrength: number?
): RollResult
    assert(#rarityOrder > 0, "rarityOrder must not be empty")
    assert(luck >= 0 and luck == luck, "luck must be a non-negative number")

    local strength = math.clamp(luckStrength or 0.35, 0, 2)
    local effectiveLuck = math.log(1 + luck)
    local totalWeight = 0
    local adjusted: { number } = {}

    for index, rarity in ipairs(rarityOrder) do
        local base = baseWeights[rarity]
        assert(base and base > 0 and base == base, `Missing positive base weight for rarity: {rarity}`)
        local progress = if #rarityOrder == 1 then 0 else (index - 1) / (#rarityOrder - 1)
        local factor = 1 + effectiveLuck * strength * progress * progress
        local weight = base * factor
        adjusted[index] = weight
        totalWeight += weight
    end

    local ticket = rng:NextNumber(0, totalWeight)
    local cumulative = 0
    for index, rarity in ipairs(rarityOrder) do
        cumulative += adjusted[index]
        if ticket <= cumulative then
            return {
                rarity = rarity,
                displayedOdds = adjusted[index] / totalWeight,
                luck = luck,
            }
        end
    end

    local last = #rarityOrder
    return { rarity = rarityOrder[last], displayedOdds = adjusted[last] / totalWeight, luck = luck }
end

return LuckEngine
