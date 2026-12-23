# Status

## Phase
Prompt 15 is still open: 42 portraits and the phone look check remain. Prompt 16 has started on desktop-verifiable hardening.

## What changed
- Large text now scales to 150 percent. Jade labels were darkened to clear 4.5:1 on paper.
- Idle screens cap at 30 fps. Settings can copy diagnostics. Corrupt-save fuzz and a 1e300 qi format check are in the test suite.
- Desktop new-life captures at 360x640, 412x915, 1080x2400, and 1200x1920 keep the origin buttons and Begin this life visible.
- Prompt 15 art, safe-area, ink effects, and the brush panel frame are already on main. Forty-two portraits are still missing.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits when image generation works, then check the look on the phone.
2. Finish Prompt 16 device checks: layouts, monkey test, cold start, and battery.
3. Prompt 17: signed AAB, target SDK 36, and release evidence.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- The phone is disconnected, so the Prompt 15 look check on device has not been done.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes. A pannable ink constellation waits for the art pass.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- Android BACK on the combat result screen can leave the app instead of closing the result. Relaunch restores the save.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
