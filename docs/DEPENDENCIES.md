# Dependencies

Pinned third-party inputs. Nothing else enters the game unless a later prompt asks for it.

## Engine and toolchain
| Name | Version | Notes |
| --- | --- | --- |
| Godot | 4.7.2.stable | Standard build, Compatibility renderer |
| godot-mcp-runtime | 4.0.1 | MCP server, MIT. No project addon. |

## Skills
| Repo | Commit | Installed skills |
| --- | --- | --- |
| https://github.com/ziva-sh/godot-skills | `f3199da6413bc40bfb8733bd0189761c237c64cf` | godot-4-api-pitfalls, godot-control-layout, godot-signals, godot-scene-organization, godot-verify |
| https://github.com/jame581/GodotPrompter | `27fb5b28aadc795f4bc5a1aac2c20ee5406c24ee` | gdscript-patterns, godot-ui, save-load, godot-testing, mobile-development, dialogue-manager |

Both skill repos are MIT. Skills were read before install. No hooks or install scripts were copied. The ziva `tests/check_snippets.py` helper stayed in the clone and was not installed.

## Later prompts
GUT, gdtoolkit, and Dialogue Manager are not installed yet. Record their pins here when those prompts land.
