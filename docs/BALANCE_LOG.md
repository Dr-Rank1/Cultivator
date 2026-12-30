# Balance Log

Prompt 14 tuning and content fixes. Times below are from `scripts/sim_balance`.

## 2026-12-22: First bot pass
- Casual seed 1 reached Qi Condensation in 10.67 min, then stalled at the Foundation gate. The bot was not gathering, brewing, or hunting for pill mats.
- After the bot learned those commands, casual seed 1 reached Foundation in 3.92 h, Core in 11.32 h, and stalled in Core because a Secret Realm run stayed on the map.

## 2026-12-22: `qi_base_per_second` 1.00 -> 1.05
- Reason: casual Foundation median sat just above 3.75 h. Early gates stayed under 3 min and 15 min.

## 2026-12-22: `qi_base_per_second` 1.05 -> 1.09
- Reason: impatient Core and Nascent medians sat above 12.5 h and 37.5 h. Efficient later became too fast and was slowed by seclusion policy, not by dropping this value again.

## 2026-12-22: Wander skipped events and bosses
- Wander picked the highest-priority ready node. Event nodes outranked gather and hunt, then Wander returned without resolving them. Ready events froze Wander forever. Wander now ignores event and boss nodes.

## 2026-12-22: Gate cores
- `foundation_pill` needs `beast_core`. Tier 2 loot had none, so a Qi Condensation hunter could miss the mat. Added `beast_core` to tier 2.
- `core_pill` and `nascent_pill` need `jade_core` and `rime_core`. Those items never dropped. Added `jade_core` to tier 3 and boss 3, and `rime_core` to tier 4 and boss 4.

## 2026-12-22: Regular enemies tier 3 to 5
- Foundation and Nascent regulars won 0% of skilled duels. Scaled non-boss hp by 0.50, atk and intent power by 0.55, and def by 0.85. `mist_sovereign` stayed untouched.

## 2026-12-22: Twenty-life medians, seed 1
- efficient: first minor 1.67 min, Qi 9.67 min, Foundation 2.55 h, Core 9.24 h, Nascent 25.63 h
- casual: first minor 1.67 min, Qi 9.67 min, Foundation 2.67 h, Core 8.98 h, Nascent 26.46 h
- impatient: first minor 1.67 min, Qi 9.67 min, Foundation 2.67 h, Core 9.08 h, Nascent 25.68 h
- combat regulars 1.000 in every realm; `mist_sovereign` naive 0.000 / skilled 0.432 / auto 0.434
- Foundation tribulation prepared 0.731, naive 0.279
- offline ratio 0.420
- roots 0.040 / 0.175 / 0.383 / 0.403

## 2026-12-23: Five-hundred-life contracts, seed 1
Each style ran `--runs 500` alone. Combat, offline, and root samples reprinted the same bands after every style.

| Style | first minor | Qi | Foundation | Core | Nascent | lifespan left | stones/hour | nascent | soft-locks |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| efficient | 1.67 min | 9.67 min | 2.56 h | 8.62 h | 24.09 h | 590.88 | 959.42 | 500/500 | 0 |
| casual | 1.67 min | 9.67 min | 2.69 h | 9.03 h | 25.54 h | 618.33 | 1189.96 | 500/500 | 0 |
| impatient | 1.67 min | 9.67 min | 2.69 h | 8.95 h | 25.22 h | 640.81 | 1188.45 | 500/500 | 0 |

Shared samples:
- `p_regular` 1.000 in every v1 realm
- `mist_sovereign` naive 0.000 / skilled 0.432 / auto 0.434
- Foundation tribulation prepared 0.731, naive 0.279
- offline ratio 0.420
- roots 0.040 / 0.175 / 0.383 / 0.403

## 2026-12-23: Soft-lock sweep
- `--runs 1 --styles efficient --seed 1 --soft 2000` finished with `soft_sweep runs=2000 locks=0`.

## 2026-12-30: Reachable content, scaled HP, and drops
The bot now uses the automatic loadout for its realm. This first table predates the Core Formation change below. Each life takes about 13 s, so these are short samples.

