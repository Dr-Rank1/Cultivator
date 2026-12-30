# Status

## Phase
Prompt 17 is complete: a signed release AAB builds from a clean clone and runs on the phone. Prompt 18's launch kit is in `docs/launch/`, and monetization was skipped. Prompt 16 is complete except the 30-minute battery measurement. Prompt 15 is still open: 42 portraits remain, and the phone look needs approval. The UI overhaul has started: `docs/DESIGN.md` and three home screen directions in `docs/mockups/` await approval.

## What changed
- Every item, artifact, enemy, recipe, and technique can now be reached in play. Map nodes rotate enemies, show possible drops, and teach techniques.
- Player HP scales with realm, and all 13 bosses and rivals have phases and a 41-59% first-attempt win rate.
- Players choose a loadout of 4 to 8 techniques. Incense, talismans, brew quality, selling, and artifact upgrades now work, and the bag holds 160 stacks.
- The Spirit Puppet runs errands at Nascent Soul, each origin has its own encounter, and the four Higher Heavens appear sealed on the Dao tab.
- Secret Realm foes scale to the runner's realm, and players can leave a merchant or replay a seed.

## Next 3 tasks
1. Approve `docs/DESIGN.md` and pick a home screen direction, then mock up the other seven hero screens.
2. Build the shared UI kit and the feedback system, then rebuild each screen.
3. Back up the upload key (`docs/SIGNING.md`), finish the 42 remaining portraits, and measure 30 minutes of idle battery drain.

## Known issues
- Auto-battle rarely beats `iron_rival`, `canyon_iron_tyrant`, or `frostpeak_remnant` with the starter techniques. Balance after these changes was checked on short samples only.
- The release build on the phone predates these changes. Run `scripts/bump_version` and `scripts/build_release` to ship them.
- Store screenshots in `docs/launch/` show the older flat buttons.
- Dao Tree nodes are drawn shapes, so a screen reader cannot reach them.
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- Lossless textures use 66 MB of the 99 MB APK. The remaining portraits need lossy import or smaller sizes to stay under 120 MB.
- Debug cold starts take 2.6 to 3.0 s. The release build takes about 1.75 s.
- Godot 4.7.2 cannot expose controls to TalkBack.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
- Cave and sect banners are darker and more photographic than the mountain wash behind them.
- The launch kit and `PRIVACY_POLICY.md` need a real feedback link, developer name, and support email.
- The upload key has not been backed up yet, and the CI signing secrets are not set, so the CI tag job is untested.
- The release build was run on one phone. The 30-minute monkey run was done on the debug build only.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy, for example while the emulator runs.
