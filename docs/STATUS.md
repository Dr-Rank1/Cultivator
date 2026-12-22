# Status

## Phase
Prompt 13: reincarnation, Dao Tree, achievements, onboarding, and settings. Alpha 0.5. The long game is playable from a new life through reincarnation.

## What changed
- Chosen reincarnation unlocks at Core Formation. Karmic Return before that still keeps meta progress. Dao Insight uses the GDD formula. The new-life screen shows the last life, peak realm, age, insight, bestiary, and achievements.
- The Dao Tree has 40 nodes. Tapping a node spends Dao Insight when the prerequisites and cost allow it. Respec refunds every spent point.
- Sixty achievements, a bestiary, a codex, and three daily Heavenly Mandates. Mandate days use local time and do not reset when the clock moves backward.
- A skippable tutorial teaches Breath, breakthrough, fight, Guard, loot, and the Awakening Rain, then one-shot hints take over.
- Settings cover language, volume, haptics, reduced motion, text size, timing assist, auto-guard, clipboard save export and import, double-confirm delete, and credits.
- Save version is 5, with earlier fixtures migrating forward.

## Next 3 tasks
1. Prompt 14: scale content to the v1 counts and make `scripts/sim_balance` enforce the balance contracts.
2. Prompt 15: generate the six-image style board and wait for approval before drawing at scale.
3. Prompt 16: mobile hardening, accessibility, and the QA checklist.

## Known issues
- `scripts/sim_balance` is still a stub.
- The Dao Tree is a two-column list of nodes. A pannable ink constellation waits for the art pass.
- Regions 3 to 5 have hunt nodes, but their authored bosses wait for later content.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- Android BACK on the combat result screen can leave the app instead of closing the result. Relaunch restores the save.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
