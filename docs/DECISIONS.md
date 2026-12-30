# Decisions

## 2026-12-22: Engine and content defaults
- Godot 4.7.x (pinned 4.7.2), not 4.8, until the first 4.8 patch and addon confirmation.
- GDScript only. No C#.
- Compatibility renderer (OpenGL ES) for budget Android phones.
- All content and tuning live in JSON under `data/`.
- Simulation and UI stay split: `sim/` has no nodes; `ui/` sends Commands.
- GUT is the test framework. gdUnit4 is skipped because headless support is weaker for this pack.

## 2026-12-22: Android NDK
- Godot 4.7 docs list NDK 28.1.13356709. This machine already had 28.2.13676358, so the second NDK was not installed while free disk was tight. Default APK export does not compile native code.

## 2026-12-22: MCP server
- Use `godot-mcp-runtime@4.0.1` (exact pin). It can execute arbitrary GDScript with the user account and must only be pointed at this project.

## 2026-12-22: Design bible locks
- Ship as Ninefold Ascension. Keep the GitHub repo name Cultivator.
- Keep the brief place and sect names. Ban only names taken from existing novels or games.
- New lives get 3 free spirit-root rerolls.
- An element counts toward the spirit root when its weight is 20 or higher.
- Lifespan clock stays at about one in-game month per real minute of active play. Realm extensions keep a 30-hour Nascent Soul path survivable.

## 2026-12-22: Design bible resolutions
- Body Tempering ending and Qi Condensation reached are the same gate, under 15 minutes. First minor breakthrough stays under 3 minutes.
- Heavenly root: exactly one element at 90 or more, and that element is the only one at 20 or more. True / Mixed / Chaotic follow present-element counts 2 / 3 / 4-or-5.
- Spirit roots roll a tier first (4 / 18 / 38 / 40), then assign weights that match the tier. Uniform independent weights cannot hit those rates.
- Chosen reincarnation unlocks at Core Formation. Lifespan death before that uses Karmic Return so the game cannot soft-lock.
- Aging: active 1 month per real minute, idle 1 month per 4 real minutes, seclusion 1 month per 20 real seconds. Body Tempering active play ages at the idle rate.
- Starting lifespan 80 years. Realm adds: 40 / 80 / 120 / 200 / 300.
- Guard still cuts damage by 60%. Drain starts at 4% max qi per second.
- Parry succeeds on the impact tick or the 2 ticks before it.
- Dodge negates single-target hits only, 5-tick cooldown. Area attacks must be guarded or parried.
- Default offline uses meditation plus Wander at 42% efficiency. Seclusion is the stronger closed-door path, cap 8 hours, 24 after the Dao Tree node.
- Origins: Orphan gets Insight events; Sect Disciple starts with a basic technique and a sect contact; Merchant's Heir starts with stones and herbs; Fallen Noble starts stronger with worse karma events.
- Auto-battle casts from a priority list and may Guard. It never Parries or Dodges. Target efficiency 70%.
- Dao Tree has 40 nodes covering qi, offline cap, starts, origins, Harmony, seclusion, rerolls and combat assists.
- Art identity is ink-wash on warm paper, with color-plus-shape element coding and one style-lock paragraph.

## 2026-12-22: Prompt 4 architecture and saves
- GUT 9.7.1 is vendored under `addons/gut`. gdtoolkit 4.8.0 runs gdformat and gdlint. Dialogue Manager stays uninstalled.
- Save files store `payload` as a canonical JSON string and hash that exact string with SHA-256. Hashing a re-parsed Dictionary failed because JSON turns ints into floats.
- Offline elapsed time uses unix timestamps so a time-zone change is not treated as tampering. A clock that moves backwards grants 0. A jump past the cap is clamped.
- `SceneTree.quit()` does not send `WM_CLOSE_REQUEST`, so Game saves on `NOTIFICATION_EXIT_TREE`. Pause, focus-out, window close, and Android back still save immediately.
- A corrupt primary is deleted instead of rotated into backup 1, so the last good backups stay intact.
- Android export excludes `addons/gut` and `tests`. `project.godot` registers `res://i18n/strings.en.translation`, and the APK also packs `*.csv` so the runtime catalog can load.

