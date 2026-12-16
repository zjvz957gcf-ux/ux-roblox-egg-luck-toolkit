# Egg Luck Toolkit

> **Reusable, server-first Luau building blocks for Roblox egg and animal collection games.**
>
> Configure your own animal rarities, roll dice-based luck, add permanent upgrades, and keep rewards on the server.

[![Language: Luau](https://img.shields.io/badge/language-Luau-blue)](https://luau.org/)
[![Platform: Roblox](https://img.shields.io/badge/platform-Roblox-00A2FF)](https://create.roblox.com/)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

## Why this toolkit?

Egg and animal collection games often need the same building blocks: weighted rarity rolls, luck dice, upgrades, and clear server/client boundaries. This repository provides small, configurable Luau modules you can adapt to your own experience instead of starting those pieces from scratch.

The toolkit is designed to work with **your game's existing animal and rarity definitions**. It does not ship a new rarity catalog, game assets, DataStore wrapper, UI, or complete game. You remain in control of your content and balance.

## Included modules

| Module | What it does |
| --- | --- |
| `LuckEngine` | Selects one rarity from your ordered rarity list and weights. Higher luck gradually favors higher entries in that list. |
| `Dice` | Rolls configured dice on the server and returns each result plus additive luck points. |
| `UpgradeService` | Calculates the next upgrade price and returns a safe purchase result with updated balance, level, and luck. |
| `ServerExample` | Shows how to connect existing rarity data, dice, permanent luck, and a rarity roll. |

## Quick start

### 1. Add the modules to Roblox Studio

Copy the `src` folder into your Rojo project, or create a `Folder` named `EggLuckToolkit` in `ReplicatedStorage` and add these ModuleScripts:

```text
ReplicatedStorage
└── EggLuckToolkit
    ├── init
    ├── Dice
    ├── LuckEngine
    └── UpgradeService
```

For Rojo, map `src/` as a ModuleScript package/folder using the project layout you already use. `init.luau` exposes the modules as `Toolkit.Dice`, `Toolkit.LuckEngine`, and `Toolkit.UpgradeService`.

### 2. Require it from a server Script

```luau
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Toolkit = require(ReplicatedStorage:WaitForChild("EggLuckToolkit"))
```

Run random rolls, rarity selection, purchases, inventory grants, and saving from server code only.

### 3. Pass your existing animal rarities

Provide rarity names in ascending order from most common to rarest. The names must match the keys in your existing weight table. Replace these illustrative names and numbers with the values already used by your game:

```luau
local rarityOrder = { "Common", "Rare", "Epic", "Legendary" }
local existingGameWeights = {
    Common = 70,
    Rare = 22,
    Epic = 7,
    Legendary = 1,
}

local result = Toolkit.LuckEngine.roll(
    Random.new(),
    rarityOrder,
    existingGameWeights,
    4 -- luck from dice and permanent upgrades
)

print(result.rarity, result.displayedOdds)
```

The toolkit uses the rarity list and weights you pass in. It does not invent tiers. You can then use the selected rarity to choose one of the animals belonging to that rarity in your own existing animal catalog.

## Dice-based luck

Dice use **additive luck points**, which are easier to balance than multiplying a long chain of random multipliers:

```luau
local rolledDice = Toolkit.Dice.roll(Random.new(), {
    { id = "starter", faces = { 0, 0, 1, 1, 2, 3 } },
    { id = "lucky", faces = { 0, 1, 1, 2, 3, 5 } },
})

local permanentLuck = 2
local totalLuck = rolledDice.totalLuck + permanentLuck
```

`rolledDice.rolls` contains the exact result for each die. Send those results to the client only after the server has determined the outcome; use them to animate the dice without rerolling.

## Permanent luck upgrades

Upgrade prices, growth, bonus, and maximum level are configuration values you provide:

```luau
local config = {
    baseCost = 100,
    costGrowth = 1.8,
    bonusPerLevel = 1,
    maxLevel = 25,
}

local purchase = Toolkit.UpgradeService.purchase(balance, currentLevel, config)

if purchase.ok then
    -- Persist purchase.balance and purchase.level with your profile system.
elseif purchase.reason == "NOT_ENOUGH_CURRENCY" then
    -- Show an insufficient-currency message.
elseif purchase.reason == "MAX_LEVEL" then
    -- Show that the player has reached the maximum level.
end
```

The service is intentionally storage-agnostic: connect it to your current profile/DataStore solution instead of creating a second persistence system.

## How the rarity adjustment works

`LuckEngine.roll(rng, rarityOrder, baseWeights, luck, luckStrength?)`:

1. Checks that the supplied rarity order and positive base weights are valid.
2. Applies an increasing adjustment to entries later in the rarity order. The adjustment uses `log(1 + luck)` so repeated upgrades have diminishing impact.
3. Normalizes the adjusted weights and performs one weighted server-side roll.
4. Returns the selected rarity and its adjusted probability as `displayedOdds`.

The optional `luckStrength` defaults to `0.35` and is clamped from `0` to `2`. Tune it with your own game data. If your game needs different balancing behavior, change the formula deliberately and keep the result UI consistent with the server calculation.

## Security and integration

- Treat every remote as a request. Validate round ID, player state, selection, upgrade ID, and currency on the server.
- Never accept a client-supplied rarity, die result, luck total, cost, balance, or animal as authoritative.
- Grant the animal and save the result on the server exactly once per round.
- Make the client animation display the already-decided result; do not generate a second outcome on the client.
- Add rate limits, timeouts, inventory capacity rules, and profile error handling in your game's services.
- This package does not implement a full round manager, egg-selection UI, remotes, animal assets, or persistence. Those depend on each game's existing systems.

## Project layout

```text
src/
├── init.luau                 # Public module table
├── Dice.luau                 # Configurable server-side dice
├── LuckEngine.luau           # Weighted rarity selection
└── UpgradeService.luau       # Permanent luck upgrade calculations
examples/
└── ServerExample.server.luau # Minimal server integration example
```

## Contributing

Bug reports, examples, documentation fixes, and focused improvements are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a change. Please do not include private game assets, player data, credentials, or code you do not have permission to publish.

## License

This project is released under the [MIT License](LICENSE).
