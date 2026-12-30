# QA Checklist

Prompt 16 checks on CPH2375 (720x1612) and emulator `ninefold720` (720x1280). Screenshots are in `docs/qa/`. Everything below the first section was recorded before the UI overhaul.

## After the UI overhaul
- [x] 76 screens and states captured at 720x1280, 1080x1920, and 1080x2400 on desktop. Scores and contrast are in `docs/UI_QA.md`.
- [x] `tests/walk/test_shell.gd` covers Back on every page and sheet, in duels, trials, and encounters.
- [x] Large text at 720x1280 kept the main pages, a duel, an encounter, and a trial inside the screen. The adventure route needs a short scroll.
- [x] The 18 screens reworked in the fourth review round keep their content inside the screen with large text.
- [x] The debug APK is 110,553,018 bytes, under 120 MB.
- [ ] Cold start, memory, frame times, Back, sound, haptics, and a monkey run on a phone. The phone was disconnected.

## Layouts
- [x] 1080x1920 new-life capture: origin buttons and Begin this life are fully visible.
- [x] 720x1280 new-life capture: same controls stay readable.
- [x] Safe-area API is applied, and desktop windows taller than the monitor do not invent a bottom inset.
- [x] Desktop captures at 360x640, 412x915, 1080x2400, and 1200x1920 keep Begin this life and the origin buttons visible. These are window captures, not phone captures.
- [x] Emulator `ninefold720` accepted `wm size`. Cultivate stayed readable at 360x640, 412x915, 720x1280, 1080x1920, 1080x2400, 1200x1920, and a 1768x2208 foldable width. At 360x640 the lower Cultivate buttons needed a scroll. The new-life screen was checked at 720x1280.
- [x] Portrait-only is recorded in docs/DECISIONS.md. `project.godot` sets handheld orientation to portrait.
- [x] CPH2375 at 720x1612: Cultivate, Adventure, Cave, Sect, Dao, Settings, and combat stayed readable. The status bar and gesture inset did not cover the title or the tab bar.
- [x] Bag and Artifacts keep Close visible above the tab bar on CPH2375.

## Lifecycle
- [x] Save already writes on pause, focus-out, close, and back.
- [x] Back order is implemented: close the top sheet, then Cultivate, then confirm exit. `quit_on_go_back` is false. Covered by `tests/test_back_nav.gd`.
- [x] The same back order on CPH2375: Settings closed, Adventure returned to Cultivate, Cultivate asked before leaving, combat paused, and the combat result closed.
- [x] Home and return on CPH2375 kept process 17779 and the same life: Body Tempering Stage 10, Qi 18.82K.
- [x] On 30 Dec, Home and return kept process 13713 and the defeat screen from the Mist Sovereign fight.
- [x] Audio focus on CPH2375: the game OpenSL player was started in the foreground, paused after Home, and started again after return. Process 19674 stayed alive.
- [x] Call interruption on emulator `ninefold720` (`adb emu gsm call`): the game kept focus and process 2535 stayed alive. `dumpsys audio` showed the game player muted (`mutedState:clientVolume`) while the ringtone played and unmuted after the call ended. The life was intact. A real carrier call on CPH2375 was not placed.
- [x] Upgrade installs with `adb install -r` kept the save on CPH2375 and on the emulator.
- [x] A shell notification on CPH2375 left process 13713 in the foreground on Cultivate. That is not a phone call.

## Performance and battery
- [x] Idle screens cap at 30 fps and combat at 60 fps. Idle screens also request low-processor mode.
- [x] Particles and shaders stop on hidden screens. Tribulation clouds no longer update while hidden, and ink effects come back after Reduced Motion is turned off.
- [ ] A 30-minute idle drain on a phone. USB debugging keeps CPH2375 charging, and the emulator battery is simulated, so drain was not measured. The deviation is in docs/DECISIONS.md.
- [x] Per-frame work trimmed: no event array when nothing happened, no repeated portrait lookups in combat, no tribulation snapshot on frames without a tick, and accessibility names sync only where the engine supports them. Alchemy builds its recipe buttons once, and Cave and Sect rebuild at most once a second while a timer runs. Label text is still rebuilt each frame on Cultivate and in combat.
- [x] Cold start on CPH2375 after lazy screen creation: five samples from process start to `OnGodotMainLoopStarted` were 2.78, 3.17, 2.77, 2.69, and 2.70 s. After the accessibility build, the first launch was 3.69 s, then 3.17, 2.78, 2.71, and 2.76 s. On 30 Dec the game was missing from the phone and was reinstalled. The first launch was 4.67 s, then 2.67, 2.70, 2.66, and 2.70 s. After the combat build, four cold starts were 2.80, 2.75, 2.75, and 2.67 s. Samples over 3 s remain. After the save fix: 2.61, 2.73, 2.80, 2.61, and 2.77 s. After the font and locale build: 3.24 s on the first launch after install, then 2.71, 2.69, 2.67, and 2.69 s. After the layout fixes: 3.43 s on the first launch, then 2.73, 2.98, 2.69, and 2.70 s. The deviation is in docs/DECISIONS.md.
- [x] meminfo on CPH2375: TOTAL PSS 251062 KB after launch, under 350 MB. Graphics about 75 MB. A later sample on the font and locale build was 210085 KB.
- [x] Combat frame times on CPH2375 from SurfaceFlinger while Brook Crab was visible: p50 16.64 ms and 16.50 ms, p90 20.59 ms and 19.12 ms. A few frames exceeded 33 ms. Cultivate idle p50 was 33.36 ms.
- [x] Installed debug APK is 99,038,891 bytes, under the 120 MB install budget. Duplicate jpg art and the style board are excluded from the Android export.
- [x] Textures import lossless, Godot's 2D default, and rendered on CPH2375 and the emulator. They take 66 MB of the APK. The choice and its limit are in docs/DECISIONS.md.

