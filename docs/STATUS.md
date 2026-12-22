# Status

## Phase
Prompt 7: combat UI and feel. Training Grounds can start any duel, and the phone fight screen is playable.

## What changed
- Game hosts a live CombatSim. Cultivation ticks pause during a duel.
- Combat screen: night wash, telegraphs, Guard hold / tap Parry / swipe Dodge, technique cooldown sweeps, Auto, Pause, Flee on regular hunts.
- Training Grounds lists every enemy and boss, sorted by tier, with realm and element glyph.
- Settings: timing assist, auto-guard, reduced motion, haptics off, large text.
- Hit feedback: damage numbers, ink blots, slash shader, hit-stop, shake, haptics. Debug overlay is 5-tap and debug-only.
- Android export now requests VIBRATE.

## Next 3 tasks
1. Prompt 8: breakthroughs and tribulation.
2. Prompt 9: world, exploration and events.
3. Fold the 5-minute phone playtest notes into combat feel.

## Known issues
- `scripts/sim_balance` is still a stub.
- Adventure, Cave, Sect, and Dao stay sealed.
- The major-realm gate is a stub: Break Through reports that the Tribulation arrives in a later build.
- Qi thresholds are authored to the time targets; Prompt 14 must prove them with the balance bot.
- Windowed boots on this Intel HD 630 PC print Godot's ANGLE fallback warning. Headless boot and the phone are clean.
- Auto-battle is available from Training Grounds before Qi Condensation so duels can be checked.
