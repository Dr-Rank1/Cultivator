# Design: Ninefold Ascension

Status: approved 2026-12-30, with direction A (ink night, gold lacquer, jade glow). This is the visual source of truth for all UI. `ART_BIBLE.md` still covers illustration and the style lock. Where its palette, type sizes, or transition timing differ, this file wins. All sizes are pixels on the 1080x1920 base.

## 1. The look

Ninefold Ascension is played at night on a mountain. The interface rests on a deep ink-night base, and its chrome glows softly in jade for qi, gold for rewards and the one action that matters, and cinnabar for danger, seals, and breakthroughs. Behind it, layered ink-wash peaks drift through mist, and a lone cultivator sits small against them. Parchment appears only inside scroll panels, where a story, a mandate, or a newly learned technique is read. The mood follows `WORLD.md`: serious, wistful, a little wry. Light is earned, so the brightest thing on any screen is the thing worth touching next.

## 2. References and lessons

`docs/reference/` was empty. The Game UI Database prohibits any use of its content for AI asset generation, and this spec feeds generated mockups, so no screens were taken from it. Lessons 1 to 9 come from the genre survey in the prompt pack. Lessons 10 to 15 come from reviewing our own build.

1. AFK Arena keeps two focal points on home: a reward chest and one start button. Resources sit on top and side entries hug the edges.
2. AFK Journey removed screen-hopping. Detail belongs in a sheet over the current screen.
3. Grand Cultivation sets the bar with hand-painted scenery. Painted art must carry our home screen too.
4. Idle Cultivation shares our loop, so common tasks should take one or two taps.
5. Eternal Cultivation shows how density buries an idle game. Leave out what an offline game does not need.
6. Tale of Immortal and Amazing Cultivation Simulator pair encounters with illustrations and a distinct voice. Ours get a portrait and short choices.
7. Ink-wash systems use a few tones of ink, one seal red, and generous empty space.
8. Ink transitions should bloom or wipe like a brush stroke, and a cinnabar seal makes a strong mark of confirmation.
9. Pure ink-on-paper UI loses contrast on phones, so chrome needs light against dark.
10. Our current build stacks identical full-width bars. Shape and size must separate actions from lists.
11. Our current bag lists items as text although icons exist in `assets/icons/`. Every row and slot gets one.
12. Our current map is a list of names. A map should show place, route, and what waits there.
13. Our current loot appears as plain text. Rewards should travel to where they are kept.
14. Our current home screen stacks seven equal buttons and has no cultivator. One action leads, and the cultivator is the focus.
15. Our current tabs look open even when sealed, and locked map nodes only fade. Locked things show a lock and say how to open them.

## 3. Tokens

### Color

| Token | Hex | Use | Contrast on ink-night / ink-mist |
| --- | --- | --- | --- |
| `ink-night` | `#0F1514` | Base background | n/a |
| `ink-mist` | `#1A2423` | Panels, sheets, bars | n/a |
| `ink-slate` | `#2A3836` | Borders, dividers, tracks, pressed fills | n/a |
| `paper` | `#E9E0C9` | Scroll panels only | n/a |
| `text-light` | `#F2EBD9` | Text on dark | 15.5 / 13.4 |
| `text-muted` | `#B5B0A0` | Secondary text on dark | 8.5 / 7.3 |
| `text-dark` | `#2B2620` | Text on paper and gold | 11.4 on paper, 8.4 on gold |
| `text-dark-muted` | `#5E5548` | Secondary text on paper | 5.6 on paper |
| `gold` | `#E6BD5A` | Primary action, rewards | 10.4 / 8.9 |
| `gold-deep` | `#B88A2E` | Pressed gold, gold shadows | 5.9 / 5.1 |
| `jade` | `#4FB69A` | Qi, positive states | 7.5 / 6.4 |
| `jade-deep` | `#2D7A68` | Pressed jade, jade fills | 3.6 / 3.1 |
| `jade-ink` | `#25685A` | Positive text on paper | 5.0 on paper |
| `azure` | `#4A8BC4` | Information icons and fills | 5.1 / 4.4 |
| `azure-text` | `#7FB0DC` | Information text | 8.0 / 6.9 |
| `cinnabar` | `#C8402F` | Danger, seals, breakthrough: large text, icons, fills | 3.7 / 3.2 |
| `cinnabar-deep` | `#8E2418` | Danger button fill, danger text on paper | 7.3 with text-light, 6.6 on paper |
| `cinnabar-text` | `#E8786A` | Danger text on dark | 6.4 / 5.5 |

