# Decisions

## 2026-12-22: Engine and content defaults
- Godot 4.7.x (pinned 4.7.2), not 4.8, until the first 4.8 patch and addon confirmation.
- GDScript only. No C#.
- Compatibility renderer (OpenGL ES) for budget Android phones.
- All content and tuning live in JSON under `data/`.
- Simulation and UI stay split: `sim/` has no nodes; `ui/` sends Commands.
- GUT is the test framework. gdUnit4 is skipped because headless support is weaker for this pack.

## 2026-12-22: Android NDK
- Godot 4.7 docs list NDK 28.1.13356709. This machine already had 28.2.13676358, so the second NDK was not installed while free disk was tight. Default APK export does not compile native code.

## 2026-12-22: MCP server
- Use `godot-mcp-runtime@4.0.1` (exact pin). It can execute arbitrary GDScript with the user account and must only be pointed at this project.

## 2026-12-22: Design bible locks
- Ship as Ninefold Ascension. Keep the GitHub repo name Cultivator.
- Keep the brief place and sect names. Ban only names taken from existing novels or games.
- New lives get 3 free spirit-root rerolls.
- An element counts toward the spirit root when its weight is 20 or higher.
- Lifespan clock stays at about one in-game month per real minute of active play. Realm extensions keep a 30-hour Nascent Soul path survivable.

## 2026-12-22: Design bible resolutions
- Body Tempering ending and Qi Condensation reached are the same gate, under 15 minutes. First minor breakthrough stays under 3 minutes.
- Heavenly root: exactly one element at 90 or more, and that element is the only one at 20 or more. True / Mixed / Chaotic follow present-element counts 2 / 3 / 4-or-5.
- Spirit roots roll a tier first (4 / 18 / 38 / 40), then assign weights that match the tier. Uniform independent weights cannot hit those rates.
- Chosen reincarnation unlocks at Core Formation. Lifespan death before that uses Karmic Return so the game cannot soft-lock.
- Aging: active 1 month per real minute, idle 1 month per 4 real minutes, seclusion 1 month per 20 real seconds. Body Tempering active play ages at the idle rate.
- Starting lifespan 80 years. Realm adds: 40 / 80 / 120 / 200 / 300.
- Guard still cuts damage by 60%. Drain starts at 4% max qi per second.
- Parry succeeds on the impact tick or the 2 ticks before it.
- Dodge negates single-target hits only, 5-tick cooldown. Area attacks must be guarded or parried.
- Default offline uses meditation plus Wander at 42% efficiency. Seclusion is the stronger closed-door path, cap 8 hours, 24 after the Dao Tree node.
- Origins: Orphan gets Insight events; Sect Disciple starts with a basic technique and a sect contact; Merchant's Heir starts with stones and herbs; Fallen Noble starts stronger with worse karma events.
- Auto-battle casts from a priority list and may Guard. It never Parries or Dodges. Target efficiency 70%.
- Dao Tree has 40 nodes covering qi, offline cap, starts, origins, Harmony, seclusion, rerolls and combat assists.
- Art identity is ink-wash on warm paper, with color-plus-shape element coding and one style-lock paragraph.
