# Status

## Phase
The UI overhaul (UI-A to UI-K) is built and has been through four visual review rounds. `docs/UI_QA.md` holds the scores, and all 76 screens now clear the bar. The new interface has not run on a phone yet. Prompt 17 is complete, Prompt 18's launch kit is in `docs/launch/`, and monetization was skipped. Prompt 16 still lacks the 30-minute battery measurement, and Prompt 15 still lacks 42 portraits.

## What changed
- Breakthrough pills and Tribulation Insight now raise the real chance to ascend. Before, they changed only the estimate. The prepared rate is 0.79.
- Auto-battle wins 34-44% of fights against the three earth bosses with the starter techniques, up from about 1%. Those bosses wind up more slowly.
- 600 simulated lives, 200 per style, passed every balance contract. `scripts/sim_balance --jobs 4` runs lives in parallel, and map lookups are faster.
- Forge stats, codex totals, mandates, achievements, titles, cave gains, and toxicity animate. Counters wait until a ceremony ends.
- Cave buildings and the sect crest grow on tall screens.
- The fourth review round reworked the 18 weakest screens. Cave buildings, the crowned bosses, victories without loot, and the Spirit Puppet have new art drawn in code.
- Plain lists and sheets open with a shared header. Training Grounds shows the chosen foe, Techniques shows an element wheel, and the sect master highlights one lesson.
- The title sits under the moon, the Secret Realm crest fills tall screens, and sect contribution and bag counts animate.
- Every screen was rebuilt in the ink night style from one shared UI kit, with a fixed top bar, a bottom tab bar, bottom sheets, and ink transitions.
- Every button answers with motion, sound, and a haptic tick. Breakthroughs, rare drops, new techniques, victories, and returns from offline play get ceremonies that a tap skips.
- Cultivate is a living scene with a round qi gauge. Duels show intent in a contracting ring and techniques as round tokens.
- Next Goal, Heavenly Rankings, the Collection Codex, titles, realm gifts, and a mandate chest were added. Saves are now version 7.
- The first three review rounds fixed 15 problems. `scripts/ui_review` recaptures every screen.
- The store screenshots in `docs/launch/` show the new interface.

## Next 3 tasks
1. Install the debug build on the phone and measure cold start, memory, and frame times on the home screen, in Breath Sync, in duels, and in ceremonies. Check Back, sound, and haptics.
2. Decide whether to delete the unused old screens to free space in the APK, and whether auto-battle should choose techniques better against earth bosses.
3. Back up the upload key (`docs/SIGNING.md`), measure 30 minutes of idle battery drain, and build a new release with `scripts/bump_version` and `scripts/build_release`.

## Known issues
- The new interface was checked on desktop only. Frame times, cold start, Back, sound, and haptics on a phone are unverified, and the release build on the phone is older.
- The debug APK is 110.6 MB of the 120 MB budget. Unused old screens and art are still packaged.
- The old screen scripts in `ui/` are unused by the game and were kept because deleting them needs approval.
- Nothing in the game maps to the Immortal rarity tier yet.
- Encounter choices, heart demon answers, and thunder lanes have no glowing primary action.
- The latest balance check used 200 lives per style. The release checklist asks for 500 per style and a 2000-life soft-lock sweep.
- With the automatic loadout for their realm, auto-battle still rarely beats `iron_rival`, `canyon_iron_tyrant`, or `frostpeak_remnant` (0-5%). Skilled play with that loadout wins about 60%.
- 42 enemy portraits are missing. Duels now use silhouettes, so players no longer see the stand-in fox.
- Godot 4.7.2 cannot expose controls to TalkBack.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
- The launch kit and `PRIVACY_POLICY.md` need a real feedback link, developer name, and support email.
- The upload key has not been backed up yet, and the CI signing secrets are not set, so the CI tag job is untested.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy.