No default changed. Five tokens were added because body text needs 4.5:1: `text-muted` and `text-dark-muted` for hierarchy, `azure-text` and `cinnabar-text` because azure and cinnabar fall short on ink-mist, and `jade-ink` because jade-deep is only 3.9:1 on paper.

Pairing limits: danger buttons use `cinnabar-deep`, since light text on `cinnabar` is only 4.2:1. Text on jade is `ink-night` (7.5:1). `cinnabar-text` stays off `ink-slate` (4.3:1). Text over scenery sits on an `ink-night` scrim of at least 90%, which keeps every light text token above 4.5:1 even over white.

### Type

| Role | Face | Size | Use |
| --- | --- | --- | --- |
| Ceremony | Cormorant Garamond SemiBold | 88 | Realm names in ceremonies |
| Title | Cormorant Garamond SemiBold | 56 | Screen titles |
| Heading | Cormorant Garamond SemiBold | 44 | Sheet and section headings |
| Action | Source Sans 3 | 36 | Primary and secondary buttons |
| Body | Source Sans 3 | 32 | Running text, row titles |
| Caption | Source Sans 3 | 26 | Chips, counts, tab labels. Nothing is smaller. |

Both faces are already in the repo under the SIL Open Font License, which is why Cormorant Garamond stands in for Cinzel. Numbers use tabular figures through `NumberFormat`. A brush face such as Ma Shan Zheng may draw large decorative Chinese glyphs only, once its license is recorded in `CREDITS.md`. Large Text scales every size by 1.5, and layouts wrap to fit.

### Space, shape, depth

- Spacing: 8, 16, 24, 32, 48, 64. Screen margin 32. Gap between controls 16. Panel padding 24.
- Touch targets are at least 96x96. Primary buttons are 128 tall.
- Radii: 8 for small marks, 16 for slots and rows, 24 for panels and buttons, 32 for sheet tops, full for chips and round buttons.
- Borders: 2 for quiet edges, 4 for selection.
- Shadows use `ink-night` at 60%: level 1 is 8 blur and 4 down (chips, rows), level 2 is 24 and 8 (panels, sheets), level 3 is 48 and 16 (ceremonies).
- Glow: level 1 is 12 blur at 30% (ready), level 2 is 24 at 45% (primary, claimable), level 3 is 48 at 60% (rare reveal).
- Sheets dim the scene behind them with `ink-night` at 60%.

### Rarity

Rarity color appears only on frames and glows. The frame shape alone identifies the tier.

| Tier | Color | Frame | Glow | Sound |
| --- | --- | --- | --- | --- |
| Mortal | `#A89F8D` | Plain thin border | None | Soft tap |
| Spirit | `#4FB69A` | Single jade ring | Slow pulse, level 1 | Chime |
| Earth | `#4A8BC4` | Double border with corner studs | Steady, level 2 | Bell |
| Heaven | `#A66BD6` | Ornate corners, rising motes | Strong, level 3 | Resonant gong |
| Immortal | `#E6BD5A` | Full gold frame with moving shimmer | Prismatic, level 3 | Gong and rising tone |

Artifacts use their own rarity. Techniques map by realm: Body Tempering Mortal, Qi Condensation Spirit, Foundation Earth, Core Formation and Nascent Soul Heaven. Items map by kind: herbs, ore, and materials Mortal; pills, talismans, and incense Spirit; cores and gate pills Earth; Secret Realm materials Heaven. Immortal is reserved for future content. Relics have no tier in the data, so they all use the Spirit frame.

### Elements

Element color appears only on glyphs and effects. Every glyph has its own silhouette and a 2 px `ink-night` outline on light ground.

