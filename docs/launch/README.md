# Launch kit

Prepared 30 December 2026. The game ships free, offline, and without ads or purchases.

| File | Contents |
| --- | --- |
| [STORE_LISTING.md](STORE_LISTING.md) | Title options, descriptions, keywords, captions, graphics |
| [TRAILER_STORYBOARD.md](TRAILER_STORYBOARD.md) | 30-second trailer plan |
| [TEST_PLAN.md](TEST_PLAN.md) | Internal test, closed test, production access, staged rollout |
| [POST_LAUNCH.md](POST_LAUNCH.md) | Android vitals, update cadence, feedback channel |
| [CHANGELOG.md](CHANGELOG.md) | Public changelog |
| `assets/` | 8 screenshots, feature graphic, 512 px icon |

## Decide before uploading
- Final title. The graphics still use the working title.
- A public feedback form and support email. See [POST_LAUNCH.md](POST_LAUNCH.md).
- Fill in the developer name and email in `PRIVACY_POLICY.md` and publish it.
- Build the signed bundle by following `docs/RELEASE_CHECKLIST.md`.
- 42 enemy and boss portraits are still missing. The screenshots avoid them, but players will see them.

## Regenerate the graphics
```powershell
$raw = "$env:TEMP\ninefold_store"
New-Item -ItemType Directory -Force "$raw\appdata" | Out-Null
$keep = $env:APPDATA
$env:APPDATA = "$raw\appdata"   # keeps your own desktop save untouched
& $GodotExe --path . -s res://tools/capture_store.gd -- ($raw -replace '\\','/')
$env:APPDATA = $keep
python tools/make_store_assets.py $raw
```
`$GodotExe` comes from `scripts/env.ps1`. Empty `$raw\appdata` before each run. Edit `TITLE` and `SHOTS` in `tools/make_store_assets.py` to change the text.
