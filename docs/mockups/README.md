# Mockups

Status: direction A approved on 2026-12-30.

## Home screen directions

| File | Direction |
| --- | --- |
| `home_a_ink_night.jpg` | A: ink-night, gold lacquer frames, jade glow. Matches the palette in `docs/DESIGN.md`. |
| `home_b_misty_dawn.jpg` | B: misty dawn, cinnabar and parchment accents. |
| `home_c_jade_palace.jpg` | C: celestial palace of white jade and gold. |
| `directions_overview.jpg` | All three side by side. |

These were composed in code from the existing paintings in `assets/bg/`, because image generation was failing. Text areas are blank on purpose. The cultivator, the chest, and the palace are placeholders for painted art.

## What must match
- Layout: top bar, Next Goal chip, scene in the upper half, cultivator center-left, chest at lower left, round gauge, one primary action, four round buttons, five tabs.
- Hierarchy: the cultivator, the gauge, and the primary action read first.
- Palette and frame shapes of the chosen direction. Choosing B or C means revising the tokens in `docs/DESIGN.md`.

## What may vary
- The exact scenery, the cultivator's art, and the icon drawings.

## Other screens in direction A

`tools/make_mockups.py` composed these from the same kit the game uses. They were built on without a separate approval round, because the direction was chosen and the request was to finish the whole pack. On every screen the exact art, the icon drawings, the number of rows, and the spacing under Large Text may vary.

| File | Must match closely |
| --- | --- |
| `title.jpg` | Brush glyph on a moon ringed by nine heavens, title below, gold primary action over two quieter buttons, version at the foot. |
| `breakthrough.jpg` | Cultivator inside a rune ring under lightning, cinnabar seal at upper right, realm name, stat panel, Continue at the bottom. |
| `combat.jpg` | Enemy bar on top, telegraph icon and ring around the foe, player bars and four pips, round tokens in rows of four, Guard centered between small round controls. |
| `adventure.jpg` | Region banner, winding route of round nodes with the suggested one lit, gold Explore, four round shortcuts. |
| `bag.jpg` | Four equipped slots, filter chips, five-column grid, item sheet with art, delta chips, and a gold action. |
| `cave.jpg` | Five buildings on the mountainside, a progress ring on one, queue strip, gold action. |
| `dao.jpg` | Insight chip, constellation with lit owned paths, round shortcuts, sheet with cost and Inscribe. |
| `codex.jpg` | Category chips, grid of found entries and dim silhouettes, gold claim. |
| `rankings.jpg` | Podium for the top three, ladder rows, the player's row framed in gold. |
