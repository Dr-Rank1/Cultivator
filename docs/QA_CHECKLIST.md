# QA Checklist

Prompt 16 is in progress. Device rows stay open until the phone is connected.

## Layouts
- [x] 1080x1920 new-life capture: origin buttons and Begin this life are fully visible.
- [x] 720x1280 new-life capture: same controls stay readable.
- [x] Safe-area API is applied, and desktop windows taller than the monitor do not invent a bottom inset.
- [x] Desktop captures at 360x640, 412x915, 1080x2400, and 1200x1920 keep Begin this life and the origin buttons visible. These are window captures, not phone captures.
- [ ] The same sizes on a device or emulator, plus a foldable-width window.
- [x] Portrait-only is recorded in docs/DECISIONS.md. `project.godot` sets handheld orientation to portrait.

## Lifecycle
- [x] Save already writes on pause, focus-out, close, and back.
- [ ] Back-button order on device: sheet, then previous tab, then confirm exit.
- [ ] Audio focus and call interruption on a phone.

## Performance and battery
- [x] Idle screens cap at 30 fps and combat at 60 fps. Idle screens also request low-processor mode.
- [ ] Cold start, gfxinfo, meminfo, and a 30-minute idle drain on a phone.
- [x] Asset folder is about 47 MB, under the 120 MB install budget.

## Accessibility
- [x] Large text scales labels and buttons to 150%. New-life screens at 1080x1920 and 720x1280 stayed readable.
- [x] `python tools/contrast_check.py`: ink 14.90:1, ink soft 8.16:1, cinnabar 5.09:1, jade 5.09:1 on paper.
- [x] Reduced Motion and the Ink effects toggle hide grain, mist, drift, wipes, and stamps.
- [ ] Screen reader: not verified on this Godot build.

## Localization
- [ ] Pseudo-locale overflow pass.
- [x] Simplified Chinese is not added.

## Robustness
- [x] `tests/test_robust.gd`: qi at 1e300 formats in scientific notation, and 40 corrupt saves load as null or a state.
- [ ] 30-minute monkey test on two screen sizes.
- [ ] Nearly full storage on a device.

## Diagnostics
- [x] Settings can copy version, Godot version, seed, and the last 200 log lines.
- [ ] Filtered logcat script on a connected phone.