## 2026-12-22: Prompt 5 cultivation loop
- Breath combo bonus is a multiplier: `base * (1 + combo * 0.01)`. The GDD says each stack adds 0.01 to that tap's bonus; treating 0.01 as extra qi would be invisible next to an 8 qi Perfect.
- `LifeFlow.assign_name` is the command helper. GDScript already owns `set_name` on Object, so a one-argument `set_name` on the helper failed at runtime.
- Save version stays 1. New life fields default in `from_dict`, so Prompt 4 saves still load and open the new-life screen.
- UI fonts are Source Sans 3 and Cormorant Garamond, both SIL OFL 1.1. Licenses and credits live in `CREDITS.md` and `assets/fonts/`.
- Seclusion stays locked until Qi Condensation. The button is disabled and the reason is shown.
- Offline summary shows elapsed time in seconds through NumberFormat.

## 2026-12-22: Prompt 6 combat sim
- Enemy basics use `enemy_basic_power`. Sharing the player basic made first-boss tuning move both sides at once.
- Parry only answers a telegraphed intent. Basics still land, so Guard and fight length stay relevant.
- Intent choice is a priority-weighted pick through the injected Rng. A fixed highest-priority intent made every seed identical.
- Auto-battle Guards only in the last `auto_guard_telegraph_ticks`, casts in generating order when it can, and never Parries or Dodges. Guarding the whole wind-up starved qi and stalled the kill.
- First-boss bands use `player_hp` 67 and `enemy_basic_power` 20. HP 65-68 holds the Prompt 6 rates; 69 pushes auto over 45%.

## 2026-12-22: Prompt 7 combat UI
- Timing assist widens parry and dodge by `timing_assist_parry_bonus` and `timing_assist_dodge_bonus` in `data/tuning/combat.json`.
- Combat buttons use paper fills on the night wash. Ink fills disappeared against `#243038`.
- Training Grounds sorts by tier and prints the realm, so a Body Tempering life does not open on a Foundation hunt.
- Auto-battle is reachable from Training Grounds before Qi Condensation. The GDD unlock stays for the later adventure loop.
- The debug overlay counts `InputEventScreenTouch` only. Android also emits mouse events, and counting both closed the overlay on the fifth tap.
- Android export sets `permissions/vibrate=true` so hit and parry haptics can run.

## 2026-12-22: Prompt 8 tribulation
- Save version stays 1. Dao Heart, injury, stub consumables, Tribulation Insight, and the live tribulation snapshot default in `from_dict`.
- Body Tempering to Qi Condensation needs no pill. Later gates need the realm pill or the GDD Insight threshold.
- Heart Demon checks use the GDD formula. A choice whose karma sign matches current karma adds the authored bonus, then the result still clamps to 0.15-0.90.
- Guard windows scale with Dao Heart, talismans, artifacts, and timing assist. A guard lasts that many ticks, so a long telegraph must be answered late.
- Difficulty tiers are a seeded weighted pick, 5/4/4 for gentle/steady/harsh. Gentle telegraphs fit the unprepared window; later tiers do not, so a naive early guard fails them.
- Full-tribulation score is 15 from Act I, 19 per Heart Demon check, and 15 or 10 from Absorption. Two checks wound a perfect Act I and III; three checks ascend.
- Awakening Rain scores 34 per guarded wave. Three waves ascend; two waves wound.
- Pill, talisman, and artifact counts are stubs until Prompt 10. Debug Foundation jump grants a foundation pill and a talisman.
- Official 2000-run bands are measured on Qi Condensation to Foundation. Awakening Rain is a skill check: `manual_optimal` can clear every seed.

## 2026-12-22: Prompt 9 world and events
- Dialogue Manager 4.2.0 is the Godot 4.7 pin. v4.3.0 targets Godot 4.8 and was not used.
- The plugin stays enabled for `.dialogue` import. `DialogueManager` is not an autoload, so the six-singleton cap holds. UI hosts the manager node and it registers the engine singleton.
- Dialogue may call only `EventAPI` methods. `validate_member_access` blocks autoload and class access at runtime, and `EventGraph` rejects other mutations in data.
- Save version stays 1. Flags, bestiary, cooldowns, Wander, and known techniques default in `from_dict`.
- Region bosses use the existing combat ids `mist_sovereign` and `peak_tyrant`.
- Wander auto-resolves hunts, gathers, and treasures. Events and bosses stop Wander so those stay hand-played.
- Event text lives in `i18n/strings.csv` and `.dialogue` lines carry `[ID:]` keys.

