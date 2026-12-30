# UI review

Reviewed on 2026-12-30 against `docs/DESIGN.md` and `docs/mockups/`. Four rounds of fixes covered 76 screens and states. The first three fixed 15 problems and the fourth worked through the 18 screens left below 4. None of the 76 now scores below 4.

## How to rerun
`scripts/ui_review -Round 6` captures every screen at 720x1280, 1080x1920, and 1080x2400 into `build/ui_review/round_6/`. It uses a scratch save. Add `-Sizes m -Only home,duel` for a subset at 1080x1920 only. The godot MCP was not connected, so this script drives the capture.

Scores run from 1 to 5. A dash means the criterion does not apply: the screen has no mockup or shows nothing with a rarity.

Contrast is measured by `tools/ui_contrast.gd`. For every visible label in the topmost layer it compares the label's color with the median pixel behind its text. Text with a heavy outline, such as damage numbers, is measured against that outline. Without the outline, damage numbers over a bright slash measured 3.7:1. 5 means every label reaches 7:1, 4 means every label reaches 4.5:1, and 3 means at least one falls short. Dimmed rows, fading text, and labels shorter than three characters are left out, and so is text drawn directly on buttons. Feedback scores come from the code and from desktop runs, since a still image cannot show them. All scores other than contrast are one reviewer's judgment.

Captures live in `build/ui_review/`, which git ignores. `round_4` followed the third round of fixes and `round_5` is the final recapture after the fourth. Before and after pairs are in `compare_*.jpg`, mockups sit beside the game in `compare_mockups.jpg`, and the blurred squint test is `squint.jpg`. A copy of the overall before and after sheet is kept in `docs/qa/ui_before_after.jpg`, and the fourth round's pairs are in `docs/qa/ui_round4_after.jpg`.

## Round 1

| # | Severity | Problem | Result |
| --- | --- | --- | --- |
| 1 | High | 19 strings stopped at their first comma, including the warnings for deleting a save and reincarnating. | Fixed in `8495c8a` |
| 2 | High | The adventure route was cut off at the top and bottom. | Fixed in `6ce8666` |
| 3 | Medium | Ceremonies left a wide gap above the title, and the screen behind showed through the text. | Fixed in `104e986` |
| 4 | Medium | Damage numbers overlapped, the intent chip was small, and the boss intro seal sat on top of the foe. | Fixed in `9ceb6ee` |
| 5 | Medium | The home ledge had a hard edge and the gauge numbers were hard to read. | Fixed in `a9c06f7` |
| 6 | Medium | The player's ranking row started below the fold. | Round 2 |
| 7 | Medium | Profile links were hidden and the primary glow covered the last row. | Round 2 |
| 8 | Medium | Cave buildings were small and unbuilt ones nearly invisible. | Round 2 |
| 9 | Medium | The Dao tree had no focal star. | Round 2 |
| 10 | Low | Encounters left the upper half empty. | Round 2 |

## Round 2

| # | Severity | Problem | Result |
| --- | --- | --- | --- |
| 1 | Medium | The player's ranking row started below the fold. | Fixed in `dc77c74` |
| 2 | Medium | Profile links were hidden, the forge cost wrapped awkwardly, and the primary glow covered the last row. | Fixed in `4f64062` |
| 3 | Medium | Cave buildings were small and unbuilt ones nearly invisible. | Fixed in `a5644a3` |
| 4 | Medium | The Dao tree had no focal star and sat off center. | Fixed in `678a97c` |
| 5 | Low | Encounters left the upper half empty. | Fixed in `8b05b5c` |
| 6 | Low | Tribulation lanes were flat boxes and the heart demon act was sparse. | Round 3 |
| 7 | Low | The alchemy furnace took a third of the screen. | Round 3 |
| 8 | Low | The sect preview was top-heavy and the shop's main button left the shop. | Round 3 |
| 9 | Low | The Secret Realm lobby and summary floated loose text over the art. | Round 3 |
| 10 | Low | Credits were one undifferentiated block. | Round 3 |

## Round 3

