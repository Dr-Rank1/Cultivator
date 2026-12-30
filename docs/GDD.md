# Game Design Document: Ninefold Ascension

Working title: Ninefold Ascension. Chinese: 九重天. Repo name: Cultivator.

This document is the rules source of truth. Every tunable number is marked `[T]`, given a default, and named as the future key in `data/tuning/`. Content ids are snake_case. Player-visible text uses i18n keys, never prose in data files.

Balance targets that these numbers must hit live in [BALANCE_TARGETS.md](BALANCE_TARGETS.md). Lore lives in [WORLD.md](WORLD.md). Look lives in [ART_BIBLE.md](ART_BIBLE.md).

## 1. Overview

A mortal with a flawed spirit root climbs the Nine Heavens through meditation, alchemy and duels. Each life ends; the Dao remembers.

v1 ships realms 1 to 5. Realms 6 to 9 appear as locked Heavens on the Dao screen. The game is offline-first, portrait, Android-first, with no accounts, no energy timers, no pay-to-skip realm gates, and no forced ads.

### Pillars
1. Always progressing: every 2-minute session shows visible growth; every 20-minute session contains a real decision. Offline progress is generous but capped.
2. Hand-played moments matter: breakthroughs, tribulations, boss duels and secret realms are played by hand. Routine farming can be automated once earned.
3. Build identity through the Five Elements: spirit-root purity, element-typed techniques, the overcoming cycle and the generating cycle (resonance).
4. Cultivation fantasy with weight: lifespan, karma and Dao Heart, pills with toxicity, sects, fortuitous encounters, heavenly tribulations.
5. Respectful design: offline-first, no accounts, no energy timers, no pay-to-skip realm gates, no forced ads, small download.

### Loops
- Minute: meditate, hunt or explore, loot, craft, break through.
- Session (5 to 15 minutes): collect offline gains, spend them, run one secret realm or boss attempt, push toward the next breakthrough.
- Meta (days): reincarnation with Dao Insight, sect rank, codex and bestiary completion, achievements.

### Non-goals for v1
Multiplayer, PvP, accounts, cloud saves, live events, gacha, energy timers, iOS.

## 2. Five Elements

Ids: `wood`, `fire`, `earth`, `metal`, `water`.

Generating cycle: Wood → Fire → Earth → Metal → Water → Wood.
Overcoming cycle: Wood overcomes Earth, Earth overcomes Water, Water overcomes Fire, Fire overcomes Metal, Metal overcomes Wood.

Damage multiplier `[T] elem_overcome = 1.5`, `[T] elem_overcome_by = 0.75`, `[T] elem_neutral = 1.0`.

```
element_mult(attacker, defender):
  if attacker overcomes defender: elem_overcome
  else if defender overcomes attacker: elem_overcome_by
  else: elem_neutral
```

Resonance: casting techniques in generating order builds stacks. `[T] resonance_per_stack = 0.10`, `[T] resonance_max_stacks = 4`. Breaking the order resets stacks to 0. A repeated element does not add a stack and does not reset unless it breaks generating order.

```
resonance_mult = 1.0 + resonance_stacks * resonance_per_stack
```

## 3. Spirit roots

Rolled at the start of each life from the injected Rng. The player may reroll `[T] root_free_rerolls = 3` times, then must accept. Extra rerolls come from the Dao Tree.

### Generator
Two-step roll, so spawn rates stay honest:

1. Roll tier from weights `[T] root_tier_weight_heavenly = 4`, `[T] root_tier_weight_true = 18`, `[T] root_tier_weight_mixed = 38`, `[T] root_tier_weight_chaotic = 40`.
2. Assign five integer weights 0-100 consistent with that tier. An element is present when its weight is `>= [T] root_present_threshold = 20`.

| Tier | Present elements | Weight rules | Qi multiplier `[T]` |
| --- | --- | --- | --- |
| Heavenly | exactly 1, and that weight `>= [T] root_heavenly_min = 90` | chosen element 90-100; others 0-19 | `root_mult_heavenly = 2.0` |
| True | exactly 2 | present 20-100; others 0-19 | `root_mult_true = 1.5` |
| Mixed | exactly 3 | present 20-100; others 0-19 | `root_mult_mixed = 1.0` |
| Chaotic | 4 or 5 | present 20-100; absent 0-19 if only 4 | `root_mult_chaotic = 0.7` |

Chaotic unlocks the Five-Element Harmony path, the highest late-game ceiling.