## 2026-12-22: Prompt 10 items, alchemy, and artifacts
- Save version is 2. Version 1 herbs, foundation pills, and talismans migrate into inventory stacks.
- One ModifierStack is the source of truth for qi gain, combat stats, and cooldowns. UI and tests read `explain(stat)`.
- The furnace ticks with applied game seconds, so a brew finishes during offline catch-up.
- Alchemy unlocks at Qi Condensation. Debug Foundation also sets `alchemy_unlocked` so the sheet can be checked early.
- Region 2 gather grants cloudmoss, which is the Qi Pill reagent, so a new Qi Condensation life can brew there.
- Well Cache grants Iron Saber once. Comparison deltas are attack, HP, qi, and cooldown, not qi alone, because many early artifacts do not change qi.
- Toxicity warning fires when the next pill would push toxicity past 50. Injury risk stays on the GDD threshold of 70.

## 2026-12-22: Prompt 11 Cave Dwelling and sects
- Save version is 3. Version 2 lives migrate with empty cave ranks, an empty queue, and no sect.
- Cave and sects unlock at Foundation Establishment. Time-gates speed optional paths only.
- First-rank cave builds finish in 22 seconds so a phone close-and-reopen check is practical. Later ranks use the authored times in `data/tuning/cave.json`.
- Construction, garden growth, furnace slots, forge refine, and library mastery all tick with applied game seconds, including offline catch-up.
- Cave and sect commands persist immediately, because a 30-second autosave would lose a build started just before the app closed.
- Resume and focus-in apply offline catch-up. If a build finished while away, the offline overlay includes the construction line.
- All cave and sect bonuses go through ModifierStack. Spirit Array adds 0.05 qi per rank, max 10.
- Leaving a sect spends 20% of stones, sets contribution to 0, and keeps learned techniques.
- Combat shows four technique buttons. Extra known techniques replace the last slot with the newest extra.
- Dao stays sealed until Prompt 13.

## 2026-12-22: Prompt 12 Secret Realms
- Save version is 4. Version 3 lives migrate with empty `realm_run`, `dao_insight` 0, and `realm_tier_cleared` 0.
- Secret Realms unlock at Core Formation. Tiers 2 and 3 unlock by clearing the previous tier.
- Relic bonuses multiply, then clamp to the caps in `data/tuning/secret.json`. Matching the primary spirit-root element adds 4% attack. Three relics sharing a tag add 8% attack.
- Realm commands persist immediately, the same way cave and sect commands do.
- Abandoning a run keeps 50% of marks and scales Insight, Dao Insight, and spirit ore by floors cleared over 12.
- Bot duration counts fight ticks plus 22 seconds per floor and 12 seconds per relic choice, so a median run lands in the 5-8 minute band.
- Pause, focus-out, close, and Back now write the save. The old pause helper returned before `write_state`.
- `scripts/test` imports only when the class cache is missing or older than a watched script. Lint still always imports.

## 2026-12-22: Prompt 13 reincarnation and the long game
- Save version is 5. Version 4 lives migrate with empty Dao Tree, achievements, mandates, tutorial, and last-life fields.
- Chosen reincarnation unlocks at Core Formation. Lifespan death before that still uses Karmic Return and keeps meta.
- Dao Insight uses `realm_order + 1` because realm order is 0-based. Core Formation stage 1 has 23 stages cleared.
- Respec refunds every spent Dao Insight point. Achievement stone rewards are extra grants, not reincarnation minting.
- Mandate day keys use unix time plus the local timezone offset. A clock that moves backward does not open a new day.
- Wandering Reed and Cliff Hermit stay sealed until their Dao Tree nodes. Hermit seclusion qi is 15% stronger.
- ContentDB keeps new catalogs as public dictionaries so the class stays under the 20 public-method cap.
- Tapping a Dao node spends insight immediately. The Inscribe button remains for the same action.
- The new-life screen scrolls on short phones so Begin this life stays reachable. Settings pins Continue under the scroll.

## 2026-12-23: Prompt 14 content scale and balance bot
- Wander still auto-resolves hunts, gathers, and treasures. It now skips event and boss nodes instead of stopping, because a ready event froze Wander forever.
- Gate pills need cores that earlier loot tables never dropped. `beast_core`, `jade_core`, and `rime_core` now appear on the matching hunt and boss tables.
- Later regular enemies were unwinnable for a median loadout. Non-boss tier 3 to 5 stats were scaled down. `mist_sovereign` stayed on the Prompt 6 bands.
- `qi_base_per_second` is 1.09 so all three bot styles land inside the Foundation, Core, and Nascent time bands.
- The contract bot uses mixed root, Orphan, and no Dao Tree. If three rerolls miss mixed, the bot sets mixed so the default profile stays comparable.
- `scripts/sim_balance` defaults to 20 lives for a quick check. The Prompt 14 evidence runs used `--runs 500` per style and `--soft 2000`.
- The GUT balance test stops a casual bot at Qi Condensation so `scripts/test` stays inside the 20 s budget. Full 500-life contracts stay in `scripts/sim_balance`.

