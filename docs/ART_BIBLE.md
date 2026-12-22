# Art Bible

Ink-wash identity for Ninefold Ascension. Compatibility renderer. Portrait 1080x1920 base.

## Palette

| Role | Hex | Use |
| --- | --- | --- |
| Paper | `#F3EDE2` | Main background, panels |
| Paper shadow | `#E4D8C4` | Recessed areas, disabled fills |
| Ink | `#1C1A17` | Primary text, outlines, silhouettes |
| Ink soft | `#4A453C` | Secondary text |
| Mist | `#C9D0C8` | Fog, inactive chrome |
| Cinnabar | `#B23A2F` | Danger, breakthrough, seals |
| Jade | `#3F7A62` | Success, healing, safe states |
| Gold leaf | `#C4A15A` | Rare rewards, Heaven rarity |
| Night wash | `#243038` | Combat backdrop, tribulation sky |

Do not introduce neon, plastic gradients, or pure `#000000` fills.

## Typography

- Display: a brush-leaning serif or handwritten face with an open license. Record the font and license in `CREDITS.md` when chosen.
- UI: a readable humanist sans with an open license. Body text never uses the display face.
- Numbers: tabular figures through NumberFormat.
- Minimum body size on the 1080 base: 32 px. Touch labels: 36 px.

## UI shape language

- Panels: soft paper rectangles, 16-24 px corner radius, 2 px ink stroke at 40% opacity.
- Buttons: filled ink or cinnabar, minimum 96 px tall on the 1080 base.
- Seals: square cinnabar stamps for confirms, ranks and rare items.
- Progress: horizontal qi bars with a dry-brush fill, never a glossy capsule.
- Safe area: every full-screen Control respects the device inset.

## Effect language

- Ink: blooms, dry-brush slashes, splatters on hit.
- Seals: brief square stamps on breakthrough and loot.
- Mist: region atmosphere, never a full-screen blur that hides telegraphs.
- Brush: UI transitions wipe with a single stroke, 120-180 ms.

Compatibility-safe: particles, simple shaders, no Mobile-only effects required.

## Icon style

Flat ink icons on paper. One object per icon. 2 px stroke. No photoreal items. Element badges always pair color with a shape.

## Colorblind-safe element coding

Every element uses color and shape. Never color alone.

| Element | Color | Shape |
| --- | --- | --- |
| Wood | `#3D7A4A` | Leaf / upward chevron |
| Fire | `#C4452D` | Flame / triangle |
| Earth | `#B08948` | Square / mountain block |
| Metal | `#C0C6CE` with ink stroke | Diamond |
| Water | `#3A6F8F` | Wave / circle |

Damage numbers use the element color and a small shape pip.

## Do
- Keep telegraphs readable at 720x1280.
- Leave empty paper around important numbers.
- Use silhouettes for enemies before painted portraits exist.
- Keep combat at 60 fps and idle screens at 30 fps.

## Don't
- Don't hide combat information the sim uses.
- Don't use hover-only affordances.
- Don't put essential text over busy ink washes.
- Don't use copyrighted xianxia key art, logos or character designs.
- Don't animate every idle pixel; spend motion on breakthroughs, hits and tribulation.

## Style lock

Prefix every image-generation request with this exact text:

```
Ink-wash xianxia illustration on warm paper, limited palette of ink black, paper beige, cinnabar red, jade green and muted gold. Dry-brush edges, mist, seal stamps, no neon, no photorealism, no western fantasy armor, no modern clothing, no text, no watermark, no logo. Portrait-friendly composition, readable silhouette, original character design.
```
