# Status

## Phase
Prompt 15 is still open: 42 portraits remain, and the phone look still needs approval. Prompt 16 has a 30-minute monkey pass on the phone. Cold start is over the 3 s budget.

## What changed
- Combat and tribulation labels that sit on the mist wash now use ink, so they stay readable on the phone.
- The Android export leaves out duplicate jpg art and the style board. The installed debug APK is 99,021,684 bytes.
- Phone checks on CPH2375 covered five main screens, combat, Settings, and the Back order, including pause and the combat result.
- Cold start from process start to the Godot main loop was 6.4 s. Memory stayed under 350 MB.
- A seeded monkey run on CPH2375 lasted more than 30 minutes and the same process stayed alive.
- Bag, Alchemy, and Artifacts now keep Close above the tab bar.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits when image generation works, then get a phone look approval.
2. Finish Prompt 16 device checks: second screen size, battery, TalkBack, and the cold-start miss.
3. Prompt 17: signed AAB, target SDK 36, and release evidence.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- Cold start on the debug build is 6.4 s, over the 3 s budget.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo, so combat frame times are not proven yet.
- Cave and sect banners are darker and more photographic than the mountain wash behind them.
- CPH2375 refuses `wm size`, and no emulator is installed, so the second monkey screen size is still open.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes. A pannable ink constellation waits for the art pass.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy. A rerun passed.