## 2026-12-23: Prompt 15 art pass, still open
- The shown style board is the working style lock. Scale generation continued after that board was reviewed.
- Safe-area margins apply only to window edges that lie on the current screen. A desktop window taller than the monitor must not treat the off-screen remainder as a phone inset.
- One Ink effects toggle, plus Reduced Motion, turns off grain, mist, parallax drift, tab wipes, and seal stamps. Separate per-shader toggles would crowd Settings.
- The style-board UI frame is a collage, so the panel 9-slice is a single cropped brush card. Buttons stay flat ink fills so labels remain readable at 96 px.
- Missing enemy portraits still fall back to the mist fox until those paintings exist. That fallback is temporary and Prompt 15 stays open.
- Monetization stays skipped. The game remains offline and ad-free unless a later request asks for revenue.

## 2026-12-23: Prompt 16 started, device checks still open
- The game stays portrait-only. `display/window/handheld/orientation` is portrait, and landscape layouts are out of scope.
- Large text is 150 percent, matching the Prompt 16 ceiling. Jade text darkened from `#3F7A62` to `#386E58` so jade labels clear 4.5:1 on paper.
- Idle screens run at 30 fps with low-processor mode. Combat returns to 60 fps.
- Copy diagnostics includes the app version, Godot version, life seed, and the last 200 engine log lines. It does not add the cultivator name.
- Android Back no longer quits immediately. `quit_on_go_back` is false. Back closes the top sheet, then returns to Cultivate, then asks before leaving. Tribulation, dialogue, and death hold the back press so a trial or event is not abandoned by accident.

## 2026-12-23: Phone look check and install size
- Combat and tribulation text on the mist wash uses ink. Paper, mist, and gold labels failed contrast on the light mountain art even though the night color sits underneath.
- The Android export excludes `*.jpg` and `assets/style_board/*`. Runtime art already loads the matching webp, and the duplicate jpg imports had pushed the debug APK to about 161 MB.
- Cold start on the debug build was 6.4 s because the shell built every tab and sheet at boot. Those screens now open on first use. Five later samples had a 2.77 s median, and one sample was still 3.17 s.
- Bag, Alchemy, and Artifacts use a 140 px bottom margin so Close stays above the tab bar on the phone.
- The second monkey screen size stays open until the 720x1280 emulator finishes a 30-minute run. CPH2375 still rejects `wm size` without WRITE_SECURE_SETTINGS.
- `ui/app_shell.gd` stays under 300 lines by handing first-time screen creation to `ShellBoot`. Boot still builds new life, Cultivate, the tab bar, death, the offline sheet, the toast, and the tutorial.
- TalkBack stays unchecked. CPH2375 has TalkBack installed, but adb cannot enable it without WRITE_SECURE_SETTINGS. Controls now set `accessibility_name`, and the dump without TalkBack still showed no control names. Screen-reader support is not claimed.
- Game audio already pauses when Android backgrounds the app and resumes on return. That was measured on CPH2375. A real call interruption is still open.
- `dumpsys battery unplug` made the phone report USB power off, but the battery status stayed full. That is not a drain measurement, so the 30-minute idle drain stays open.
- Nearly full storage was not tested on the phone. Filling the user's device is not an acceptable check. Save writes already keep the previous file when a rename fails, and `tests/test_save.gd` covers that.

## 2026-12-30: Combat look and phone reinstall
- Combat portraits were 160 px and stacked, so the cultivator painting read as a hall crop. They are now 280x360 and side by side, with the full painting kept in frame.
- Brook Crab and the other early hunts used intent ids with no English string, so the telegraph printed `intent.strike`. The content validator now requires an `intent.*` key for every enemy intent.
- The phone package was missing on 30 Dec. Reinstalling the debug APK did not restore the earlier life. Look checks after that used a new life.
- A Google APIs x86_64 system image was downloaded to D: for a second screen size. It is not on C:.
- The emulator needs `-gpu host`. SwiftShader could not link Godot's canvas shaders. With the host GPU, the 720x1280 new-life screen and Cultivate rendered.
- Godot 4.7.2 shipped on 18 August 2026. Android AccessKit support merged on 26 September 2026. TalkBack on the emulator did not see named controls, so screen-reader support stays unclaimed on this pinned engine.
- `DiskSaveFs.write_text` now returns false when `store_string` or the following flush fails. A full disk must not look like a successful save.

