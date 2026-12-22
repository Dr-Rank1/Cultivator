# Status

## Phase
Prompt 6: combat simulation and duel simulator. Wuxing Duel runs as a pure 10 Hz sim with no combat UI yet.

## What changed
- Combat sim covers actors, techniques, elements, resonance, Guard, Parry, Dodge, statuses, telegraphed intents, boss phases, flee, loot, and snapshots.
- Data: 10 starter techniques, 12 regular enemies, 2 bosses, loot tables, and `data/tuning/combat.json`.
- `scripts/sim_duel` runs naive, auto, and manual_optimal policies. First-boss bands are recorded in `docs/BALANCE_TARGETS.md`.
- GUT covers the Prompt 6 exact cases and the 100000 ticks/s budget.

## Next 3 tasks
1. Prompt 7: combat UI and feel.
2. Prompt 8: breakthroughs and tribulation.
3. Prompt 9: world, exploration and events.

## Known issues
- `scripts/sim_balance` is still a stub.
- There is no combat UI yet. Adventure, Cave, Sect, and Dao stay sealed.
- The major-realm gate is a stub: Break Through reports that the Tribulation arrives in a later build.
- Qi thresholds are authored to the time targets; Prompt 14 must prove them with the balance bot.
- Windowed MCP boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