Target spawn rates: Heavenly 4%, True 18%, Mixed 38%, Chaotic 40%. Over 100000 seeded rolls, each rate must land within 1 percentage point.

Primary element is the present element with the highest weight. Ties break Wood, Fire, Earth, Metal, Water.

### Origins
One origin per life.

| Origin id | Starting bonuses `[T]` | Early events |
| --- | --- | --- |
| `orphan` | `origin_orphan_insight = 8`, `origin_orphan_stones = 20` | more Insight encounters |
| `sect_disciple` | starts with technique `basic_strike` of the primary element; `origin_disciple_contribution = 10` | sect contact in Qingshi Village |
| `merchant_heir` | `origin_merchant_stones = 80`, `origin_merchant_herbs = 6` | trade events |
| `fallen_noble` | `origin_noble_hp_bonus = 0.10`, `origin_noble_atk_bonus = 0.10`, `origin_noble_karma = -4` | harsher karma events |

## 4. Realms

v1 playable: realms 1-5. Realms 6-9 (`soul_projection`, `void_refining`, `body_integration`, `mahayana`, `tribulation_heaven`) are locked Heavens.

Minor stage: qi bar full, then Break Through.
Major realm: qi full, plus a prerequisite (breakthrough pill or Insight), plus a Tribulation.
First major gate (Body Tempering → Qi Condensation) is Awakening Rain: Act I only, 3 waves.

Median Mixed-root idle times these thresholds are tuned for: first minor breakthrough under 3 minutes; Qi Condensation under 15 minutes; Foundation Establishment 2-3 hours; Core Formation about 10 hours; Nascent Soul about 30 hours.

### Realm table

| Realm id | Stages | Qi needed per stage `[T]` | Realm qi mult `[T]` | Stat mult `[T]` | Lifespan add years `[T]` | Technique slots | Unlocks |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `body_tempering` | 9 levels | 90, 55, 60, 62, 64, 66, 68, 68, 67 (sum 600) | `realm_qi_body = 1.0` | `realm_stat_body = 1.0` | `lifespan_add_body = 40` | 4 | Region 1, tutorial |
| `qi_condensation` | 9 layers | 800, 1000, 1200, 1400, 1600, 1800, 2000, 2100, 2100 (sum 14000) | `realm_qi_qi = 1.4` | `realm_stat_qi = 1.6` | `lifespan_add_qi = 80` | 5 | Region 2, basic alchemy, auto-battle, seclusion |
| `foundation` | Early, Middle, Late, Peak | 10000, 14000, 17000, 19000 (sum 60000) | `realm_qi_foundation = 2.0` | `realm_stat_foundation = 2.6` | `lifespan_add_foundation = 120` | 6 | Region 3, Cave Dwelling, sect membership |
| `core_formation` | 4 stages | 46000, 58000, 69000, 80000 (sum 253000) | `realm_qi_core = 3.0` | `realm_stat_core = 4.2` | `lifespan_add_core = 200` | 7 | Region 4, Secret Realms, artifact refining, chosen reincarnation |
| `nascent_soul` | 4 stages | 80000, 100000, 120000, 140000 (sum 440000) | `realm_qi_nascent = 4.5` | `realm_stat_nascent = 6.8` | `lifespan_add_nascent = 300` | 8 | Region 5, Spirit Puppet |

Lifespan add applies when the cultivator first enters that realm, including Body Tempering at life start after the mortal base.

Major-gate prerequisites `[T]`:
- Body → Qi: none beyond Awakening Rain
- Qi → Foundation: `foundation_pill` or `insight_foundation = 40`
- Foundation → Core: `core_pill` or `insight_core = 80`
- Core → Nascent: `nascent_pill` or `insight_nascent = 140`

## 5. Cultivation

Qi is a 64-bit float. Display only through NumberFormat.

### Qi per second

```
qi_per_second =
  qi_base_per_second
  * root_tier_mult
  * realm_qi_mult
  * (1 + spirit_array_bonus)
  * (1 + dao_qi_bonus)
  * pill_qi_mult
  * harmony_mult
```

`[T] qi_base_per_second = 1.0`
`spirit_array_bonus` starts 0; Cave Spirit Array ranks add `[T] array_bonus_per_rank = 0.05`, max rank 10.
`dao_qi_bonus` is the sum of owned Dao Tree qi nodes.
`pill_qi_mult` is 1.0 unless a cultivation pill is active.
`harmony_mult` is 1.0 unless the Chaotic Harmony path is active; then `[T] harmony_qi_mult = 1.25` after the Harmony keystone.

