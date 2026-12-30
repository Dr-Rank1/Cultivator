# Status

## Phase
Prompt 17 is complete: a signed release AAB builds from a clean clone and runs on the phone. Prompt 18's launch kit is in `docs/launch/`, and monetization was skipped. Prompt 16 is complete except the 30-minute battery measurement. Prompt 15 is still open: 42 portraits remain, and the phone look needs approval.

## What changed
- `scripts/build_release` builds and verifies a signed AAB for `io.github.drrank1.ninefold`, targeting API 36. Results are in `docs/RELEASE_EVIDENCE.md`.
- `scripts/bump_version` raises the version and version code. `scripts/install_release` installs through bundletool.
- The upload key is outside the repo. Backup steps are in `docs/SIGNING.md`.
- Debug tools moved to `debug/` and are left out of release builds.
- Credits and license texts now ship in exported builds.
- `PRIVACY_POLICY.md`, `docs/DATA_SAFETY.md`, `docs/CONTENT_RATING.md`, and `docs/RELEASE_CHECKLIST.md` are written.
- `.github/workflows/ci.yml` runs tests and lint on every push and builds the AAB on `v*` tags.

## Next 3 tasks
1. Back up the upload key (`docs/SIGNING.md`), then fill in the developer name, support email, and feedback link.
2. Finish the remaining 42 enemy and boss portraits when image generation works, then get a phone look approval.
3. Measure 30 minutes of idle battery drain with the cable unplugged, and give the build to 3 to 5 friends.

## Known issues
- Image generation is failing, so later-region enemies and bosses still show the mist fox portrait.
- Lossless textures use 66 MB of the 99 MB APK. The remaining portraits need lossy import or smaller sizes to stay under 120 MB.
- Debug cold starts take 2.6 to 3.0 s. The release build takes about 1.75 s.
- Godot 4.7.2 cannot expose controls to TalkBack.
- `dumpsys gfxinfo` reported no frames after a reset on this Oppo. SurfaceFlinger frame times are the combat evidence.
- Cave and sect banners are darker and more photographic than the mountain wash behind them.
- Buttons, tabs, and bars still use flat ink fills. Only panels use the brush 9-slice.
- The Dao Tree is a two-column list of nodes with terse names such as "Off 1".
- The launch kit and `PRIVACY_POLICY.md` need a real feedback link, developer name, and support email.
- The upload key has not been backed up yet, and the CI signing secrets are not set, so the CI tag job is untested.
- The release build was run on one phone. The 30-minute monkey run was done on the debug build only.
- The credits view shows raw Markdown.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot is clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
- A killed Secret Realm fight resumes the same floor and saved HP ratio. The duel itself restarts from the opening telegraph.
- At 720x1280, Settings still needs a scroll to reach Copy save. Continue stays pinned at the bottom.
- The balance bot forces a mixed spirit root when three rerolls miss, matching the BALANCE_TARGETS default profile.
- The combat tick budget test can miss 1.0 s when the PC is busy, for example while the emulator runs.