## 2026-12-30: Prompt 16 close-out
- Cold start: later samples on CPH2375 on 30 Dec were 2.6 to 3.0 s. The first launch after an install is slower (3.24, 3.43, and 4.67 s), likely from one-time install and cache work. This is accepted for the debug build and should be remeasured on the release build.
- Battery: the 30-minute idle drain is not measured. The only phone charges over USB while attached, and the emulator battery is simulated. It needs wireless adb or a manual 30-minute session with the cable out.
- The monkey runs on the device under `tools/monkey_guard.sh`, which survives adb restarts and brings the game back if it exits. Its default is now 34000 events because 28000 took only 29 minutes.
- Call interruption and nearly full storage were tested on the emulator so the user's phone was neither called nor filled.
- Textures stay lossless. VRAM compression can blur fine ink lines and often makes the download larger. Lossless costs 66 MB today, and 42 more portraits would pass 120 MB, so those portraits need lossy import or smaller sizes first.
- `SourceSans3-Regular.ttf` and `CormorantGaramond-SemiBold.ttf` are variable fonts that default to weights 200 and 300. `InkTheme` sets 400 and 600 through `FontVariation`.
- Dark labels get a thin paper outline. Combat stats and tribulation text get an 88% paper backing, because ink alone failed on the storm sky.
- Combat and tribulation now use the same safe-area margins as the shell. Combat portraits shrink when large text needs the room.
- Reduced Motion removes movement only. Hit sound and haptics keep their own settings.
- Locale rules live in `data/locales.json`, and plural forms are `.one` and `.other` keys in `strings.csv`. Dates are computed in the sim without the engine clock. Other screens still call `NumberFormat.format` directly, so a future locale with another separator must route those calls through `LocaleFormat`.
- The timing-assist playthrough lives in `tools/sim_assist.gd` because `tools/sim_balance.gd` is near the 300-line limit. It checks completion only. Balance bands apply to unassisted play.

## 2026-12-30: Prompt 18 launch kit
- The launch kit was written before Prompt 17 was built, because Prompt 17 waits on approval of `docs/RELEASE_PLAN.md` and a permanent package id.
- Google Play allows staged rollouts only for updates. The first release goes to a few countries, and 10/50/100 percent applies from the first update.
- Store screenshots come from `tools/capture_store.gd` because the Godot MCP was unavailable. `docs/launch/.gdignore` keeps them out of the game.
- The feedback link is a marked placeholder. GitHub issues need an account, and no form or support address exists yet.

## 2026-12-30: Prompt 17 release engineering
- The release package id is `io.github.drrank1.ninefold`. The debug preset keeps `com.example.ninefold` and the non-Gradle export, so phone testing is unchanged and both builds can be installed together.
- Versioning starts at 0.2.0 (code 2). 1.0.0 is kept for the public launch. Both presets share one version.
- Debug tools live in `debug/` without `class_name`, so they leave no entry in the exported class cache. `ui/debug_hooks.gd` is the one shipped file that knows the path, and it loads them only in a debug build where the file exists.
- The `unlock_alchemy` and `grant_artifact` sim commands were removed. Only the debug button used the first and nothing used the second.
- `CREDITS.md` and the license texts were missing from exported builds. Both presets now include them, because the CC BY icons require attribution. The credits view appends the font, Dialogue Manager, and Godot licenses.
- arm64-v8a only. Google Play requires 64-bit, and a 32-bit slice would add size for very few devices.
- Native libraries ship uncompressed with `PAGE_ALIGNMENT_16K`, which is what Godot 4.7.2's Gradle export produces.
- `tools/verify_release.py` is Python so the same checks run on Windows and in CI. It reads ELF headers itself and adds `llvm-readelf` output when an NDK is installed.
- The upload key password sits in a user-only file beside the keystore and is loaded into Godot's environment variables per build. CI takes the same values from GitHub secrets.
- CI downloads the plain Godot binary for tests and uses the larger `barichello/godot-ci:4.7.2` image, pinned by digest, only for tag builds. The signed bundle is not uploaded as an artifact because artifacts of a public repo are public.
- In CI the combat tick test allows 3.0 s instead of 1.0 s, and the 20 s suite limit does not apply.
- Gradle caches and build-tools 36.1.0 live in `D:\ninefold-build` to spare C:. The Gradle daemon is off so exports exit cleanly.
- The target audience is 13 and over, which keeps the game outside the Families policy.