Meditation is idle and uses `qi_per_second`.

### Breath Sync
Optional tap-with-the-ring mini-game. Ring period `[T] breath_period_s = 2.4`.
Perfect if tap error `<= [T] breath_perfect_s = 0.12`.
Good if tap error `<= [T] breath_good_s = 0.28`.
Else Miss.

Bonus qi: Perfect `[T] breath_perfect_qi = 8`, Good `[T] breath_good_qi = 3`, Miss 0.
Combo cap `[T] breath_combo_cap = 10`. Each combo stack adds `[T] breath_combo_bonus = 0.01` to that tap's bonus. Miss resets combo.

### Seclusion
Unlocks at Qi Condensation. Timed closed-door cultivation that continues offline.
Cap `[T] seclusion_cap_hours = 8`, upgraded to `[T] seclusion_cap_hours_dao = 24` by Dao Tree node `seclusion_cap`.
Seclusion qi rate = `qi_per_second * [T] seclusion_qi_mult = 1.35`.

### Offline progress

```
offline_seconds = min(real_elapsed, offline_cap_seconds)
offline_qi = qi_per_second * offline_seconds * offline_efficiency
```

`[T] offline_cap_seconds = 28800` (8 hours). Dao Tree can raise this.
`[T] offline_efficiency = 0.42`
If seclusion was active, use `seclusion_qi_mult` instead of `offline_efficiency`, still capped by the seclusion cap.

Clock going backwards or jumping forward past the cap never rewards tampering and never punishes an honest time-zone change. See Prompt 4 for the implementation contract.

Wander while offline grants gather loot at `[T] wander_offline_loot_mult = 0.35` of active Wander.

Eight hours offline must yield 35-50 percent of eight hours of active play.

## 6. Lifespan

Clock in years. `[T] lifespan_start_years = 80`.

Aging rates, stored as in-game months per real second:
- Active play: `[T] age_active_months_per_min = 1.0` (one month per real minute)
- Idle meditation: `[T] age_idle_months_per_min = 0.25` (one month per 4 real minutes)
- Seclusion: `[T] age_seclusion_months_per_min = 3.0` (one month per 20 real seconds)

During Body Tempering, active play ages at the idle rate.

```
years_aged = months_aged / 12
```

Pills can add years: lesser longevity `[T] pill_longevity_years = 2`, greater `[T] pill_longevity_major_years = 8`. Toxicity still applies.

When remaining lifespan hits 0, the life ends.
- Before Core Formation: Karmic Return. New life starts with `[T] karmic_return_insight = 12`. Chosen reincarnation is still locked.
- At or after Core Formation: full reincarnation.

This keeps the one-month-per-minute clock and still lets a mixed 30-hour path reach Nascent Soul. Start 80 + realm adds 40+80+120+200+300 = 820 years of capacity. Thirty hours of mixed aging is far below that budget; heavy seclusion is the real drain.

## 7. Combat: Wuxing Duel

Deterministic 10 Hz tick. `[T] combat_tick_hz = 10`.
Basic attacks automatic once per second (`every 10 ticks`).
Player manages HP, Qi, and 4 to 8 equipped techniques.

Qi regenerates `[T] combat_qi_regen_per_s = 0.02` of max qi per second.

Each technique record:
`id`, `element`, `qi_cost`, `cooldown_ticks`, `power`, `effects[]`, `targeting` (`single` or `area`).

### Damage

```
raw = power * (atk / (atk + def)) * element_mult * resonance_mult * realm_stat_mult
if guarding: raw *= (1 - guard_reduction)
if parried or dodged: raw = 0
```

`[T] guard_reduction = 0.60`
`[T] guard_qi_drain_per_s = 0.04` of max qi.

Defense windows, measured in ticks:
- Guard: hold. Mitigates. Drains qi.
- Parry: tap on the impact tick or the `[T] parry_window_ticks = 2` ticks before it. Negates damage and applies Stagger for `[T] parry_stagger_ticks = 8`.
- Dodge: swipe. Negates single-target attacks. Cooldown `[T] dodge_cooldown_ticks = 5`. Area attacks cannot be dodged; they must be guarded or parried.

Enemies telegraph the next action with a wind-up bar and an icon. Wind-up duration comes from the enemy intent, typically `[T] telegraph_ticks_default = 12`.

