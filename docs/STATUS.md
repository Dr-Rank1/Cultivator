# Status

## Phase
Prompt 15 is still open: 42 portraits and the phone look check remain. Prompt 16 has desktop back-navigation, pseudo-locale, and diagnostics scripts in place. Device checks are still open.

## What changed
- Android Back closes the top sheet, then returns to Cultivate, then asks before leaving. Combat results close instead of quitting the app.
- Pseudo-locale lengthens strings. A 720x1280 new-life capture stayed readable.
- `tools/logcat_ninefold.ps1` captures a filtered device log when a phone is connected.
- Forty-two enemy and boss portraits are still missing, and the phone is disconnected.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits when image generation works, then check the look on the phone.
2. Finish Prompt 16 device checks: layouts, monkey test, cold start, battery, and TalkBack.
3. Prompt 17: signed AAB, target SDK 36, and release evidence.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- The phone is disconnected, so Prompt 15 and Prompt 16 device checks have not been done.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes. A pannable ink constellation waits for the art pass.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy. A rerun passed.