| Style | seed | first minor | Qi | Foundation | Core | Nascent | lifespan left | stones/hour | nascent | soft-locks |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| efficient | 1 | 1.67 min | 9.67 min | 2.53 h | 8.34 h | 22.51 h | 605.18 | 951.46 | 8/8 | 0 |
| casual | 1 | 1.67 min | 9.67 min | 2.62 h | 8.65 h | 24.84 h | 624.43 | 1186.51 | 8/8 | 0 |
| impatient | 1 | 1.67 min | 9.67 min | 2.69 h | 8.84 h | 26.61 h | 631.86 | 1200.79 | 8/8 | 0 |
| efficient | 100 | 1.67 min | 9.67 min | 2.53 h | 10.15 h | 25.04 h | 582.64 | 957.31 | 10/10 | 0 |
| efficient | 200 | 1.67 min | 9.67 min | 2.50 h | 8.23 h | 22.19 h | 608.27 | 963.73 | 10/10 | 0 |

Shared samples are unchanged: `p_regular` 1.000, `mist_sovereign` 0.000 / 0.432 / 0.434, tribulation 0.731 / 0.279, offline 0.420.

Bosses and rivals, 300 runs each, seed 1, the four starter techniques, `manual_optimal`. Prepared means 1.3x HP and attack.

| Boss | Realm | First attempt | Prepared | Auto |
| --- | --- | --- | --- | --- |
| `mist_sovereign` | `body_tempering` | 0.42 | 1.00 | 0.43 |
| `peak_tyrant` | `qi_condensation` | 0.42 | 1.00 | 0.69 |
| `azure_rival` | `foundation` | 0.49 | 1.00 | 0.81 |
| `jade_rival` | `foundation` | 0.53 | 1.00 | 0.63 |
| `iron_rival` | `foundation` | 0.59 | 1.00 | 0.01 |
| `mistveil_matriarch` | `body_tempering` | 0.43 | 1.00 | 0.36 |
| `gale_roc` | `qi_condensation` | 0.45 | 1.00 | 0.84 |
| `canyon_iron_tyrant` | `foundation` | 0.48 | 1.00 | 0.01 |
| `blackwind_reaver` | `foundation` | 0.42 | 1.00 | 0.84 |
| `jade_abyss_warden` | `core_formation` | 0.41 | 1.00 | 0.35 |
| `sunken_choir` | `core_formation` | 0.45 | 1.00 | 0.36 |
| `frostpeak_remnant` | `nascent_soul` | 0.47 | 1.00 | 0.00 |
| `rime_regent` | `nascent_soul` | 0.55 | 1.00 | 0.24 |

Secret Realm foes are now normalized to the runner's realm. Tier multipliers: 0.97, 1.09, 1.19. Player multipliers: HP 1.6, attack 1.3.

The seed 200 sample fell below the 22.5 h floor. A further 36 efficient lives (seeds 300-311, 400-411, 500-511) had a median of 23.06 h.

## 2026-12-30: Core Formation stage costs raised 15%
`qi_needed` for `core_formation` went from 40000, 50000, 60000, 70000 to 46000, 58000, 69000, 80000 (sum 220000 to 253000). `gate_qi` stays 80000. The same bot then measured:

| Style | seeds | Foundation | Core | Nascent | lifespan left | stones/hour | nascent | soft-locks |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| efficient | 300-311, 400-411 | 2.54 h | 8.56 h | 26.33 h | 570 | 974 | 24/24 | 0 |
| casual | 1-12 | 2.66 h | 8.86 h | 26.29 h | 612 | 1194 | 12/12 | 0 |
| impatient | 1-12 | 2.65 h | 8.79 h | 25.44 h | 639 | 1202 | 12/12 | 0 |

## 2026-12-30: Tribulation pills and insight
A breakthrough pill now raises the chance to ascend by 0.06, and each point of Tribulation Insight by 0.01, up to 0.95. Every 5 insight also adds one tick to the guard window. The prepared Foundation rate rose from 0.731 to 0.792. The unprepared rate is unchanged.

