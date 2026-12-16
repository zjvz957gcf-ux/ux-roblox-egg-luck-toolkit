--!strict
-- Roll configured dice on the server. Faces contribute additive luck points.
local Dice = {}

export type Die = { id: string, faces: { number } }
export type DiceResult = { rolls: { { id: string, value: number } }, totalLuck: number }

function Dice.roll(rng: Random, equippedDice: { Die }): DiceResult
    local rolls = {}
    local totalLuck = 0
    for _, die in ipairs(equippedDice) do
        assert(#die.faces > 0, `Die {die.id} must have at least one face`)
        local faceIndex = rng:NextInteger(1, #die.faces)
        local value = die.faces[faceIndex]
        assert(value >= 0 and value == value, `Die {die.id} has an invalid face`)
        table.insert(rolls, { id = die.id, value = value })
        totalLuck += value
    end
    return { rolls = rolls, totalLuck = totalLuck }
end

return Dice
