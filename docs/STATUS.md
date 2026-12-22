# Status

## Phase
Prompt 12: Secret Realms. A Core Formation life can start a seeded 8-12 floor run, pick relics, and resume after the app is killed.

## What changed
- Secret Realms unlock at Core Formation. Adventure opens a vertical floor map with combat, elite, rest, merchant, event, treasure, and boss floors.
- Each cleared floor offers 1 of 3 relics. Forty relics cover the five elements plus neutral. Caps hold damage, HP, cooldown, damage taken, and rest heal.
- Runs save on every realm command and on pause. Abandoning keeps half the marks and scaled partial rewards. The summary shows the seed.
- Save version is 4, with version 1 to 3 fixtures migrating forward. Pause and focus-out now write the save; the previous pause path returned before writing.
- `scripts/test` skips a second Godot import when the class cache is already newer than the watched scripts, so the suite stays inside the 20 s budget on this PC.

## Next 3 tasks
1. Prompt 13: reincarnation, Dao Tree, achievements, onboarding, and settings.
2. Prompt 14: content scale-up and the balance bot.
3. Prompt 15: generate the six-image style board and wait for approval before drawing at scale.

## Known issues
- `scripts/sim_balance` is still a stub.
- Dao stays sealed until Prompt 13.
- Regions 3 to 5 have hunt nodes, but their authored bosses wait for later content.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- Android BACK on the combat result screen can leave the app instead of closing the result. Relaunch restores the save.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
