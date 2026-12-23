# QA Checklist

Prompt 16 is in progress. CPH2375 is connected. Some device rows now have evidence. The rest stay open.

## Layouts
- [x] 1080x1920 new-life capture: origin buttons and Begin this life are fully visible.
- [x] 720x1280 new-life capture: same controls stay readable.
- [x] Safe-area API is applied, and desktop windows taller than the monitor do not invent a bottom inset.
- [x] Desktop captures at 360x640, 412x915, 1080x2400, and 1200x1920 keep Begin this life and the origin buttons visible. These are window captures, not phone captures.
- [ ] The same sizes on a device or emulator, plus a foldable-width window.
- [x] Portrait-only is recorded in docs/DECISIONS.md. `project.godot` sets handheld orientation to portrait.
- [x] CPH2375 at 720x1612: Cultivate, Adventure, Cave, Sect, Dao, Settings, and combat stayed readable. The status bar and gesture inset did not cover the title or the tab bar.
- [x] Bag and Artifacts keep Close visible above the tab bar on CPH2375.

## Lifecycle
- [x] Save already writes on pause, focus-out, close, and back.
- [x] Back order is implemented: close the top sheet, then Cultivate, then confirm exit. `quit_on_go_back` is false. Covered by `tests/test_back_nav.gd`.
- [x] The same back order on CPH2375: Settings closed, Adventure returned to Cultivate, Cultivate asked before leaving, combat paused, and the combat result closed.
- [ ] Audio focus and call interruption on a phone.

## Performance and battery
- [x] Idle screens cap at 30 fps and combat at 60 fps. Idle screens also request low-processor mode.
- [ ] Cold start, gfxinfo, meminfo, and a 30-minute idle drain on a phone.
- [x] Cold start on CPH2375 debug build: activity displayed in 1296 ms, Godot main loop 6.4 s after process start. This misses the 3 s budget.
- [x] meminfo on CPH2375: TOTAL PSS 251062 KB after launch, under 350 MB. Graphics about 75 MB.
- [ ] Combat frame times on the phone. `dumpsys gfxinfo` reported 0 frames after a reset.
- [x] Installed debug APK is 99,021,684 bytes, under the 120 MB install budget. Duplicate jpg art and the style board are excluded from the Android export.

## Accessibility
- [x] Large text scales labels and buttons to 150%. New-life screens at 1080x1920 and 720x1280 stayed readable.
- [x] `python tools/contrast_check.py`: ink 14.90:1, ink soft 8.16:1, cinnabar 5.09:1, jade 5.09:1 on paper, ink 5.15:1 on the sampled combat wash.
- [x] Combat labels on the phone wash are ink and stayed readable after the contrast fix.
- [x] Reduced Motion and the Ink effects toggle hide grain, mist, drift, wipes, and stamps.
- [ ] Screen reader: Godot 4.7 includes AccessKit, but TalkBack has not been checked on a phone. Custom-drawn combat and breath controls may not expose names.

## Localization
- [x] Pseudo-locale: `tests/test_pseudo.gd` lengthens every string, and a 720x1280 new-life capture with accents and brackets kept the origin buttons and Begin this life visible.
- [ ] Pseudo-locale overflow on the other screens.
- [x] Simplified Chinese is not added.

## Robustness
- [x] `tests/test_robust.gd`: qi at 1e300 formats in scientific notation, and 40 corrupt saves load as null or a state.
- [ ] 30-minute monkey test on two screen sizes.
- [x] CPH2375 monkey, seed 16: 6000 events in 412 s, then 28000 events in 2005 s. Process 18268 stayed alive. No crash in the crash buffer. `wm size` is denied on this phone, and no emulator is installed, so the second size is still open.
- [ ] Nearly full storage on a device.

## Diagnostics
- [x] Settings can copy version, Godot version, seed, and the last 200 log lines.
- [x] `tools/logcat_ninefold.ps1` captured a filtered log on CPH2375. The boot log showed the Godot engine start and no script errors.