## 2026-12-30: Slower wind-ups for the earth bosses
Auto-battle guards for the last 6 ticks of every wind-up. The earth bosses attacked often, so guarding drained the qi that auto-battle needed for techniques. Removing shields and stagger did not help. Each wind-up of these three bosses is now 1.4 times as long (8, 11, 12, 14, 17 ticks became 11, 15, 17, 20, 24), and HP and attack were refitted.

| Boss | HP | Attack | First attempt | Prepared | Auto |
| --- | --- | --- | --- | --- | --- |
| `iron_rival` | 702 to 669 | 13 | 0.52 | 1.00 | 0.41 |
| `canyon_iron_tyrant` | 683 to 644 | 13 | 0.52 | 1.00 | 0.44 |
| `frostpeak_remnant` | 1703 to 1519 | 13 to 16 | 0.54 | 1.00 | 0.34 |

Measured as before: 300 runs, seed 1, the four starter techniques. With the automatic loadout for the boss's realm, the first-attempt rate rose from 0.15, 0.12, and 0.04 to 0.57, 0.57, and 0.61. Auto-battle with that loadout still wins only 0.05, 0.05, and 0.00. `canyon_iron_tyrant` is also a Secret Realm boss. Over 200 runs, tier 3 moved from 0.385 to 0.400 and tiers 1 and 2 did not change.

## 2026-12-30: Six hundred lives after the tribulation change
Each style played seeds 1-200, the sample size `docs/BALANCE_TARGETS.md` asks for. The lives ran in `scripts/sim_balance` worker processes, and the same contract checks judged the rows. Every contract passed.

| Style | first minor | Qi | Foundation | Core | Nascent | lifespan left | stones/hour | nascent | soft-locks | worst rank |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| efficient | 1.67 min | 9.67 min | 2.46 h | 8.40 h | 24.39 h | 586.63 | 972.85 | 200/200 | 0 | 9 |
| casual | 1.67 min | 9.67 min | 2.58 h | 8.83 h | 25.77 h | 615.61 | 1204.47 | 200/200 | 0 | 9 |
| impatient | 1.67 min | 9.67 min | 2.61 h | 8.84 h | 25.86 h | 635.96 | 1204.95 | 200/200 | 0 | 10 |

The middle 80% of lives reached Nascent Soul in 23.8-31.8 h (efficient), 25.1-33.1 h (casual), and 25.2-33.6 h (impatient). About 86% of tribulation attempts succeeded. The slow tail comes from failed attempts, since a wound sets the player back one stage.

Shared samples:
- `p_regular` 1.000 in every v1 realm
- `mist_sovereign` naive 0.000 / skilled 0.432 / auto 0.434
- Foundation tribulation prepared 0.792, naive 0.279
- offline ratio 0.420
- roots 0.040 / 0.175 / 0.383 / 0.403

## 2026-12-30: Auto-battle holds the resonance chain
With five or more techniques, auto-battle casts the strongest ready link of the chain and waits up to 20 ticks for the next one. Four-technique loadouts play as before, so the `mist_sovereign` contract and the starter-loadout table above are unchanged.

Automatic loadout for the boss's realm, 200 runs, seed 1. Bosses not listed were already at 0.96 or higher and did not drop.

| Boss | Skilled | Auto before | Auto after |
| --- | --- | --- | --- |
| `iron_rival` | 0.58 | 0.04 | 0.43 |
| `canyon_iron_tyrant` | 0.58 | 0.04 | 0.43 |
| `jade_rival` | 1.00 | 0.89 | 0.96 |
| `jade_abyss_warden` | 1.00 | 0.31 | 0.86 |
| `sunken_choir` | 1.00 | 0.38 | 1.00 |
| `frostpeak_remnant` | 0.62 | 0.00 | 0.68 |

Across 44 boss and loadout pairings, one lost more than 0.10 (1.00 to 0.88). Auto-battle still beats every regular enemy, about 0.1 s slower on average. Four casual and impatient lives ended in exactly the same state as before.

