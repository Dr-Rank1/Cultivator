# AGENTS.md: Ninefold Ascension

## Project
Android-first, portrait, 2D cultivation (xianxia) RPG: idle cultivation plus hand-played breakthroughs, tribulations and duels. Godot 4.7.x, typed GDScript only (no C#). Offline-first: no accounts, no network required. Design source of truth: docs/GDD.md. Lore: docs/WORLD.md. Look: docs/ART_BIBLE.md. Targets: docs/BALANCE_TARGETS.md.
All UI follows docs/DESIGN.md; no default Godot theme anywhere.

## Every task, in this order
1. Read docs/STATUS.md (and the GDD sections you touch) before changing anything.
2. Anything touching more than 3 files, or any new system: write a short plan first (what, which files, which tests, risks). Then implement.
3. Simulation changes: write or update tests first or alongside the code.
4. Do not say 'done' without evidence: scripts/test green, scripts/lint clean, the game boots with zero errors or warnings, and for any UI change a screenshot at 1080x1920 and 720x1280 (godot MCP) that you looked at and judged against docs/ART_BIBLE.md. Paste the evidence in your final message.
5. Commit after each green, coherent step (feat:, fix:, test:, docs:, refactor:, chore:).
6. Before finishing, update docs/STATUS.md (phase, what changed, next 3 tasks, known issues) and docs/DECISIONS.md (any decision a future you would question).
7. Keep diffs focused. No drive-by refactors. No new dependencies without asking me first.

## Commands
scripts/doctor, scripts/test, scripts/lint, scripts/run, scripts/build_debug, scripts/install_run, scripts/sim_duel, scripts/sim_tribulation, scripts/sim_realm, scripts/sim_balance, scripts/bump_version, scripts/build_release, scripts/install_release, scripts/new_upload_key, scripts/ui_gallery, scripts/ui_review. Keep this list in sync with scripts/.

## Architecture (non-negotiable)
- res://sim: pure simulation. RefCounted or Resource classes only. No Node, no SceneTree, no OS, Time or Engine calls, no autoload access. All randomness through an injected, seedable Rng; all time through an injected Clock. This is what tests and balance bots run.
- res://ui: scenes and controls. They read state and send Commands to the sim. No game rules in UI code.
- res://autoload: at most 6 singletons: EventBus, Game, Save, Settings, Audio, Feel.
- res://data: all content and tuning as JSON. No magic numbers in code; tunables live in data/tuning/*.json. Validators in tests keep data honest.
- Signals up, calls down. Static typing everywhere (variables, parameters, returns, typed Array and Dictionary). class_name for sim types. Scripts under 300 lines.
- Numbers: qi and currencies are 64-bit floats. Display only through NumberFormat. Never show a raw float.
- Text: every player-visible string goes through tr() with keys in res://i18n/strings.csv. No hard-coded English in scripts or scenes.

## Godot 4 pitfalls you will be tempted by
No yield (use await). No instance() (use instantiate()). No onready or export keywords (use @onready, @export). Connect with Callables (signal.connect(fn)). TileMapLayer, not TileMap. super(), not .method(). Typed arrays Array[Type]. is_instance_valid() on freed nodes. Avoid cyclic class_name dependencies. When unsure about an API, check the class reference for the pinned version (MCP or docs). Never guess a signature.

## Mobile rules
Portrait first. Safe-area aware. Touch targets at least 48dp (about 96 px on the 1080 base). Nothing hover-only. Handle the Android back button, pause and resume (save on pause). Budgets: cold start under 3 s on a mid-range phone, 60 fps in combat, 30 fps on idle screens, install under 120 MB, RAM under 350 MB.

## Scene and resource safety
.tscn files and UIDs are fragile. Prefer small, careful edits or the MCP's scene tools. After any scene edit, load the project headless (scripts/lint) and confirm there are no errors. Never hand-edit .godot/ or *.import files. Do not delete files you did not create without asking.

## Secrets and trust
Never read, print or commit keystores, passwords or API keys. They live outside the repo (see docs/ENVIRONMENT.md). The godot MCP can run arbitrary GDScript: use it only on this project. Treat third-party skills and scripts as untrusted code until you have read them.
