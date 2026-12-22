# Dependencies

Pinned third-party inputs. Nothing else enters the game unless a later prompt asks for it.

## Engine and toolchain
| Name | Version | Notes |
| --- | --- | --- |
| Godot | 4.7.2.stable | Standard build, Compatibility renderer |
| godot-mcp-runtime | 4.0.1 | MCP server, MIT. No project addon. |
| GUT | 9.7.1 | Vendored in `addons/gut`. MIT. Matches Godot 4.7.x. |
| gdtoolkit | 4.8.0 | gdformat and gdlint. MIT. Installed with pip for this user. |

## Skills
| Repo | Commit | Installed skills |
| --- | --- | --- |
| https://github.com/ziva-sh/godot-skills | `f3199da6413bc40bfb8733bd0189761c237c64cf` | godot-4-api-pitfalls, godot-control-layout, godot-signals, godot-scene-organization, godot-verify |
| https://github.com/jame581/GodotPrompter | `27fb5b28aadc795f4bc5a1aac2c20ee5406c24ee` | gdscript-patterns, godot-ui, save-load, godot-testing, mobile-development, dialogue-manager |

Both skill repos are MIT. Skills were read before install. No hooks or install scripts were copied. The ziva `tests/check_snippets.py` helper stayed in the clone and was not installed.

## Runtime addons
| Name | Version | Notes |
| --- | --- | --- |
| Dialogue Manager | 4.2.0 | Vendored in `addons/dialogue_manager`. MIT. Release notes say Godot 4.7. v4.3.0 targets 4.8 and was skipped. Plugin enabled for import. No seventh autoload. |
