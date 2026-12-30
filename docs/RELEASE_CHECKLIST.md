# Release checklist

Work through this for every build sent to Google Play. On Windows run `powershell -File scripts\<name>.ps1` wherever `scripts/<name>` appears.

## 1. Prepare
- [ ] `git status` is clean and `main` is pushed.
- [ ] Keep the previous release bundle for the upgrade test: `copy build\ninefold-release.aab build\previous.aab`.
- [ ] Bump the version: `scripts/bump_version patch` (or `minor`, `major`). The version code must be higher than any code ever uploaded.
- [ ] Add an entry to `docs/launch/CHANGELOG.md`.

## 2. Automated checks
- [ ] `scripts/test` is green.
- [ ] `scripts/lint` is clean.
- [ ] Balance contracts hold: `scripts/sim_balance --runs 500 --styles all --soft 2000`. Compare with `docs/BALANCE_TARGETS.md` and record changes in `docs/BALANCE_LOG.md`.
- [ ] If combat or tribulation changed: `scripts/sim_duel`, `scripts/sim_tribulation`, `scripts/sim_realm`.
- [ ] Commit the bump and push. The CI workflow passes.

## 3. Build
- [ ] `scripts/build_release` succeeds. For a major release, run it in a fresh `git clone`.
- [ ] `docs/RELEASE_EVIDENCE.md` shows every check passed, the expected version, `targetSdkVersion` 36 or Google's current minimum, and the upload fingerprint from `docs/SIGNING.md`.
- [ ] Size: the download size in the evidence is under 120 MB.

## 4. Devices
- [ ] Install with `scripts/install_release -Serial <id>` on at least two devices. One should be low-end (about 3 to 4 GB RAM).
- [ ] On each: start a life, fight a duel, face a tribulation, open every tab and Settings, press Back, go Home and return, lock and unlock.
- [ ] No debug buttons on Cultivate. Settings > Credits shows the attributions, and Copy diagnostics starts with the new version.
- [ ] Cold start under 3 s and memory under 350 MB (`adb shell dumpsys meminfo io.github.drrank1.ninefold`).
- [ ] Upgrade test: uninstall, run `scripts/install_release -Aab build\previous.aab`, play and note the realm, stage, and stones. Then run `scripts/install_release` over it. The same life must load.
- [ ] If the save format changed, a fixture of the old format is in `tests/fixtures/` and covered by `tests/test_save.gd`.

## 5. 30-minute monkey run
This overwrites the save on that device.
```powershell
adb push tools/monkey_guard.sh /data/local/tmp/monkey_guard.sh
adb shell sh /data/local/tmp/monkey_guard.sh io.github.drrank1.ninefold 16
adb shell cat /data/local/tmp/monkey_guard.txt
```
- [ ] The log ends with `GUARD_DONE`, the process id is unchanged, and there are no `FATAL`, `ANR in`, or `SCRIPT ERROR` lines.

## 6. Store
- [ ] `PRIVACY_POLICY.md` has a real developer name and email and is live at its public URL.
- [ ] `docs/DATA_SAFETY.md` and `docs/CONTENT_RATING.md` still match the build.
- [ ] Store listing, 8 screenshots, feature graphic, and icon in `docs/launch/` match the current game.
- [ ] The feedback link in `docs/launch/POST_LAUNCH.md` works.
- [ ] Release notes are under 500 characters.

## 7. Ship
- [ ] Commit `docs/RELEASE_EVIDENCE.md` and tag it: `git tag vX.Y.Z` and `git push origin vX.Y.Z`.
- [ ] Upload `build/ninefold-release.aab` to internal testing and follow `docs/launch/TEST_PLAN.md`.
- [ ] Archive the bundle outside the repo for the next upgrade test.
