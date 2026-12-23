# Status

## Phase
Prompt 15: art and audio. The style board is the working lock. Main screens now use ink-wash art, icons, and sound. Prompt 15 is not finished.

## What changed
- Safe-area insets ignore window edges that sit off the desktop display, so a 1080x1920 capture no longer crushes the new-life buttons.
- Paper grain, mist, parallax banners, tab ink-bleed, and seal stamps follow Reduced Motion and the Ink effects toggle.
- Panels use a 9-slice brush frame cropped from the style board. Adaptive launcher icon layers are wired in the Android preset.
- CREDITS.md lists generated art, derived icons, CC0 audio, and 188 game-icons.net icons. Assets are about 47 MB, under the 120 MB budget.
- 38 enemy and cast portraits are in. 42 enemy and boss portraits are still missing and fall back to the mist fox.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits, then recheck combat on the phone.
2. Prompt 16: mobile hardening, accessibility, and the QA checklist.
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
