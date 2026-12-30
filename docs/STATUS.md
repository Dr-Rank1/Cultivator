# Status

## Phase
Prompt 15 is still open: 42 portraits remain, and the phone look still needs approval. Prompt 16 now has a 720x1280 emulator. The second-size monkey is not finished.

## What changed
- Combat portraits are larger and sit side by side, so the crab and the cultivator read on the phone.
- Five combat intents that printed their raw keys now have English strings. HP, Qi, and Resonance use a paper outline on the wash.
- The phone had been uninstalled. The debug APK was reinstalled, and the previous phone life was gone. A new life was started for the look check.
- After that reinstall, the first launch was 4.67 s. Four later cold starts were 2.67, 2.70, 2.66, and 2.70 s. After the combat build, four cold starts were 2.80, 2.75, 2.75, and 2.67 s.
- Home and return kept the same process. A posted notification left the game in the foreground.
- The installed debug APK is 99,025,925 bytes.
- A 720x1280 emulator with the host GPU showed the new-life screen and Cultivate. Cultivate was also captured at 360x640, 412x915, 1080x1920, 1080x2400, 1200x1920, and 1768x2208.
- TalkBack on that emulator did not receive control names. Godot 4.7.2 is from August 2026, before Android AccessKit landed.
- Disk saves now fail when the write does not finish, instead of reporting success.

## Next 3 tasks
1. Finish the remaining 42 enemy and boss portraits when image generation works, then get a phone look approval.
2. Finish Prompt 16 device checks: the 30-minute emulator monkey, battery, the TalkBack gap, a call interruption, and the cold starts over 3 s.
3. Prompt 17: signed AAB, target SDK 36, and release evidence.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait. Mist Sovereign on CPH2375 showed that fox.
- The first launch after the 30 Dec reinstall was 4.67 s. Later samples stayed under 3 s.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
- Cave and sect banners are darker and more photographic than the mountain wash behind them.
- CPH2375 refuses `wm size`. The 720x1280 emulator is up, and its 30-minute monkey has not finished.
- TalkBack on the emulator saw the game window and no named controls.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes. A pannable ink constellation waits for the art pass.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy. A rerun passed.
