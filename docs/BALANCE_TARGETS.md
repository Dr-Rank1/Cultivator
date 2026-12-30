# Balance Targets

Numeric contracts for the Prompt 14 balance bot. Each contract is a testable inequality.

Default bot profile unless a line says otherwise:
- Mixed spirit root
- Orphan origin
- No Dao Tree nodes
- Mixed play: meditation, Breath Sync at a 50% Perfect / 35% Good / 15% Miss mix, hunts when qi is not the bottleneck
- Median of 200 seeded lives

Tolerance is ±25% on time targets. Rates use the stated floors and bands.

## Progression time

Let `t_first_minor` be real minutes from new life to the first Body Tempering minor breakthrough.
Let `t_qi` be real minutes from new life to entering Qi Condensation.
Let `t_foundation` be real hours from new life to entering Foundation Establishment.
Let `t_core` be real hours from new life to entering Core Formation.
Let `t_nascent` be real hours from new life to entering Nascent Soul.

```
t_first_minor < 3.0
t_qi < 15.0
2.0 * 0.75 <= t_foundation <= 3.0 * 1.25
10.0 * 0.75 <= t_core <= 10.0 * 1.25
30.0 * 0.75 <= t_nascent <= 30.0 * 1.25
```

Which is:

```
t_first_minor < 3.0
t_qi < 15.0
1.5 <= t_foundation <= 3.75
7.5 <= t_core <= 12.5
22.5 <= t_nascent <= 37.5
```

Chosen reincarnation becomes available at Core Formation. The recommended first reincarnation window is:

```
12.0 <= t_first_reincarnation_recommended <= 20.0
```

The bot records the hour at which a median Core Formation life has enough leftover lifespan and Insight to reincarnate without blocking Nascent Soul. That hour must fall in 12-20.

## Combat

For each v1 realm `R`, let `p_regular(R)` be the win rate of a median-power player of realm `R` against that realm's regular enemies.
Let `p_boss_first(R)` be the first-attempt win rate against that realm's boss.
Let `p_boss_prep(R)` be the win rate after reasonable preparation: realm-appropriate pills, one repair of injuries, and a prepared technique loadout.

```
p_regular(R) >= 0.90
0.40 <= p_boss_first(R) <= 0.60
p_boss_prep(R) >= 0.85
```

After Body Tempering, bosses and rivals are measured with `manual_optimal` and the techniques every player of that realm carries, without artifacts. Preparation is `[T] prepared_stat_mult = 1.3` times HP and attack. `scripts/sim_duel <boss> --policy manual_optimal [--prepared]` measures one boss. Over 300 runs on 2026-12-30, the eleven later bosses measured 0.47-0.56 on the first attempt and 1.00 prepared.

Prompt 6 also requires, for the first boss:
- naive loadout loses at least 70% of 2000 runs
- `manual_optimal` wins 40-60%
- `auto` wins 25-45%

Prompt 6 measured `mist_sovereign` over 2000 runs, seed 1, default loadout `basic_strike,cinder_palm,stone_fist,iron_needle` except the naive row, which uses `basic_strike`:

```
naive win_rate = 0.0000          (loss 100%, floor 70%)
manual_optimal win_rate = 0.4400 (band 0.40-0.60)
auto win_rate = 0.4360           (band 0.25-0.45)
```

The same seed-1 run printed median duration 41 / 67 / 61 ticks and median damage 70.20 / 69.60 / 69.36. Seeds 42 and 99 stayed inside the same bands. `player_hp` 65-68 is a plateau; 69 lifts auto above 0.45.

## Tribulation

Prompt 8 requires a median-power prepared player to ascend 70-85% of the time, and an unprepared player 25-40%. Measured on Qi Condensation to Foundation, 2000 runs, seed 1:

```
prepared manual_optimal ascend_rate = 0.7920
unprepared naive ascend_rate = 0.2785
```

Awakening Rain, same seed and run count: prepared `manual_optimal` 1.0000, unprepared `naive` 0.3770. The first gate is a hand-played skill check; the three-act gate carries the Heart Demon bands.

## Offline

Let `q_off_8h` be qi gained from 8 hours offline on default meditation plus Wander.
Let `q_act_8h` be qi gained from 8 hours of the mixed active profile.

```
0.35 <= q_off_8h / q_act_8h <= 0.50
```

Seclusion is stronger and separately capped. It is not the default offline path used in this contract.

## Soft-lock and unlocks

```
nothing_required_before_realm_unlock == true
exists_progress_action_in_every_reachable_state == true
```

The bot must never reach a state with no legal progress action: meditate, hunt, gather, craft a currently unlocked recipe, break through, or reincarnate / Karmic Return.

Lifespan death before Core Formation must resolve to Karmic Return. Lifespan death at or after Core Formation must resolve to reincarnation. Neither path may delete the save.

## Spirit roots

Over 100000 seeded rolls:

```
abs(rate_heavenly - 0.04) <= 0.01
abs(rate_true - 0.18) <= 0.01
abs(rate_mixed - 0.38) <= 0.01
abs(rate_chaotic - 0.40) <= 0.01
```

## Lifespan survival

A median mixed life that reaches Nascent Soul must still have remaining lifespan:

```
lifespan_remaining_at_nascent > 0
```

A Body Tempering life that only meditates must not die of old age before the 15-minute Qi Condensation gate.

## Auto-battle

```
auto_battle_efficiency ~= 0.70
```

Measured as auto win-rate or time-to-kill against the same regular enemies, within 0.05 of 0.70 relative to skilled manual play.

## Secret Realms

Median Core Formation bot, 200 runs, seed 1, auto combat with the automatic Core Formation loadout, highest attack-plus-HP relic:

```
tier 1 win_rate = 0.8500    median_s = 347.9    target 0.85, 300-480 s
tier 2 win_rate = 0.6500    median_s = 349.7    target 0.60, 300-480 s
tier 3 win_rate = 0.3550    median_s = 340.5    target 0.35, 300-480 s
```

`scripts/sim_realm` fails if a win rate misses its target by more than 0.12, or if median duration leaves 300-480 seconds.

## Measurement notes
- Qi and currencies are 64-bit floats.
- The bot uses the same sim, Rng, and Clock as tests.
- If a time target misses after Prompt 14, change `[T]` defaults in the GDD and `data/tuning/`, then rerun. Do not special-case the bot.

## Gifts, codex, and mandate chest

Rewards from these systems are small and mostly one-time. The balance bot claims each as soon as it opens, and every time contract above still applies.

```
one_time_reward_stones <= 400
mandate_chest_stones_per_day <= 10
reward_tables_hold_no_gate_pills_or_insight == true
ranking_at_start >= 90
ranking_at_nascent <= 25
```

600 lives (200 per style, seeds 1-200, 2026-12-30) passed every contract: `t_nascent` medians of 24.39 to 25.86 h, and a worst rank of 10 at Nascent Soul.