### Statuses

| Status | Element | Duration `[T]` | Effect `[T]` |
| --- | --- | --- | --- |
| Burn | Fire | `status_burn_ticks = 40` | `status_burn_hp_per_s = 0.03` of max HP per second |
| Entangle | Wood | `status_entangle_ticks = 30` | `status_entangle_slow = 0.30` slower basic attacks |
| Chill | Water | `status_chill_ticks = 30` | `status_chill_cooldown = 0.25` longer technique cooldowns |
| Stagger | Earth | `status_stagger_ticks = 8` | cannot act |
| Sunder | Metal | `status_sunder_ticks = 40` | `status_sunder_def = 0.20` defense down |

### Auto-battle
Unlocks at Qi Condensation. Casts ready techniques from a priority list and may Guard. With `[T] auto_chain_min_loadout = 5` or more techniques it casts the strongest next link of the resonance chain, and waits up to `[T] auto_chain_wait_ticks = 20` for that link. Never Parries or Dodges. Target efficiency `[T] auto_battle_efficiency = 0.70` of skilled manual play.

Bosses have phases and unique mechanics. Median-power player beats regular enemies of that realm at least 90% of the time, and the realm boss 40-60% on the first attempt, 85% after reasonable preparation.

Flee is allowed in regular hunts. Boss and tribulation fights cannot flee.

## 8. Tribulation

Preparation screen: spend pills, talismans and artifacts; show an honest success estimate computed by the sim.

### Act I: Thunder
Nine waves (Awakening Rain: 3 waves). Lightning across `[T] tribulation_lanes = 3` lanes. Guard the right lane in time. Qi shield drains on misses by `[T] tribulation_miss_shield = 0.18`. Wave patterns come from seeded templates in `data/tribulation.json`, 3 difficulty tiers per realm.

### Act II: Heart Demon
Branching trial built from earlier karma choices. Three Dao Heart checks. Each check success chance:

```
check = clamp(0.35 + dao_heart * 0.01 + karma_mod, 0.15, 0.90)
```

`[T] dao_heart_start = 50`. Karma ranges -100 to 100. `karma_mod = karma * [T] karma_check_scale = 0.002`.

### Act III: Absorption
Hold and release to absorb the final strike. Perfect window `[T] absorb_perfect_s = 0.18` around the marked beat.

### Scoring and outcomes
Score 0-100 from waves guarded, Heart Demon checks, and absorption timing.

- Ascend: score `>= [T] tribulation_ascend_score = 70`
- Wounded: score `>= [T] tribulation_wound_score = 40`. Stage regresses by 1 and an injury reduces stats by `[T] injury_stat_penalty = 0.15` until healed.
- Failed: score below 40. Lose `[T] tribulation_fail_qi_frac = 0.35` of current qi and `[T] tribulation_fail_insight = 6` Insight. Never lose the save.

Every failure grants `[T] tribulation_insight_per_fail = 5` Tribulation Insight, cap `[T] tribulation_insight_cap = 25`. Each point adds 1% to the next attempt's success estimate. Retries get easier, never trivial.

A breakthrough pill adds `[T] resolve_pill = 0.06` to the chance to ascend. The pill and Tribulation Insight together can steady a faltering Heart Demon check, and cannot lift that chance past `[T] resolve_cap = 0.95`. Every `[T] guard_window_insight_step = 5` points also lengthen a guard by one tick. The top of the shown band assumes clean play.

## 9. World systems

Five regions, unlocked by realm. Each region has about 8 nodes: Hunt, Gather, Event, Treasure, Boss. Wander auto-explores when idle.

Secret Realms unlock at Core Formation. Runs of `[T] secret_floors_min = 8` to `[T] secret_floors_max = 12` floors. Choose 1 of 3 relics per floor. Elites, rest sites, a boss. Target length 5-8 minutes. Difficulty tiers unlock by clearing.

Events (Fortuitous Encounters) are authored branching dialogue with karma, items, techniques, or rival consequences.

## 10. Economy and craft

Currencies: Spirit Stones, herbs, ores, beast cores, Insight, Contribution, Dao Insight.

### Alchemy
Recipes turn herbs into pills: cultivation boost, breakthrough aid, healing, stats.

Toxicity 0-100.
Each pill adds `[T] toxicity_per_pill = 12`, scaled by pill grade.
Effect multiplier:

