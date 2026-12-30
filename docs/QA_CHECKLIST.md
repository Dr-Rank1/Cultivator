# QA Checklist

Prompt 16 is in progress. CPH2375 is connected. Some device rows now have evidence. The rest stay open.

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
- [ ] Call interruption on a phone.
- [x] A shell notification on CPH2375 left process 13713 in the foreground on Cultivate. That is not a phone call.

## Performance and battery
- [x] Idle screens cap at 30 fps and combat at 60 fps. Idle screens also request low-processor mode.
- [ ] A 30-minute idle drain on a phone. USB debugging keeps CPH2375 charging, so drain was not measured.
- [x] Cold start on CPH2375 after lazy screen creation: five samples from process start to `OnGodotMainLoopStarted` were 2.78, 3.17, 2.77, 2.69, and 2.70 s. After the accessibility build, the first launch was 3.69 s, then 3.17, 2.78, 2.71, and 2.76 s. On 30 Dec the game was missing from the phone and was reinstalled. The first launch was 4.67 s, then 2.67, 2.70, 2.66, and 2.70 s. After the combat build, four cold starts were 2.80, 2.75, 2.75, and 2.67 s. Samples over 3 s remain.
- [x] meminfo on CPH2375: TOTAL PSS 251062 KB after launch, under 350 MB. Graphics about 75 MB.
- [x] Combat frame times on CPH2375 from SurfaceFlinger while Brook Crab was visible: p50 16.64 ms and 16.50 ms, p90 20.59 ms and 19.12 ms. A few frames exceeded 33 ms. Cultivate idle p50 was 33.36 ms.
- [x] Installed debug APK is 99,025,925 bytes, under the 120 MB install budget. Duplicate jpg art and the style board are excluded from the Android export.

## Accessibility
- [x] Large text scales labels and buttons to 150%. New-life screens at 1080x1920 and 720x1280 stayed readable.
- [x] `python tools/contrast_check.py`: ink 14.90:1, ink soft 8.16:1, cinnabar 5.09:1, jade 5.09:1 on paper, ink 5.15:1 on the sampled combat wash.
- [x] Combat labels on the phone wash are ink and stayed readable after the contrast fix.
- [x] Reduced Motion and the Ink effects toggle hide grain, mist, drift, wipes, and stamps.
- [x] Screen reader names: buttons, labels, the name field, and the breath ring set `accessibility_name` from their visible text. `tests/test_access.gd` covers the initial name and a later text change. A CPH2375 `uiautomator` dump still showed 7 nodes and 0 names. TalkBack is installed, but adb cannot turn it on without WRITE_SECURE_SETTINGS.
- [ ] TalkBack on emulator `ninefold720` was enabled. The game window stayed in front, and the dump still showed no named controls. Godot 4.7.2 does not include the later Android AccessKit support, so a spoken pass is still open.

## Localization
- [x] Pseudo-locale: `tests/test_pseudo.gd` lengthens every string, and a 720x1280 new-life capture with accents and brackets kept the origin buttons and Begin this life visible.
- [x] Pseudo-locale at 720x1280 on Cultivate, Adventure, Cave, Sect, Dao, Settings, Bag, Training Grounds, and Brook Crab combat. Lengthened labels stayed inside their buttons. Adventure and Dao needed a scroll to reach the last actions, and those last actions stayed above the tab bar. Settings needed a scroll to reach Copy diagnostics, and Continue stayed pinned.
- [x] Simplified Chinese is not added.

## Robustness
- [x] `tests/test_robust.gd`: qi at 1e300 formats in scientific notation, and 40 corrupt saves load as null or a state.
- [ ] 30-minute monkey test on two screen sizes.
- [x] CPH2375 monkey, seed 16: 6000 events in 412 s, then 28000 events in 2005 s. Process 18268 stayed alive. No crash in the crash buffer.
- [ ] The 720x1280 emulator monkey has not finished. A first seed-16 run stopped after 72 s when the adb daemon restarted. The game process stayed alive, and the crash buffer was empty.
- [ ] Nearly full storage on a device. The phone was not filled. Save rename failure is covered by `tests/test_save.gd`, and the deviation is in docs/DECISIONS.md.

## Diagnostics
- [x] Settings can copy version, Godot version, seed, and the last 200 log lines.
- [x] `tools/logcat_ninefold.ps1` captured a filtered log on CPH2375. The boot log showed the Godot engine start and no script errors.
