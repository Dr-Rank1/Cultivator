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