| # | Severity | Problem | Result |
| --- | --- | --- | --- |
| 1 | Low | Tribulation lanes were flat boxes and the heart demon act was sparse. | Fixed in `70bd532` |
| 2 | Low | The alchemy furnace took a third of the screen. | Fixed in `694c6bd` |
| 3 | Low | The sect preview was top-heavy and the shop's main button left the shop. | Fixed in `be3bbad` |
| 4 | Low | The Secret Realm lobby and summary floated loose text over the art. | Fixed in `16b16ab` |
| 5 | Low | Credits were one undifferentiated block. | Fixed in `606b236` |
| 6 | Low | Training Grounds is a plain list with no focal point. | Round 4 |
| 7 | Low | The Spirit Puppet sheet is three groups of chips with no focal point. | Round 4 |
| 8 | Low | Encounters, the heart demon, and thunder lanes have no single glowing primary action. | Open |
| 9 | Low | The cultivator, chest, and cave buildings are drawn in code and look flatter than the paintings. | Cave redrawn in round 4; the rest stays open |
| 10 | Low | On 1080x2400 the sect preview, cave, and realm summary leave extra empty space. | Realm fixed in round 4; the sect cards now sit on the button |

## Round 4

| # | Severity | Problem | Result |
| --- | --- | --- | --- |
| 1 | Medium | Cave buildings were simple shapes and empty plots were faded copies. | Fixed in `493167b` |
| 2 | Medium | The Mist Sovereign and Rime Regent used a crown icon that read like a fist. | Fixed in `493167b` |
| 3 | Low | The title sat far below the moon. | Fixed in `1af23fa` |
| 4 | Low | The Mortal reveal was bare, and a victory without loot reused the seated cultivator. | Fixed in `1af23fa` |
| 5 | Low | Training Grounds and Techniques had no focal point. | Fixed in `1af23fa` |
| 6 | Low | Titles, pills, regions, achievements, settings, and credits opened as plain lists. | Fixed in `1af23fa` |
| 7 | Low | Every learnable sect lesson had the same gold button. | Fixed in `1af23fa` |
| 8 | Low | The Spirit Puppet sheet was only chips. | Fixed in `1af23fa` |
| 9 | Low | The Secret Realm lobby and summary left gaps above the buttons. | Fixed in `1af23fa` |
| 10 | Low | Sect contribution and bag counts changed without animating. | Fixed in `1af23fa` |

## Final scores