## Accessibility
- [x] Large text scales labels and buttons to 150%. New-life screens at 1080x1920 and 720x1280 stayed readable.
- [x] Combat, training, preparation, and tribulation labels were scaled twice (225%) and pushed Guard and Flee off screen. They now scale once, portraits shrink to fit, and every combat button stayed on screen at 720x1280 with large text.
- [x] `python tools/contrast_check.py`: ink 14.90:1, ink soft 8.16:1, cinnabar 5.09:1, jade 5.09:1 on paper, ink 5.15:1 on the sampled combat wash, ink 11.30:1 on the paper backing in the worst case.
- [x] Combat labels on the phone wash are ink and stayed readable after the contrast fix. HP, Qi, Resonance, and all tribulation text now sit on a paper backing.
- [x] Both bundled fonts are variable and had rendered at their lightest weight. Body text is now 400 and display text 600.
- [x] Elements pair color with a shape. Struck tribulation lanes also show ▲, and guarded lanes ◆.
- [x] Full playthrough with timing assist on: `godot --headless -s res://tools/sim_assist.gd -- --runs 5 --seed 1` took 15 of 15 lives to Nascent Soul across three styles, with no soft locks.
- [x] Reduced Motion and the Ink effects toggle hide grain, mist, drift, wipes, and stamps. Reduced Motion also stops the orb pulse, new-life fades, combat slashes, and drifting damage numbers. Hit sound and haptics still play, and Haptics off silences every buzz.
- [x] Screen reader names: buttons, labels, the name field, and the breath ring set `accessibility_name` from their visible text. `tests/test_access.gd` covers the initial name and a later text change. A CPH2375 `uiautomator` dump still showed 7 nodes and 0 names. TalkBack is installed, but adb cannot turn it on without WRITE_SECURE_SETTINGS.
- [x] Screen-reader gap documented. TalkBack on emulator `ninefold720` was enabled. The game window stayed in front, and the dump still showed no named controls. Godot 4.7.2 does not include the later Android AccessKit support.

## Localization
- [x] Pseudo-locale: `tests/test_pseudo.gd` lengthens every string, and a 720x1280 new-life capture with accents and brackets kept the origin buttons and Begin this life visible.
- [x] Pseudo-locale at 720x1280 on Cultivate, Adventure, Cave, Sect, Dao, Settings, Bag, Training Grounds, and Brook Crab combat. Lengthened labels stayed inside their buttons. Adventure and Dao needed a scroll to reach the last actions, and those last actions stayed above the tab bar. Settings needed a scroll to reach Copy diagnostics, and Continue stayed pinned.
- [x] Plural rules, decimal separator, and date order live in `data/locales.json`. `tests/test_locale.gd` covers them. The offline sheet says "1 second" or "540 seconds", Furnace, cave, and sect timers use the same plural, and Dao shows the mandate date.
- [x] Simplified Chinese is not added.

## Robustness
- [x] `tests/test_robust.gd`: qi at 1e300 formats in scientific notation, and 40 corrupt saves load as null or a state.
- [x] 30-minute monkey test on two screen sizes with zero crashes.
- [x] CPH2375 monkey, seed 16: 6000 events in 412 s, then 28000 events in 2005 s. Process 18268 stayed alive. No crash in the crash buffer.
- [x] 720x1280 emulator monkey, seed 16, guarded by `tools/monkey_guard.sh`: 28000 events in 1742 s, then 2500 more events (seed 17) in 167 s on the same process, 31.8 minutes in total. Process 2301 stayed alive. The game was in front for 344 of 345 checks and was relaunched once. No crash, ANR, or script error from the game. This ran on the build before the layout fixes. Samples are in `docs/qa/monkey_720_samples.jpg`.
- An earlier unguarded emulator run (28000 events, 1952 s) also had no crash, but it spent its later part on the launcher, so it is not counted.
- [x] Clock changes: `tests/test_tick_and_offline.gd` covers a backward clock and a capped forward jump. `tests/test_meta.gd` covers mandate days.
- [x] Nearly full storage on the emulator: `/data` was filled to 2060 KB free. Pressing Home wrote a valid save (Lin, stage 9) and the game resumed. The filler was removed afterward. A fully failed write is handled in `DiskSaveFs.write_text` but was not triggered on a device.

## Diagnostics
- [x] Settings can copy version, Godot version, seed, and the last 200 log lines.
- [x] `tools/logcat_ninefold.ps1` captured a filtered log on CPH2375. The boot log showed the Godot engine start and no script errors.