| Element | Color | Glyph |
| --- | --- | --- |
| Wood | `#69B957` | Leaf |
| Fire | `#E4572E` | Flame |
| Earth | `#C9A24B` | Mountain |
| Metal | `#C9D3DB` | Blade |
| Water | `#3F8FD8` | Droplet |

## 4. Components

Shared state rules apply unless a component says otherwise. Pressed: scale 0.94 and a deeper fill. Disabled: 45% opacity, no glow, and a tap explains why. Locked: lock icon, desaturated, and a tap names the unlock. Selected: 4 px gold border plus a check or seal. Claimable: red dot and gold glow. New: a small jade diamond with the word New. A red dot never means New. A state that cannot apply to a component, such as a locked toast, is left out.

| Component | Default | States and notes |
| --- | --- | --- |
| Primary button `ButtonPrimary` | Gold fill, `text-dark`, 128 tall, glow 2 | Pressed `gold-deep`. Disabled slate fill with a reason chip. Locked shows the requirement. Claimable pulses. One per screen. |
| Secondary button `ButtonSecondary` | `ink-mist` fill, slate border, `text-light`, 96 tall | Pressed slate. Selected gold border. Claimable adds a red dot. New adds the diamond. |
| Danger button `ButtonDanger` | `cinnabar-deep` fill, `text-light` | Destructive actions only, always confirmed in a sheet. |
| Icon button `ButtonIcon` | 112 round, `ink-mist`, caption below | Pressed slate. Selected gold ring. Locked lock overlay. Claimable dot. New diamond. |
| Chip `Chip` | Pill, 56 tall (96 hit area if tappable), icon and value | Currency chips count up and pulse on arrival. Filter chips fill jade with `ink-night` text when selected. Delta chips pair an arrow with color. |
| Badge `Badge`, `RedDot` | 24 cinnabar dot, or a 40 `cinnabar-deep` pill with a count | Derived only from sim state. Clears on claim. Counts stop at 9+. |
| Bar `BarQi`, `BarHP` | 32 tall, slate track, jade or cinnabar fill, value beside it | HP keeps a pale damage trail. Qi shimmers and pulses above 90%. Shields overlay in pale azure. |
| Tab bar `TabBarGame`, `TabButton` | 160 tall, five tabs with icon and caption | Selected is gold with a seal mark. Locked shows a lock. Claimable shows a dot. |
| Panel `PanelLacquer` | `ink-mist`, slate border, gold corner marks on hero panels | Selected gold border. Locked dimmed with a lock. |
| Scroll panel `PanelScroll` | `paper` with rolled ends, `text-dark` | Story, mandates, technique reveals. |
| Bottom sheet `SheetPanel` | `ink-mist`, 32 top radius, grab handle, at most 80% height | Drag down, tap outside, or Back closes. Actions stay pinned at the bottom. |
| Toast `ToastCard` | Ink scroll strip with icon and one line | At most two visible, 2.5 s each, never over the primary action. Error toasts carry a cinnabar edge. |
| Slot `Slot_Mortal` to `Slot_Immortal` | 160 square, rarity frame, icon, count bottom right | Selected check. Locked lock. Claimable dot. New diamond. Empty slots are faint outlines. |
| List row `RowCard` | 144 tall: icon, title and one line, reward, action | Claimable action is gold. Done rows dim with a seal. Locked rows show the requirement. |
| Crest `Crest` | Framed painting at the top of a list or sheet, with art in turning runes or a progress ring beside a few lines | The painting is dimmed behind text. Motion stops on Low quality and under Reduced Motion. |
| Tooltip `Tooltip` | Small `ink-slate` card, at most two lines | Opens on tap or long press, closes on the next tap. Never the only place for essential facts. |

## 5. Motion

Under Reduced Motion every row becomes a 120 ms fade, loops stop, and sounds stay. Haptics follow their own setting. Controls animate through `offset_transform_*` so layout holds still.