## 2026-12-30: Dao Tree, achievements, and brush frames
- Dao effects are read through `DaoTree.bonus` where they apply, so saves need no new fields.
- Auto-battle efficiency is a design target with no runtime multiplier. Puppet String scales attack by 0.75 / 0.70 only while auto-battle is on.
- Slow Hourglass applies whenever aging uses the idle rate, which includes normal play. Realm Key affects rest floors only.
- Tapping a Dao node now selects it, and only Inscribe spends Dao Insight. This replaces the earlier tap-to-buy rule. Node positions live in `data/dao_tree.json`.
- Achievement deeds such as brewing and boss wins are stored as flags in the current life.
- Taking loot or using a pill finishes the tutorial's loot step, because brewing opens only after the Awakening Rain. Facing a tribulation ends the tutorial even if a beat was missed.
- Hint unlock conditions live in `data/tutorial.json`. Hints wait until no fight is on screen.
- The 47 later encounters no longer all give +1 or -1 karma. Harmless choices give Dao Heart or Insight, and selfish ones often pay a few Spirit Stones. Five encounters had their choices reworded so the kinder option earns karma.
- `tools/make_brush_frames.py` draws white brush masks and `BrushFrame` tints them. The center stays solid so labels remain readable. This replaces the earlier flat-button decision.

## 2026-12-30: Reachable content and loadouts
- Player HP now scales with the realm stat multiplier, as damage already did. Enemy HP in later realms was raised to match. `mist_sovereign` and the first enemies keep their tuned numbers.
- Heal, shield, dispel, and resource effects go to the caster. `frac` scales an effect with max HP, and shields stop at half of max HP.
- Three enemies changed element so every tier covers all five. `ice_moth` is now named Hearth Moth, and two techniques were renamed to fit their elements. Ids stay the same so saves keep working.
- Each hunt node rotates through three enemies and each boss node through two. Rotation advances only on a win, so a player can hunt a chosen foe on purpose.
- Bonus drops live in `data/drops.json`, apart from the older loot tables, which keeps the tuned stone and core income. Bonus stacks stop at 30. Wander earns bonus drops at a quarter of the rate.
- Bonus artifacts skip ones already owned. Defeating an enemy that teaches a technique always teaches it.
- The four starter techniques are implicit, so old saves and the techniques achievement count stay valid. An empty loadout means automatic selection: newest first, one per element.
- The bag grew from 24 to 160 slots, because 120 items and 40 artifacts now reach the player and a simulated life filled 80. Save v6 adds 136 slots to existing saves.
- Brew quality is averaged into the stack, since stacks have no per-pill identity. A finished brew is kept even when the bag is full.
- Each artifact upgrade adds 20% to its affixes. Refining fills the next free slot and defaults to the artifact's own element, the only one that gives a bonus.
- Selling takes the whole stack after a second tap. Spare materials otherwise had no use.
- Duel rewards are granted when the duel ends, so the result panel shows what was received and closing the app there keeps it.
- The Spirit Puppet follows one order, one region, and a lifespan reserve. It resolves errands without simulating duels and does at most 240 errands per absence.
- The GDD lists five ids for realms 6 to 9. The four locked Heavens leave out `mahayana`.
- Each origin has one encounter in Misty Woods. A repeatable encounter already seen waits until no fresh one is left.
- Secret Realm foes come from Foundation and Core Formation and are pulled toward one strength for the runner's realm. Seeds have at most six digits and are shown in full so players can replay them.
- Core Formation stage costs rose 15% to keep the efficient bot clear of the 22.5 h floor for Nascent Soul. Earlier realms were already mid-band.
- `ReachValidator` fails the content test when an item, artifact, enemy, recipe, or technique cannot be reached.

## 2026-12-30: UI design draft
- `docs/DESIGN.md` takes no lessons from the Game UI Database, whose terms prohibit use for AI asset generation.
- The first home mockups were composed in code from existing art because image generation was failing. `docs/mockups/.gdignore` keeps them out of the game.
- The optional stopgap overhaul (UI-Q) was skipped in favor of the full overhaul.

