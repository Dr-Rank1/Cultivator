# Status

## Phase
Prompt 15 is still open: 42 portraits remain, and the phone look still needs approval. Prompt 16 has phone cold-start, frame-time, and monkey evidence. One cold-start sample is still just over 3 s.

## What changed
- The shell now builds Adventure, Cave, Sect, Dao, Settings, Bag, combat, and the other sheets the first time they open.
- Five cold starts on CPH2375, from process start to the Godot main loop, were 2.78, 3.17, 2.77, 2.69, and 2.70 s. The median is 2.77 s.
- After that build, Adventure, Bag, Settings, Training Grounds, Brook Crab combat, and Back all worked on the phone.
- Pseudo-locale captures at 720x1280 kept later-screen labels readable. Home and return kept the same phone life.
- A phone accessibility dump still showed no control names. TalkBack could not be switched on from adb.
- SurfaceFlinger samples while Brook Crab was on screen had medians of 16.64 ms and 16.50 ms. Cultivate idle median was 33.36 ms.
- The installed debug APK is 99,030,329 bytes.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits when image generation works, then get a phone look approval.
2. Finish Prompt 16 device checks: second screen size, battery, a TalkBack pass, audio focus, and the one cold start over 3 s.
3. Prompt 17: signed AAB, target SDK 36, and release evidence.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- One of five cold starts on the debug build was 3.17 s, just over the 3 s budget.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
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