| Screen | Focus | Hierarchy | Contrast | Spacing | Design | Mockup | Feedback | Rarity | Game feel | Contrast median / lowest |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `loading` | 4 | 4 | 5 | 4 | 4 | 4 | - | - | 4 | 8.5 / 8.1 |
| `title` | 5 | 5 | 5 | 4 | 4 | 4 | 4 | - | 4 | 10.4 / 8.5 |
| `newlife` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 7.3 / 6.5 |
| `home_start` | 4 | 4 | 4 | 4 | 4 | 4 | 4 | - | 4 | 9.7 / 5.7 |
| `home` | 4 | 4 | 4 | 4 | 4 | 4 | 5 | - | 4 | 10.7 / 5.6 |
| `home_breath` | 4 | 4 | 4 | 4 | 4 | 4 | 5 | - | 5 | 10.4 / 5.6 |
| `home_full` | 4 | 4 | 4 | 4 | 4 | 4 | 5 | - | 4 | 10.7 / 4.6 |
| `cer_minor` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 10.4 / 8.4 |
| `cer_major` | 5 | 5 | 4 | 4 | 5 | 4 | 5 | - | 5 | 7.3 / 5.7 |
| `cer_ascension` | 5 | 5 | 4 | 4 | 5 | 4 | 5 | - | 5 | 7.3 / 5.7 |
| `cer_loot_mortal` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 8.1 |
| `cer_loot_spirit` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 8.1 |
| `cer_loot_earth` | 5 | 4 | 5 | 4 | 5 | - | 5 | 5 | 4 | 10.4 / 8.1 |
| `cer_loot_heaven` | 5 | 4 | 5 | 4 | 5 | - | 5 | 5 | 5 | 10.4 / 8.1 |
| `cer_loot_immortal` | 5 | 4 | 5 | 4 | 5 | - | 5 | 4 | 5 | 10.4 / 8.1 |
| `cer_chest` | 4 | 4 | 5 | 4 | 4 | - | 5 | 4 | 4 | 10.6 / 10.4 |
| `cer_technique` | 5 | 4 | 5 | 4 | 5 | - | 4 | 4 | 5 | 11.4 / 10.4 |
| `cer_welcome` | 4 | 4 | 5 | 4 | 4 | - | 5 | 4 | 4 | 8.9 / 7.3 |
| `cer_rebirth` | 5 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.1 |
| `cer_achievement` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 8.0 |
| `cer_rank` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `cer_intro` | 5 | 4 | 5 | 4 | 5 | - | 4 | - | 5 | 10.4 / 8.4 |
| `cer_wounded` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 7.3 / 6.9 |
| `cer_victory` | 4 | 4 | 5 | 4 | 4 | - | 5 | 4 | 4 | 10.4 / 8.5 |
| `cer_defeat` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.5 / 8.1 |
| `adventure` | 4 | 4 | 5 | 4 | 4 | 4 | 4 | - | 4 | 11.6 / 7.3 |
| `cave` | 4 | 4 | 5 | 4 | 4 | 4 | 4 | - | 4 | 10.3 / 8.0 |
| `sect` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 8.0 / 4.9 |
| `dao` | 4 | 4 | 5 | 4 | 4 | 4 | 4 | - | 4 | 10.7 / 7.3 |
| `bag` | 4 | 4 | 5 | 4 | 5 | 4 | 4 | 5 | 4 | 8.6 / 7.6 |
| `alchemy` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 8.0 / 5.7 |
| `techniques` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 9.7 / 6.5 |
| `training` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 5.7 |
| `codex` | 4 | 4 | 5 | 4 | 4 | 4 | 4 | 4 | 4 | 9.0 / 7.3 |
| `rankings` | 4 | 5 | 4 | 4 | 5 | 4 | 4 | - | 4 | 10.4 / 6.5 |
| `sheet_profile` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `sheet_titles` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 11.8 / 5.7 |
| `sheet_settings` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 13.4 / 5.7 |
| `sheet_credits` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 13.4 / 7.3 |
| `sheet_seclusion` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `sheet_pills` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 13.4 / 7.3 |
| `sheet_gifts` | 4 | 5 | 5 | 4 | 4 | - | 4 | 4 | 4 | 11.8 / 7.3 |
| `sheet_earn` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 8.9 / 7.3 |
| `sheet_wander` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `sheet_item` | 4 | 4 | 5 | 4 | 4 | 4 | 4 | 4 | 4 | 8.9 / 7.1 |
| `sheet_gear` | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 4 | 13.4 / 5.7 |
| `sheet_forge` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 13.4 / 7.1 |
| `sheet_node` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 13.4 / 6.5 |
| `sheet_regions` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.7 / 7.1 |
| `sheet_building` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.1 |
| `sheet_star` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 13.4 / 7.1 |
| `sheet_mandates` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `sheet_achievements` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 13.4 / 8.3 |
| `sheet_heavens` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 13.4 / 7.3 |
| `sheet_entry` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 8.9 / 7.3 |
| `sect_board` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `sect_master` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 8.9 / 6.7 |
| `sect_shop` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 7.3 |
| `duel` | 4 | 4 | 4 | 4 | 4 | 4 | 5 | - | 4 | 15.1 / 5.5 |
| `duel_pause` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 7.3 / 7.3 |
| `duel_won` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 10.4 / 7.7 |
| `boss_intro` | 5 | 5 | 4 | 4 | 4 | - | 5 | - | 4 | 15.5 / 6.4 |
| `boss` | 4 | 4 | 4 | 4 | 4 | 4 | 5 | - | 4 | 15.3 / 5.5 |
| `event` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 11.4 / 5.5 |
| `event_after` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 11.4 / 5.7 |
| `prep` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `trial_thunder` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `trial_heart` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 11.4 / 7.3 |
| `trial_absorb` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `trial_over` | 4 | 4 | 4 | 4 | 4 | - | 4 | - | 4 | 7.3 / 6.9 |
| `sheet_puppet` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 13.4 / 7.4 |
| `sheet_rebirth` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 8.9 / 7.3 |
| `realm` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 10.4 / 6.8 |
| `realm_map` | 4 | 4 | 5 | 4 | 4 | - | 4 | - | 4 | 9.7 / 7.3 |
| `realm_offer` | 4 | 4 | 4 | 4 | 4 | - | 4 | 4 | 4 | 7.6 / 5.7 |
| `realm_done` | 4 | 4 | 5 | 4 | 4 | - | 4 | 4 | 4 | 8.9 / 7.1 |

## Open tasks

No score is below 4. These limits remain:

- The cave buildings, cultivator, chest, puppet, and victory emblem are drawn in code. They are cleaner and flatter than the painted backdrops.
- On 1080x2400 the cave buildings spread apart and the sect crest floats in open space, because both keep a fixed size.
- The checks marked Partly or Not checked below still stand.

## Ten checks for looking like a game

| # | Check | Result | Evidence |
| --- | --- | --- | --- |
| 1 | No default Godot control is visible, and UI lint is green. | Pass | `tests/test_ui_lint.gd` and `tests/walk/test_shell.gd` lint every page, sheet, duel, and trial act. |
| 2 | Every screen has exactly one glowing primary action. | Partly | `test_shell.gd` proves no screen has more than one. Encounter choices, heart demon answers, and thunder lanes have none on purpose. Light ceremonies and the boss intro close by themselves. |
| 3 | Every pressable thing animates, sounds, and vibrates. | Pass in code | Every button is a `FeelButton`. A few controls swap the tap sound for their own, and the dialogue balloon and the home scene outside Breath Sync only vibrate. Sound and vibration were not tried on a phone. |
| 4 | Every number change animates. | Partly | Currencies, Dao Insight, realm marks, ceremony stats, and the qi gauge animate, and combat bars ease. Sect contribution, bag stacks and capacity, loadout counts, and pill toxicity now count across rebuilds. Other rebuilt numbers, such as forge stats and codex totals, still change at once. |
| 5 | The home screen has three ambient animations and a Next Goal chip. | Pass | Drifting peaks, mist, breathing, inward motes, and the liquid gauge. The chip sits under the top bar. Low quality and Reduced Motion stop the motion. |
| 6 | Rarity reads in the squint test. | Pass | `squint.jpg`. Nothing in the game maps to the Immortal tier yet, so that sample is staged. |
| 7 | Red dots mark only what can be claimed now, proven by a test. | Pass | `test_every_dot_can_be_claimed` in `tests/test_honors.gd` and `test_dots_follow_claims` in `test_shell.gd`. New gear gets a separate jade mark. |
| 8 | Breakthroughs and rare drops get a ceremony a tap can skip. | Pass | `tests/test_ceremony.gd`. |
| 9 | Text is at least 26 px and 4.5:1, and tap targets are at least 96 px. | Pass | UI lint enforces 26 px and 96 px. All 76 screens measured at least 4.6:1, and 50 reached 7:1. |
| 10 | Idle screens hold 30 fps and combat 60 fps on the phone. | Not checked | The phone was disconnected. The debug APK builds, but this interface has not run on a device. |

## What each screenshot shows