```
pill_effect_mult = max(toxicity_effect_floor, 1.0 - toxicity / 100 * toxicity_effect_scale)
```

`[T] toxicity_effect_floor = 0.25`, `[T] toxicity_effect_scale = 0.75`.
Toxicity decays `[T] toxicity_decay_per_hour = 8`.
If toxicity `> [T] toxicity_injury_threshold = 70`, each further pill has `[T] toxicity_injury_chance = 0.25` to inflict the injury status.

Time-gates in the Cave only speed optional paths. Core progress never waits on a real-time timer.

### Artifacts
Slots: weapon, robe, talisman, ring.
Rarity power budget `[T]`: Mortal 10, Spirit 25, Earth 50, Heaven 90.
Refine slots: Mortal 0, Spirit 1, Earth 2, Heaven 3. Each slot takes one element inlay, `+ [T] inlay_elem_bonus = 0.08` matching-element damage.

### Cave Dwelling
Unlocks at Foundation Establishment.
- Spirit Array: qi gain
- Herb Garden: real-time growth, `[T] herb_grow_minutes = 30` per plot
- Alchemy Furnace
- Forge
- Library: technique mastery, `[T] mastery_per_hour = 1`

### Sects
Azure Sword Pavilion, Jade Furnace Hall, Iron Mountain Body Hall. Ranks, missions, shop, a master who teaches signature techniques, rival duels. Membership unlocks at Foundation.

## 11. Reincarnation and meta

Chosen reincarnation unlocks at Core Formation (about 10 hours) and is recommended at 12-20 hours.

```
dao_insight_gain =
  realm_index * reincarnation_realm_insight
  + stages_cleared * reincarnation_stage_insight
  + floor(tribulation_insight / 10)
  + max(0, karma) * reincarnation_karma_insight
```

`[T] reincarnation_realm_insight = 10`
`[T] reincarnation_stage_insight = 2`
`[T] reincarnation_karma_insight = 0.05`

Dao Insight is spent in the Dao Tree. A new life rerolls spirit root and origin. Codex, bestiary, achievements and Dao Tree persist.

60 achievements. Bestiary. Codex. Three daily Heavenly Mandates: quick, no streaks, no penalties.

First 10 minutes are a scripted tutorial that teaches one idea at a time.

## 12. Dao Tree

Forty nodes. Cost is Dao Insight. Prerequisites listed by node id. All costs `[T]`.

| Id | Name | Cost | Effect | Prerequisites |
| --- | --- | --- | --- | --- |
| `qi_1` | First Breath | 4 | +5% qi gain | none |
| `qi_2` | Steady Dantian | 8 | +5% qi gain | `qi_1` |
| `qi_3` | River Meridian | 14 | +8% qi gain | `qi_2` |
| `qi_4` | Heavenly Cycle | 22 | +10% qi gain | `qi_3` |
| `off_1` | Lingering Incense | 6 | offline cap 10 h | none |
| `off_2` | Night Vigil | 12 | offline cap 12 h | `off_1` |
| `off_3` | Closed Mountain | 20 | offline cap 16 h | `off_2` |
| `seclusion_cap` | Long Seclusion | 18 | seclusion cap 24 h | `off_2` |
| `start_stones` | Hidden Purse | 5 | +40 Spirit Stones at life start | none |
| `start_herbs` | Seed Pouch | 5 | +4 herbs at life start | none |
| `start_insight` | Remembered Lesson | 7 | +10 Insight at life start | none |
| `reroll_1` | Second Glance | 9 | +1 spirit-root reroll | none |
| `reroll_2` | Third Glance | 16 | +1 spirit-root reroll | `reroll_1` |
| `origin_wanderer` | Wandering Reed | 15 | unlock origin Wandering Reed | `start_insight` |
| `origin_hermit` | Cliff Hermit | 15 | unlock origin Cliff Hermit | `start_insight` |
| `harmony_1` | Fivefold Spark | 12 | Chaotic roots gain +5% qi | `qi_1` |
| `harmony_2` | Shared Channels | 20 | Chaotic roots gain +8% qi | `harmony_1` |
| `harmony_key` | Five-Element Harmony | 32 | unlock Harmony path; `harmony_qi_mult` applies | `harmony_2` |
| `combat_hp_1` | Tempered Flesh | 6 | +6% max HP | none |
| `combat_hp_2` | Iron Marrow | 12 | +8% max HP | `combat_hp_1` |
| `combat_atk_1` | Honed Edge | 6 | +6% attack | none |
| `combat_atk_2` | Severing Intent | 12 | +8% attack | `combat_atk_1` |
| `combat_qi` | Battle Breath | 10 | +10% combat qi regen | `qi_1` |
| `guard_1` | Rooted Stance | 8 | Guard drain -10% | `combat_hp_1` |
| `parry_1` | Clear Mirror | 11 | parry window +1 tick | `combat_atk_1` |
| `dodge_1` | Reed Step | 11 | dodge cooldown -1 tick | `combat_hp_1` |
| `auto_1` | Puppet String | 14 | auto-battle efficiency 0.75 | `combat_qi` |
| `trib_1` | Thunder Ear | 10 | +4 starting Tribulation Insight | none |
| `trib_2` | Heart Lantern | 18 | Dao Heart +5 | `trib_1` |
| `alchemy_1` | Warm Furnace | 8 | toxicity decay +2 per hour | none |
| `alchemy_2` | Clean Flame | 14 | pill toxicity -2 | `alchemy_1` |
| `garden_1` | Early Sprout | 7 | herb grow time -10% | none |
| `sect_1` | Guest Token | 9 | +10 Contribution at life start | none |
| `wander_1` | Keen Eye | 8 | Wander loot +10% | none |
| `secret_1` | Realm Key | 16 | Secret Realm rest heal +10% | `combat_hp_2` |
| `lifespan_1` | Slow Hourglass | 13 | idle aging -10% | none |
| `lifespan_2` | Quiet Years | 21 | seclusion aging -10% | `lifespan_1` |
| `breath_1` | Even Ring | 7 | Breath Sync Good window +0.04 s | none |
| `karma_1` | Soft Heart | 10 | karma losses -15% | none |
| `insight_1` | Open Codex | 12 | event Insight rewards +15% | `start_insight` |

