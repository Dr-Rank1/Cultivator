# Status

## Phase
Prompt 10: items, alchemy, and artifacts. A life can gather Region 2 herbs, brew a pill, and equip an artifact.

## What changed
- Bag, loot, and a single ModifierStack now drive qi gain, combat stats, and cooldowns. `explain(stat)` lists every source.
- Alchemy recipes brew in a furnace that keeps ticking offline. Toxicity follows the GDD curve, and the bag shows the predicted effect before a pill is used.
- Artifacts fill four slots, refine with element inlays, and can be dismantled or upgraded. Comparison deltas use jade for gains and cinnabar for losses.
- Save version is 2. Version 1 lives migrate herbs, pills, and talismans into the bag.
- Region 2 Cloud Herbs grant cloudmoss, and Well Cache grants an Iron Saber.

## Next 3 tasks
1. Use pills on the phone until the toxicity warning appears, then take the next one and say if the warning came in time.
2. Prompt 11: Cave Dwelling and sects.
3. Fold phone notes into Adventure pacing and event tone.

## Known issues
- `scripts/sim_balance` is still a stub.
- Cave, Sect, and Dao stay sealed.
- Regions 3 to 5 have hunt nodes, but their authored bosses wait for later content.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- From a clean toxicity of 0, the warning appears before the fifth Qi Pill, because each pill adds 12 and the warning starts when the next pill would pass 50.