- **loading**: A brush glyph sits on a pale moon under an arc of nine gold lights, with the gold title and a red seal just below. A loading stroke and a tip sit at the foot.
- **title**: The same moon and glyph crown the peaks, with the gold title directly beneath. One glowing Begin button sits low over a quieter Settings button, and the version is at the foot.
- **newlife**: A lacquer panel shows the spirit root as five element glyphs with a reroll button. Below it is a list of origins, one marked with a red seal, and a name field over the Begin button.
- **home_start**: A cultivator meditates before misty woods under the top bar, the Next Goal chip, and a tutorial hint. A chest, a round qi gauge, a gold Meditate button, and four round shortcuts fill the lower half.
- **home**: The cultivator sits center-left in a root-colored aura before canyon peaks. The chest glows with a red dot beside the half-filled gauge, above Meditate and four shortcuts.
- **home_breath**: A gold ring closes around the cultivator and a ripple spreads outward. The grade and qi gained appear above, and the main button now reads Breathe.
- **home_full**: The whole scene brightens with a warm glow and the gauge turns gold. The main button reads Break Through and the goal chip points to it.
- **cer_minor**: The cultivator sits inside a gold rune ring with a red seal at its edge. The new stage and realm appear just beneath, and the card closes by itself.
- **cer_major**: The cultivator sits inside a large gold rune ring under a stormy sky, with a red seal at upper right. The realm name, a panel of stat gains, unlock chips, and Continue follow.
- **cer_ascension**: Nine gold lights arc over the rune ring and a gold lightning bolt. The Nascent Soul title, stat gains, and unlock chips lead down to Continue.
- **cer_loot_mortal**: A plain grey-framed herb floats inside a brushed ink circle among drifting motes and mist. Found and the item's name and tier sit beneath, with Continue at the bottom.
- **cer_loot_spirit**: A jade-framed pill sits inside a jade ring. Its name and the Spirit tier appear under Found.
- **cer_loot_earth**: A blue double-framed core glows inside a ring of blue runes. Its name and the Earth tier appear under Found.
- **cer_loot_heaven**: A violet pillar of light rises behind an ornate violet frame and rune ring. Its name and the Heaven tier appear under Found.
- **cer_loot_immortal**: A gold frame under a gold pillar glows inside gold runes. The staged sample shows the Immortal tier under Found.
- **cer_chest**: An open treasure chest glows inside blue runes. Found and the framed rewards sit beneath, above Continue.
- **cer_technique**: A parchment scroll with a red seal shows the technique's icon, name, and stats. Technique Learned stands below it over Continue.
- **cer_welcome**: An open chest inside a gold ring tops the screen. Welcome Back, a panel of qi and years, the items gathered, and Collect follow.
- **cer_rebirth**: The cultivator sits in a rune ring under a stormy sky with a red seal. A New Turn of the Wheel and the Dao Insight gained appear below.
- **cer_achievement**: A gold laurel emblem glows inside a rune ring. The achievement name and its reward sit beneath.
- **cer_rank**: A gold podium emblem glows inside a rune ring. The new rank, who was overtaken, and the ranking row follow.
- **cer_intro**: Lightning strikes behind the cultivator in a rune ring beside a red seal. Tribulation and one line of guidance sit beneath.
- **cer_wounded**: The cultivator sits muted inside a grey rune ring with a blue seal. Wounded, a line of explanation, and the insight gained appear below.
- **cer_victory**: The best drop glows in its rarity frame inside runes beside a red seal. Victory and the framed loot sit above Continue.
- **cer_defeat**: A red defeat seal sits in a dim grey rune ring. Defeat and a line of advice stand above Continue.
- **adventure**: A region banner with arrows and progress tops a winding route of eight round nodes. The suggested node glows, and Explore and four shortcuts sit below.
- **cave**: A crystal array, a bronze furnace, and a terraced garden stand on rock ledges, beside two staked-out plots. A queue strip and a gold Build button sit at the bottom.
- **sect**: The chosen sect's crest turns inside a rune ring above three sect cards with portraits. The chosen card shows its perk and cost, and a gold Join button waits below.
- **dao**: A constellation of round stars fills a starry sky, with the suggested star lit gold and the rest unowned. Five round shortcuts and a panel with a hint and Find a star sit below.
- **bag**: Four equipped slots and filter chips sit above a five-column grid of rarity-framed items. Capacity, Expand, and a gold Equip best button close the screen.
- **alchemy**: A panel at the top holds the furnace inside a progress ring beside its status and the toxicity bar. Recipe rows with ingredient chips scroll beneath, above a gold Brew button.
- **techniques**: A wheel of five elements shows which are carried and the best resonance they allow, above six loadout slots. Rows of techniques with Remove buttons follow.
- **training**: The chosen foe stands large in a banner with its element, weakness, health, and attack. Realm chips and a list of foes with Spar buttons lead to a gold button that spars with the chosen one.
- **codex**: A progress panel with four milestone chips tops the category chips. A five-column grid mixes found entries with dim silhouettes.
- **rankings**: A three-step podium with seals crowns the ladder. The player's gold-framed row shows just below the filter chips.
- **sheet_profile**: The player's seal, name, and title head a sheet of roots and stats. Titles, Ranks, and a gold Settings button stay pinned at the bottom.
- **sheet_titles**: The worn seal turns inside runes beside its title and a count of titles earned. Earned titles offer Wear and locked ones name the feat.
- **sheet_settings**: A gear inside runes heads the sheet beside the current quality and version. Volume sliders, quality chips, and toggle rows follow.
- **sheet_credits**: The game's moon and title head the sheet. Cards with icons group fonts, add-ons, and art credits, with license text further down.
- **sheet_seclusion**: A gold moon sits over a short explanation and duration chips. A preview of qi gained and years spent leads to Enter seclusion.
- **sheet_pills**: A pill gourd sits beside the number carried and the toxicity bar. Two pill rows with Use buttons lead to a gold Alchemy button.
- **sheet_gifts**: Five realm gifts list their contents in advance. The claimable one is framed in gold and matches the Open gift button.
- **sheet_earn**: The stone count sits beside its icon over an explanation of where stones come from. Sell, Mandates, and Go exploring follow.
- **sheet_wander**: A gold boot icon and a status line sit over a short explanation. Start wandering is the only button.
- **sheet_item**: The pill's framed icon sits beside its tier and effect, above a toxicity bar. Sell and a gold Use button close the sheet.
- **sheet_gear**: The artifact's framed icon and stats head the sheet, with green comparison chips below. Dismantle, Forge, and a gold Equip button follow.
- **sheet_forge**: Inlay sockets and five element chips fill the middle of the sheet. The upgrade cost and a gold Upgrade button stay pinned below.
- **sheet_node**: The foe's icon, name, and cost chips head the sheet. Possible finds and a learnable technique sit above Fight.
- **sheet_regions**: A wide painting of the farthest open region tops the list. Each open region shows its trips and progress, and locked ones name the realm that opens them.
- **sheet_building**: The building's art and rank sit above its current and next gains. A plot row, cost chips, and Upgrade follow.
- **sheet_star**: The star's framed icon and effect sit above a cost chip. Inscribe closes the sheet.
- **sheet_mandates**: A chest panel with a meter heads three daily tasks. Each task has a progress bar, a reward, and a Go button.
- **sheet_achievements**: A gold laurel inside a progress ring sits beside the count and the next achievement. Earned rows carry a jade check.
- **sheet_heavens**: A gold seal and a line of lore head four sealed heavens. Each row carries a lock.
- **sheet_entry**: A framed icon sits beside the entry's realm, stats, and source. Continue closes the sheet.
- **sect_board**: The master's portrait, rank, and contribution head three tabs. Mission rows with rewards scroll above Take a mission.
- **sect_master**: The suggested lesson stands large inside runes with its stats and cost. The other lessons follow with plain Learn buttons, and the main button learns the suggested one.
- **sect_shop**: A two-column grid of goods shows icons, names, and prices. The chosen good is framed in gold and the main button buys it.
- **duel**: An ink silhouette of the foe sits inside a contracting ring under its health bar and intent, with damage numbers around it. Player bars, chain pips, round technique tokens, and Guard fill the lower half.
- **duel_pause**: A sheet over the dimmed duel explains guarding and resonance. A red Flee button sits above a gold Resume.
- **duel_won**: Crossed swords in a gold laurel turn inside runes over the shade of the beaten foe. Victory, the foe's name, and Continue sit below.
- **boss_intro**: The boss silhouette glows red inside a turning rune ring with a seal. Its name and a warning stand beneath.
- **boss**: An antlered, crowned spirit with glowing eyes fills the telegraph ring before red runes. The controls match a duel, without Flee.
- **event**: The encounter's title and a large portrait inside runes stand over the region art. A sheet below holds a parchment line and choices with consequence chips.
- **event_after**: The same portrait stays above the reply on parchment. Green chips show what changed, above Continue.
- **prep**: The target realm and a success bar head the sheet. Three toggles for aids lead to Face the sky.
- **trial_thunder**: A header shows the wave and shield bar. Beams of light with lightning glyphs fall toward three round wards, gold for the one to guard and jade for the one held.
- **trial_heart**: A red demon seal glows inside a turning rune ring. The question sits on parchment above two answers.
- **trial_absorb**: The cultivator sits inside runes while a ring closes on a gold target. A tall Hold button and a hint sit below.
- **trial_over**: The muted cultivator appears in a grey rune ring after the trial. Wounded and the insight gained lead to Continue.
- **sheet_puppet**: A wooden puppet hangs inside runes over the chosen region, with its order on a badge. Three groups of chips set the order, region, and lifespan reserve.
- **sheet_rebirth**: A blue seal heads an explanation of what carries over. A panel lists the insight gained above Reincarnate.
- **realm**: A large blue seal turns inside runes and fills the space above a panel with the pitch, floor count, and payout. Tier chips and a seed field sit right above Enter the realm.
- **realm_map**: A header shows the floor, marks, and health over a snaking route. The current floor glows, and its card and Enter floor sit below.
- **realm_offer**: Three relic cards list their effects as chips, the first framed in gold. Relics already held sit in a panel beneath, above Take relic.
- **realm_done**: A red victory seal turns inside gold runes above a panel with the result, tier, floors cleared, rewards, relics, and seed. Continue and Replay sit directly below.