Wandering Reed: starts with Wander unlocked in Region 1 and `+20` Spirit Stones.
Cliff Hermit: `+15%` seclusion qi, `-10` starting karma.

## 13. Data shapes

Future JSON records, not created in this prompt:

- `data/realms.json`: realm id, stages[], qi_needed[], unlocks[]
- `data/techniques.json`: technique records
- `data/enemies.json`: species, element, stats, intents[]
- `data/events.json`: encounter graphs
- `data/dao_tree.json`: the 40 nodes above
- `data/tuning/*.json`: every `[T]` key named in this document

Validators in tests will keep ids unique, cross-references live, and i18n keys present.

## 14. Tutorial beats (first 10 minutes)
1. New life, spirit-root reveal, 3 rerolls.
2. Choose origin.
3. Meditate; first qi gain.
4. Breath Sync: Perfect, Good, Miss.
5. First minor breakthrough.
6. First hunt in Misty Woods.
7. Qi full at Body Tempering Peak; Awakening Rain.
8. Arrive in Qi Condensation; offline and seclusion explained in one short beat each.

## 15. Goals, rankings, and collections

These systems give the player a reason to return. None of them has a timer that blocks progress, a streak penalty, or a paid skip. Tuning lives in `data/honors.json`.

- **Next Goal.** The sim picks one next step, in this order: break through, face the tribulation, brew the gate pill or hunt for its missing ingredient, claim a waiting reward, heal an injury, explore a region never visited, learn a sect technique, equip better gear, build in the cave, hunt a foe that teaches a technique, and otherwise meditate.
- **Red dots.** A dot marks only something claimable now: a breakthrough, a gift, a mandate, a codex milestone, ripe herbs, a finished escort, or a sect technique the player can afford. Claim All takes every reward in a group.
- **Heavenly Rankings.** An offline ladder of 99 seeded cultivators plus the player. Each has a fixed power inside one realm's band. Player power comes from realm, stage, techniques, gear, and foes beaten. Passing someone earns a small ceremony. Shen Wuya stands near the top. Rankings pay nothing.
- **Collection Codex.** Techniques, enemies, herbs, artifacts, and events. Entries stay found across lives. Each category pays once at 25, 50, 75, and 100 percent.
- **Titles and seals.** Cosmetic, earned from achievements, and shown on the top bar.
- **Heavenly Gift chests.** One per realm reached, once per save. The full contents are fixed and shown before opening.
- **Mandate chest.** Each claimed mandate adds one mark. Nine marks open the chest. Marks never expire.
- **Welcome back.** Returning lists what changed: qi, years, stones, items, and finished buildings.