## 2026-12-30: UI direction and in-house kit
- Direction A (ink night) was approved together with `docs/DESIGN.md`.
- Sheets, feedback, transitions, scrolling, and effects are written in-house. gohud, Juicee, godot-fancy-scene-changes, SmoothScroll, and GDQuest VFX were declined to avoid new dependencies.

## 2026-12-30: Mockups, kit, and Feel
- The other mockups were composed from the drawn kit and built on without a second approval round, since the direction was chosen and the whole pack was requested.
- `tools/build_theme.gd` generates `ui/theme/ninefold.tres` from `data/tuning/ui.json`. Rerun it after changing tokens.
- Blocked buttons stay pressable so a tap can explain why. `FeelButton.acted` replaces `pressed`.
- The Feel autoload replaces Haptics. Its cues are synthesized by `tools/make_cues.py`, so no outside license applies.
- `Settings.quality` holds Low, Medium, or High and keeps `fx_high` in step. The gallery is left out of release exports.

## 2026-12-30: Goals, rankings, and rewards
- The rules are in GDD section 15 and the limits in `docs/BALANCE_TARGETS.md`. Tuning lives in `data/honors.json`.
- Save v7 adds an `honors` record that survives reincarnation. Migrating a v6 save credits one mandate mark per mandate claimed that day. Gifts for realms already reached become claimable.
- Fixed rewards are granted even when the bag is full.
- Rankings pay nothing. Only a new best rank in the current life triggers a ceremony, and queued rank ceremonies merge into one.
- Claim All takes free rewards only. It never spends contribution on sect techniques.
- Red dots come only from `Claims`. Newly found gear gets a jade mark on the bag button, since it is not a reward to claim.
- With these rewards, 36 simulated lives across three styles passed every contract. Nascent Soul took 23.9 to 31.0 h and the worst rank there was 10.

## 2026-12-30: Rebuilt interface
- Screens read the sim through read-only `*Info` classes, which keeps game rules out of UI code.
- The old screen scripts in `ui/` stay in place because deleting them needs approval. A few older tests still load them.
- `KineticScroll` adds eased wheel and mouse-drag momentum. Touch keeps Godot's own inertia.
- Tests in `tests/walk/` compile the whole interface, so `scripts/test` runs them in a second pass outside the 20 s budget.
- The combat tick skips calls that would do nothing, to stay inside its 1.0 s test. Outcomes are unchanged.
- Background preloading on the title screen left resources behind at exit, so it was removed. Each page loads when opened, and the loading stroke is a fixed 0.6 s.
- `Game.combat_paused` holds duels and trials during intros and the pause sheet.
- Layers use `z_index`: scroll fade 1, top and tab bars 2, encounters 5, sheets 10, ceremonies 20, transitions 30.
- Pages rebuild only when their signature changes. Long lists build six rows at once and two more per frame.
- Low-processor mode stays off, because the home scene animates continuously. Idle screens still cap at 30 fps, and Breath Sync, duels, and trials run at 60.
- Ceremonies wait while a duel or trial runs. Minor breakthroughs, rank climbs, achievements, and trial intros close by themselves.
- Exploring plays a loot ceremony only for Earth tier and above. Lesser finds get a toast.
- Enemies in duels are silhouettes from `data/ui_look.json`. Item and technique rarity is also derived there, since only artifacts carry a rarity.
- Encounter choices, heart demon answers, and thunder lanes have no glowing primary action, so the interface does not pick for the player. The test allows at most one per screen.
- The screen-reading shockwave runs only on High quality, in major breakthroughs and trials. Its cost on a phone is unmeasured.
- `tools/ceremony_demo.tscn` is a desktop tool. The debug realm jumps moved to the bottom of Settings.
- `scripts/ui_review` captures review rounds because the godot MCP was unavailable. Text with an outline of 14 or more is measured against the outline.
- Store graphics now use the ink night palette.

## 2026-12-30: Fourth UI review round
- Cave buildings, the two crowned boss silhouettes, the victory emblem, the puppet, and the gourd are drawn in code by `tools/make_cave_art.py` and `tools/make_crest_art.py`. No image model was used. The older `array`, `tower`, `forge`, and `garden` drawings are no longer shown in the game. `tools/make_mockups.py` still uses them.
- `b_king` stays for the fallen noble origin. Bosses no longer use it.
- `ui/shell/crest.gd` builds the header that anchors a list or sheet. Its facts come from `sim/meta/crest_info.gd`.
- `Crest.count` remembers a number on the page or sheet, so a rebuilt label can count from the old value. It covers sect contribution, the bag, the loadout, and pills. Other rebuilt numbers were left alone.
- In Training Grounds, tapping a foe's icon or name shows it in the header. The Spar button on each row still starts the fight at once.
- On the sect master's tab only the suggested lesson is highlighted. The other Learn buttons are plain, and the red dot on the tab still marks that something can be learned.
- The Mortal reveal gets an ink circle and motes but no glow, which keeps the rarity table intact.
- The Secret Realm crest grows to fill spare height, so the panel stays next to the buttons on tall screens.

