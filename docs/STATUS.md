# Status

## Phase
Prompt 4: architecture, saves, and the test harness. The sim boots, ticks, saves, and recovers. No cultivation loop yet.

## What changed
- Added `sim/`, autoloads, JSON content, i18n, NumberFormat, GUT 9.7.1, and gdtoolkit 4.8.0.
- Versioned atomic saves with 3 backups, SHA-256 payload hash, migrations, and autosave on a 30 s timer, pause, focus-out, back, and quit.
- `scripts/test` and `scripts/lint` are green. Main shows version, ticking clock, qi, and save status.
- Android export excludes GUT and tests, and packs translations so the phone UI is not raw keys.

## Next 3 tasks
1. Prompt 5: cultivation loop and first mobile UI.
2. Prompt 6: combat simulation and duel simulator.
3. Prompt 7: breakthroughs.

## Known issues
- `scripts/sim_duel` and `scripts/sim_balance` are still stubs.
- Prompt 6 combat win-rate bands are pending until `sim_duel` exists.
- Qi thresholds are authored to the time targets; Prompt 14 must prove them with the balance bot.
- Display and UI fonts from the art bible are not chosen yet.
- Windowed MCP boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
