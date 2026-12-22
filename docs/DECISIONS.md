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
