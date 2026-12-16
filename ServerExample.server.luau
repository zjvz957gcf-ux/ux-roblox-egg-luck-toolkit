--!strict
-- Minimal server-only example. Replace rarity names/weights with your game's existing data.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Toolkit = require(ReplicatedStorage:WaitForChild("EggLuckToolkit"))

local rng = Random.new()
local rarityOrder = { "Common", "Rare", "Epic", "Legendary" }
local existingGameWeights = { Common = 70, Rare = 22, Epic = 7, Legendary = 1 }
local dice = {
    { id = "starter", faces = { 0, 0, 1, 1, 2, 3 } },
    { id = "lucky", faces = { 0, 1, 1, 2, 3, 5 } },
}

local diceResult = Toolkit.Dice.roll(rng, dice)
local permanentUpgradeLuck = 2
local roll = Toolkit.LuckEngine.roll(rng, rarityOrder, existingGameWeights, diceResult.totalLuck + permanentUpgradeLuck)

print("Dice rolls:", diceResult.rolls, "Rarity:", roll.rarity, "Chance:", roll.displayedOdds)
-- Only the server should grant the resulting animal and save it to the player's profile.