## 2026-12-30: Secret Realms tuned for the real loadout
The Secret Realm bot fought with the four starter techniques. Every Core Formation player also has `cloud_slash` and `jade_tide`. With those six and the old auto-battle, 80 runs cleared 1.00, 0.93, and 0.63 of tiers 1 to 3. The bot now uses the automatic Core Formation loadout, and the tier multipliers rose from 0.97, 1.09, 1.19 to 1.20, 1.32, 1.39.

| Tier | Target | Seeds 1-200 | Seeds 1000-1199 |
| --- | --- | --- | --- |
| 1 | 0.85 | 0.845 | 0.825 |
| 2 | 0.60 | 0.620 | 0.550 |
| 3 | 0.35 | 0.360 | 0.330 |

## 2026-12-30: Later bosses tuned for the real loadout
The eleven bosses and rivals after Body Tempering were tuned against the four starter techniques. They are now tuned against the techniques every player of that realm carries: the starters plus `cloud_slash`, `jade_tide` from Core Formation, and `rime_spear` at Nascent Soul. The player wears no artifacts.

With five or more techniques, `manual_optimal` now casts like auto-battle and guards an enemy basic attack that lands in the last 6 ticks of a wind-up. The old casting was weaker than auto-battle against most of these bosses. Four-technique loadouts and `mist_sovereign` are unchanged.

`jade_abyss_warden` and `rime_regent` wind up 1.4 times as long. 300 runs, seed 1. "Check" repeats the first attempt on seeds 10001-10300. Prepared means 1.3x HP and attack.

| Boss | HP | Attack | First attempt | Check | Prepared | Auto | Prepared auto |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `peak_tyrant` | 184 to 266 | 13 to 11 | 0.51 | 0.51 | 1.00 | 0.23 | 0.97 |
| `gale_roc` | 183 to 266 | 13 to 11 | 0.56 | 0.54 | 1.00 | 0.33 | 0.97 |
| `azure_rival` | 271 to 432 | 13 to 11 | 0.56 | 0.54 | 1.00 | 0.30 | 0.97 |
| `jade_rival` | 410 to 524 | 15 to 13 | 0.52 | 0.54 | 1.00 | 0.00 | 0.61 |
| `iron_rival` | 669 to 726 | 13 to 17 | 0.51 | 0.54 | 1.00 | 0.00 | 0.76 |
| `canyon_iron_tyrant` | 644 to 697 | 13 to 17 | 0.51 | 0.54 | 1.00 | 0.00 | 0.78 |
| `blackwind_reaver` | 301 to 416 | 13 to 11 | 0.56 | 0.54 | 1.00 | 0.23 | 0.89 |
| `jade_abyss_warden` | 736 to 971 | 13 | 0.53 | 0.54 | 1.00 | 0.00 | 0.72 |
| `sunken_choir` | 741 to 971 | 13 | 0.47 | 0.44 | 1.00 | 0.00 | 0.39 |
| `frostpeak_remnant` | 1519 to 1745 | 16 to 18 | 0.54 | 0.57 | 1.00 | 0.00 | 0.74 |
| `rime_regent` | 1055 to 1443 | 20 | 0.53 | 0.52 | 1.00 | 0.00 | 1.00 |

Outcomes are steep. A 5% change in boss HP can move the win rate by more than 0.4, and skilled play beats bosses about 11-19% tougher than auto-battle can. Changing attack, wind-ups, or move power did not close that gap for the water, fire, and earth bosses.

Simulated lives that leave Wander on reach Core Formation with enough artifacts for 1.42x HP and 2.0x attack. With that gear, skilled play wins 1.00 of later boss fights from Foundation on. Lives without Wander carried almost no artifacts.

All 60 regular enemies fall to skilled play with the realm loadout. Four efficient lives passed every contract.

Secret Realm `boss_hp` went from 1.0 to 0.96 and the tier 2 multiplier from 1.32 to 1.33.

| Tier | Target | Seeds 1-200 | Seeds 1000-1199 |
| --- | --- | --- | --- |
| 1 | 0.85 | 0.850 | 0.815 |
| 2 | 0.60 | 0.650 | 0.545 |
| 3 | 0.35 | 0.355 | 0.325 |