| Interaction | Motion | Time | Easing |
| --- | --- | --- | --- |
| Press | Scale to 0.94 and back | 90 ms down, 160 ms up | Quad out, back out |
| Deny | Three short sideways shakes, 8 px | 240 ms | Sine |
| Sheet or panel in | Slide 24 px and fade | 240 ms | Expo out |
| Sheet out | Slide down and fade | 160 ms | Quad in |
| Screen change | Ink-brush wipe | 300 to 400 ms, skippable | Cubic in-out |
| Currency change | Count up | 600 ms | Cubic out |
| Claim | Items arc to the top bar, chip pulses to 1.15 | 700 ms | Sine in-out |
| Primary ready | Soft gold pulse | 1.6 s loop | Sine in-out |
| Bar change | Fill eases, damage trail follows 300 ms later | 250 ms | Cubic out |
| Toast | Slide 16 px and fade | 200 ms in and out | Expo out |
| Rare reveal | Scale in from 0.6 with glow bloom | 600 to 1200 ms by tier | Back out |
| Ceremony | Anticipation, impact, reveal, reward, settle | 300-600, 80-150, 400-800 ms | One tap skips to reward |
| Hit stop | Freeze on heavy hits | 60 to 100 ms | None |
| Breathing | Cultivator scales 1.5% | 4 s loop | Sine in-out |

## 6. Sound and haptics

| Interaction | Cue | Haptic |
| --- | --- | --- |
| Tap | `tap`, wooden tick | 10 ms |
| Back | `back`, lower tick | 10 ms |
| Toggle | `toggle`, two-note click | 10 ms |
| Sheet open / close | `sheet_open`, `sheet_close`, paper slide | None |
| Claim | `claim`, jade chime | 25 ms |
| Deny | `deny`, muted knock | Two 10 ms pulses |
| Count up | `tick`, every few steps | None |
| Minor breakthrough | `level_up`, rising strings | 25 ms |
| Rare reveal | `rare_reveal`, voiced per the rarity table | 40 ms |
| Breakthrough impact | `breakthrough_hit` | 40 ms, 60 ms gap, 80 ms |
| Tribulation | `tribulation_gong` | 40 ms |
| Combat hit, guard, parry | Existing `hit`, `guard`, `parry` | 24 ms, 10 ms, 55 ms |

## 7. Hero screens

Every screen except Title, ceremonies, and Combat shares a fixed top bar (seal avatar, realm badge, lifespan incense, currency chips), a Next Goal chip beneath it, and a fixed tab bar: Cultivate, Adventure, Cave, Sect, Dao. The avatar opens the profile and Settings. The Bag opens from the top bar.

### Title
- Focal point: the brush-calligraphy logo over a sea of clouds and nine faint heavens.
- Primary action: Continue, or Begin when no life exists.
- Hierarchy: logo, primary action, New Life, Settings, version.
- States: no save hides Continue. New Life over a save asks for confirmation. A save restored from backup shows a notice.
- Ambient: drifting cloud layers, a slow crane crossing.

### Cultivate (home)
- Focal point: the cultivator seated center-left on a rock ledge, framed by a pine and by peaks, with a huge faded realm glyph in the sky.
- Primary action: Meditate, which starts Breath Sync and becomes Break Through when qi is full.
- Hierarchy: top bar and Next Goal; the scene in the upper half; a round dantian gauge with qi and rate; the primary action; four round buttons (Seclusion, Pills, Techniques, Wander); the offline chest at lower left. Pills leads on to Alchemy, and Techniques leads on to Training Grounds.
- States: an empty chest rests closed. Locked buttons name their realm. A missing gate pill adds a reason chip that leads to the pill. Injury shows a cinnabar chip that opens healing. When qi is full the whole scene brightens.
- Ambient: parallax mist, breathing, qi motes spiraling inward, root-colored aura.

### Breakthrough ceremony
- Focal point: the cultivator inside a spinning ring of runes.
- Primary action: Continue, shown at the reward beat. A tap earlier skips there.
- Hierarchy: new realm name, stat gains counting up, what unlocked, Continue.
- States: a minor breakthrough is a two-second version over the home scene. Wounded and failed outcomes use muted ink and name the Tribulation Insight gained. If nothing new unlocked, that row is left out.
- Ambient: darkening sky, ink lightning, a cinnabar seal stamp.

