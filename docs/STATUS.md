# Status

## Phase
Prompt 11: Cave Dwelling and sects. A Foundation life can join a sect, build the cave, finish construction offline, run a mission, and learn a signature technique.

## What changed
- Cave Dwelling unlocks at Foundation Establishment. Spirit Array, Herb Garden, Alchemy Furnace, Forge, and Library build in real time, including while the app is closed. The queue holds two jobs. First ranks finish in 22 seconds so the offline toast can be checked on a phone.
- Azure Sword Pavilion, Jade Furnace Hall, and Iron Mountain Body Hall offer an informed join preview, ranks, a three-mission board, a shop, master techniques, and rival duels. Leaving spends 20% of stones, clears contribution, and keeps learned techniques.
- Cave and sect bonuses flow through ModifierStack. Save version is 3, with version 1 and 2 fixtures migrating forward.
- Cave and Sect tabs replace the sealed screens. Combat uses the known technique loadout, capped at four buttons.

## Next 3 tasks
1. Prompt 12: Secret Realms.
2. Prompt 13: reincarnation, Dao Tree, achievements, onboarding, and settings.
3. Fold phone notes into Adventure pacing and event tone.

## Known issues
- `scripts/sim_balance` is still a stub.
- Dao stays sealed.
- Regions 3 to 5 have hunt nodes, but their authored bosses wait for later content.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- Android BACK on the combat result screen can leave the app instead of closing the result. Relaunch restores the save.
