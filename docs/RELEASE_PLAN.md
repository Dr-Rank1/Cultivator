# Prompt 17 plan: release engineering

Status: approved on 30 December 2026 with package id `io.github.drrank1.ninefold`, and implemented. Results are in `docs/RELEASE_EVIDENCE.md`.

## What was checked on 30 December 2026
- The debug APK already reports `targetSdkVersion:'36'`, `minSdkVersion:'24'`, arm64-v8a only, and one permission, `VIBRATE`.
- Godot 4.7.2's Gradle template defaults to target and compile SDK 36 with Android Gradle Plugin 8.6.1. No engine upgrade is needed.
- `libgodot_android.so` and `libc++_shared.so` in the release template have 16 KB (2**14) LOAD alignment. `zipalign -c -P 16 4` passes on the debug APK. Google blocks non-compliant updates from 1 February 2027.
- `barichello/godot-ci:4.7.2` exists on Docker Hub.
- The package id `com.example.ninefold` is a placeholder. Google Play rejects `com.example` ids, and the id cannot change after the first upload.

## Decisions (all approved)
1. Package id. Proposed: `io.github.drrank1.ninefold`.
2. Approval to download bundletool (Google's official jar) and the Gradle dependencies the template needs.
3. Approval to create the upload keystore in `C:\Users\Ian\tools\godot\keystores\`.

## Steps
1. **Versioning.** Add `application/config/version` to `project.godot` and read it in `Game`. `scripts/bump_version major|minor|patch` raises `version/code` by one in every preset and updates the name.
2. **Gradle AAB preset.** Add an "Android Release" preset: Gradle on, export format AAB, `target_sdk` 36, arm64-v8a. Keep the existing debug preset so phone testing is unchanged. Ignore `android/` in git.
3. **One command.** `scripts/build_release` checks the toolchain, installs the Android build template if missing, exports, and verifies the bundle.
4. **Signing.** Generate an RSA 4096 upload key outside the repo. The password is random, stored in a file beside the keystore that only this Windows user can read, and never printed. Builds read `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER`, and `_PASSWORD`. Backup steps go in `docs/SIGNING.md`.
5. **Proofs.** `tools/verify_release` records version, target SDK, permissions, ABIs, ELF alignment, bundle page alignment, zipalign, and signature in `docs/RELEASE_EVIDENCE.md`.
6. **Debug stripping.** Move `debug_jump.gd`, `combat_debug.gd`, and the debug buttons into `debug/`, loaded only if present. The release preset excludes `debug/*`, `tools/*`, `tests/*`, `docs/*`, and `.mcp/*`.
7. **Policy.** `PRIVACY_POLICY.md`, `docs/DATA_SAFETY.md`, `docs/CONTENT_RATING.md`.
8. **CI.** `.github/workflows/ci.yml` runs tests and lint on pushes. On `v*` tags it builds the AAB in the pinned container. The repo is public, so signing secrets sit in a protected environment and the signed bundle is not published as a public artifact.
9. **Checklist and device run.** `docs/RELEASE_CHECKLIST.md`. Build from a clean clone, install through bundletool on CPH2375, play, and test an upgrade install.

## Tests
- `tests/test_release.gd`: the release preset excludes debug, tools, tests, and `.mcp`; targets 36; enables only VIBRATE; holds no keystore fields; versions match.
- A check that no shipped script references `debug/` directly.
- `verify_release` fails the build if a debug script is inside the bundle.

## Risks
- C: has about 7 GB free. Gradle caches and build-tools 36.1.0 go on D:.
- The release build installs beside the debug build with an empty save.
- The 1.0 s combat timing test and the 20 s suite limit can fail on a slow CI runner. CI may need its own allowance.
- GitHub secrets for the tag build have to be added by the repo owner.
- `autoload/game.gd` and `ui/combat_screen.gd` are near 300 lines. Moving debug code out frees room.