### Combat
- Focal point: the enemy and its contracting telegraph ring.
- Primary action: Guard, held to guard and tapped to parry. Dodge is a swipe or its own zone.
- Hierarchy: enemy name, element, and HP; telegraph icon and ring; the fighters; player HP, qi, and four resonance pips; up to eight round technique tokens in two rows of four; Guard with quick item, Auto, Pause, Flee.
- States: tokens on cooldown fill with ink. Unaffordable tokens dim. Bosses hide Flee. Empty technique slots stay hidden. Overcoming hits get a brush flourish.
- Ambient: drifting mist kept behind the fighters, red runes and phase tints in boss fights.

### Adventure map
- Focal point: the next suggested node, lit on an illustrated vertical scroll.
- Primary action: Explore, inside the node sheet. With no sheet open it leads to the suggested node.
- Hierarchy: region banner and progress; the winding route with one icon per node kind; Wander, Techniques, Secret Realm, and Spirit Puppet as round buttons.
- States: resting nodes show a cooldown ring. Locked regions sit under fog with their realm. An encounter node with nothing left says so. Too little lifespan disables Explore and gives the reason.
- Ambient: routes draw themselves, fog lifts, lanterns flicker on open nodes.

### Bag with item sheet
- Focal point: the selected item's art at the top of the sheet.
- Primary action: Use or Equip.
- Hierarchy: four equipped slots; filter chips and sort; a five-column slot grid; capacity with Expand. The sheet holds art, effect, delta chips, toxicity gauge for pills, then Sell or Dismantle as secondary.
- States: an empty filter shows an illustration and a way to the map. A full bag warns in cinnabar. Better gear carries a suggestion mark.
- Ambient: rarity glows only.

### Cave
- Focal point: the cutaway mountainside with five buildings.
- Primary action: Harvest All when plots are ready, otherwise Build or Upgrade in the building sheet.
- Hierarchy: the cutaway; construction rings on buildings; the queue strip; costs and gains in the sheet.
- States: before Foundation the entrance is sealed with the unlock realm. Unbuilt plots show bare, staked foundations under a faint outline of the building. Too few stones or a full queue disables the action and gives the reason.
- Ambient: furnace and forge smoke, turning spirit array, motes rising from the herbs, a flickering library lamp, drifting mist.

### Dao Tree
- Focal point: the selected star in a pannable constellation.
- Primary action: Inscribe.
- Hierarchy: Dao Insight chip; the sky; a sheet with effect, cost, and prerequisites; entries for Mandates, Achievements, Codex, Bestiary, Reincarnate, and the sealed Higher Heavens. Returning inscriptions is a confirmed danger action.
- States: with no star selected a hint invites a tap. With no Insight the sheet explains how to earn it. Unreachable stars stay dim outlines. Owned stars glow steadily.
- Ambient: slow star drift, light flowing along owned paths.

## 8. The nine rules

1 The home screen is a place, not a menu. 2 One glowing primary action per screen. 3 Every number moves and every tap answers. 4 Rarity has one language (frame, color, glow, sound). 5 A red dot means claimable now. 6 Milestones get ceremonies (anticipation, impact, reveal, reward; skippable). 7 Fewer screens, more bottom sheets. 8 Ink-night base, luminous chrome; parchment for scroll panels only. 9 Always show the next goal.
ANTI-PATTERNS: forced-ad gates, walls of text, timers that block core progress.

## 9. Performance budget

Targets: 30 fps on idle screens, 60 fps in combat, on a mid-range phone with the Compatibility renderer.

| Limit | Low | Medium | High |
| --- | --- | --- | --- |
| Full-screen shaders at once | 0 | 1 | 3 |
| Live particles, idle screen | 0 | 40 | 80 |
| Live particles, combat or ceremony | 30 | 90 | 150 |
| Parallax layers moving | 0 | 3 | 5 |
| Animated rarity glows | 0 | 6 | 12 |
| Screen-reading shaders | Off | Off | Tribulation and major breakthrough only |

Particles are pooled `CPUParticles2D`. Off-screen and covered effects pause. Medium is the default until measured on the phone.