## 2026-12-30: Balance, tribulation preparation, and counters
- `scripts/sim_balance --jobs 4` spreads lives over worker processes. Each life depends only on its style and seed, so the results match a single process.
- Map lookups were made faster without changing outcomes. `ContentDB.region_events` indexes events by region when content loads.
- Before this change, the breakthrough pill and Tribulation Insight raised only the estimate shown on the preparation screen. They can now save a failed Heart Demon check. The chance of a save is sized so the odds of ascending rise by the stated amount, up to 0.95. This keeps the GDD's 1% per point of insight.
- The pill adds 0.06. The old estimate used 0.08, so 0.06 keeps the prepared rate (0.79) inside the 0.70-0.85 band with room on both sides.
- Talismans and artifact charges still only lengthen the guard window. The estimate shows that as a narrower band, because a longer guard does not help perfect play.
- Injury no longer lowers the estimate. It never affected the trial itself, and it still lowers qi gain, health, and attack.
- The top of the shown band assumes clean play.
- The earth bosses wind up 1.4 times as long. Changing the auto-battle guard window or casting order would have moved `mist_sovereign` and every Secret Realm tier.
- `Crest.count` waits for a ceremony to end before counting. Totals that grow between visits, such as the codex and achievements, are remembered on the running `GameSim` and are not saved.
- On tall screens the cave buildings grow by up to 25% and move inward, and the sect crest grows to fill spare height.
- The balance check after the tribulation change used 200 lives per style, the sample size in `docs/BALANCE_TARGETS.md`. Medians moved by less than 0.2 h between 60 and 200 lives. The release checklist's 500 per style and 2000-life soft-lock sweep were left for the release build, since they take about two hours on four cores.

## 2026-12-30: Resumed duels, chain holding, and a smaller APK
- A Secret Realm duel in progress is stored under `realm_run.duel`. The key is optional, so the save version stays 7 and older saves start the duel over. The generator state is stored as text because JSON numbers drop its low bits.
- A resumed duel opens on the pause sheet, skips the boss intro, releases Guard, and keeps auto-battle as it was. A result reached just before the app closed still counts. A stored duel that no longer matches the content is ignored.
- Only Secret Realm duels are kept. Ordinary hunts are short and can be fled.
- Auto-battle holds the resonance chain only with five or more techniques, which is what auto-battle's unlock at Qi Condensation provides. Holding it with the four starters dropped `blackwind_reaver` from 0.87 to 0.13 and would have moved `mist_sovereign`.
- `manual_optimal` keeps its old casting. It is a measuring stick for the boss contracts, so auto-battle can now edge past it against `frostpeak_remnant`.
- The Secret Realm bot fights with the techniques every Core Formation player owns. Players with extra techniques or artifacts will clear more often than the bot.
- Android builds leave out `assets/bg/` and the 31 enemy portraits, which only the old screens show. The files stay in the repo. `ArtCatalog.SPEAKERS` lists the portraits that ship, and `tests/test_release.gd` fails if a shown portrait is excluded.

## 2026-12-30: Bosses tuned for the real loadout
- Later bosses are tuned against the techniques every player of that realm owns, with no artifacts, the same reference the Secret Realm bot uses. Gear varies too much with Wander to pick one typical set, and tuning for full gear would shut out players who skip it.
- With five or more techniques, `manual_optimal` holds the resonance chain and guards basic attacks late in a wind-up. This replaces the earlier choice to keep its old casting, which had fallen behind auto-battle. Guarding every basic attack would be stronger still, but no person plays that way.
- Auto-battle rarely beats the water, fire, and earth bosses without preparation. The GDD treats boss duels as hand-played, and the auto-battle efficiency target covers regular enemies. Random swings in boss HP would have narrowed the gap, but they would make outcomes depend on luck.
- `DuelRunner` fights at the enemy's realm. It used Body Tempering stats for every enemy, so `scripts/sim_duel` misreported later foes.
