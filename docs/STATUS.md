# Status

## Phase
Prompt 16 is complete except the 30-minute battery measurement. Prompt 15 is still open: 42 portraits remain, and the phone look needs approval. The Prompt 17 plan in `docs/RELEASE_PLAN.md` awaits approval. The Prompt 18 launch kit is in `docs/launch/`.

## What changed
- Fonts now render at their intended weights. Both variable fonts had defaulted to their thinnest weight.
- Large text was applied twice in combat, training, preparation, and tribulation. It now applies once, and every combat button stays on screen.
- Combat stats and tribulation text sit on a paper backing. Struck lanes carry a shape as well as a color.
- Reduced Motion covers the orb pulse, fades, and combat effects. Ink effects return after it is turned off. Hit sound and haptics still play.
- Plurals, number style, and dates come from `data/locales.json`. Timers show "seconds" and Dao shows the mandate date.
- Alchemy no longer rebuilds its buttons every frame, and brew errors stay visible.
- `tools/sim_assist.gd`: 15 of 15 lives reached Nascent Soul with timing assist on.
- The 720x1280 emulator passed a 30-minute guarded monkey, a call interruption, and nearly full storage.
- `docs/launch/` holds the store listing, 8 screenshots, feature graphic, icon, trailer storyboard, test plan, post-launch plan, and changelog.

## Next 3 tasks
1. Approve `docs/RELEASE_PLAN.md` and the package id, then build the signed AAB.
2. Finish the remaining 42 enemy and boss portraits when image generation works, then get a phone look approval.
3. Measure 30 minutes of idle battery drain with the cable unplugged, and give the build to 3 to 5 friends.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- Lossless textures use 66 MB of the 99 MB APK. The remaining portraits need lossy import or smaller sizes to stay under 120 MB.
- The first launch after an install takes over 3 s (3.43 s on the latest build). Later launches take 2.6 to 3.0 s.
- Godot 4.7.2 cannot expose controls to TalkBack.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
- Cave and sect banners are darker and more photographic than the mountain wash behind them.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes with terse names such as "Off 1".
- The launch kit needs a real feedback link and support email.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy, for example while the emulator runs.
