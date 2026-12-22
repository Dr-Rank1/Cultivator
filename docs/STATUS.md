# Status

## Phase
Prompt 3: design bible. Rules, lore, art and balance contracts are written. No gameplay code yet.

## What changed
- Filled docs/GDD.md with formulas, `[T]` tunables, the realms table, and 40 Dao Tree nodes.
- Filled docs/BALANCE_TARGETS.md, docs/WORLD.md, docs/ART_BIBLE.md and docs/ROADMAP.md.
- Recorded the Prompt 3 locks and resolutions in docs/DECISIONS.md.

## Next 3 tasks
1. Prompt 4: architecture, saves, and the test harness.
2. Prompt 5: cultivation loop and first mobile UI.
3. Prompt 6: combat simulation and duel simulator.

## Known issues
- `scripts/test`, `scripts/lint`, `scripts/run`, `scripts/sim_duel`, and `scripts/sim_balance` are stubs until Prompt 4.
- Prompt 6 combat win-rate bands are pending until `sim_duel` exists.
- Qi thresholds are authored to the time targets; Prompt 14 must prove them with the balance bot.
