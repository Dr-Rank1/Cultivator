# Status

## Phase
Prompt 9: world, exploration, and events. Regions 1 and 2 are playable by hand and through Wander.

## What changed
- Adventure is a vertical region map with Hunt, Gather, Event, Treasure, and Boss nodes.
- Wander auto-explores by priority and respects lifespan and cooldowns.
- Twelve authored events plus a recurring Shen Wuya thread run through Dialogue Manager 4.2.0.
- Event mutations go only through EventAPI. Karma and Dao Heart now move in play and still feed Tribulation Act II.
- First kills write bestiary entries. Saves keep world flags, cooldowns, and known techniques.

## Next 3 tasks
1. Read three events on the phone and say if the writing voice is sharp enough.
2. Prompt 10: items, alchemy, and artifacts.
3. Fold phone notes into Adventure pacing and event tone.

## Known issues
- `scripts/sim_balance` is still a stub.
- Cave, Sect, and Dao stay sealed.
- Pills, talismans, and artifact charges are stub counts until Prompt 10.
- Regions 3 to 5 have hunt nodes, but their authored bosses wait for later content.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
