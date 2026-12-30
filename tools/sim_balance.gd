extends SceneTree

## Headless balance bot. Args: --runs 500 --styles all --seed 1 --soft 2000

const LOADOUT: Array[String] = ["basic_strike", "cinder_palm", "stone_fist", "iron_needle"]

var _rank_worst: int = 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var runs: int = 20
	var styles_text: String = "all"
	var seed_value: int = 1
	var soft_runs: int = 0
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		var key: String = str(args[i])
		var value: String = str(args[i + 1]) if i + 1 < args.size() else ""
		match key:
			"--runs":
				runs = int(value)
			"--styles":
				styles_text = value
			"--seed":
				seed_value = int(value)
			"--soft":
				soft_runs = int(value)
		i += 2
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var styles: Array[String] = ["efficient", "casual", "impatient"]
	if styles_text != "all":
		styles = [styles_text]
	var failed: int = 0
	var bot_script: GDScript = load("res://tools/bot_player.gd")
	for style: String in styles:
		failed += _run_style(content, style, runs, seed_value, bot_script)
	failed += _combat_contracts(content, seed_value)
	failed += _offline_contract(content)
	failed += _root_contract(content, seed_value)
	if soft_runs > 0:
		failed += _soft_sweep(content, soft_runs, seed_value, bot_script)
	quit(0 if failed == 0 else 1)


func _run_style(
	content: ContentDB, style: String, runs: int, seed_value: int, bot_script: GDScript
) -> int:
	var first_minor: Array[float] = []
	var qi_times: Array[float] = []
	var found_times: Array[float] = []
	var core_times: Array[float] = []
	var nascent_times: Array[float] = []
	var locks: int = 0
	var reached: int = 0
	var life_left: Array[float] = []
	var stones_hour: Array[float] = []
	for n: int in runs:
		var bot: RefCounted = bot_script.new(content, style, seed_value + n)
		var row: Dictionary = bot.play()
		if bool(row.get("soft_lock", false)):
			locks += 1
		var times: Dictionary = row.get("times", {})
		if not times.has("nascent_soul"):
			print(
				(
					"miss style=%s seed=%d realm=%s h=%.2f"
					% [
						style,
						seed_value + n,
						str(row.get("realm_id", "")),
						float(row.get("elapsed_s", 0.0)) / 3600.0
					]
				)
			)
		if times.has("first_minor"):
			first_minor.append(float(times["first_minor"]) / 60.0)
		if times.has("qi_condensation"):
			qi_times.append(float(times["qi_condensation"]) / 60.0)
		if times.has("foundation"):
			found_times.append(float(times["foundation"]) / 3600.0)
		if times.has("core_formation"):
			core_times.append(float(times["core_formation"]) / 3600.0)
		if times.has("nascent_soul"):
			nascent_times.append(float(times["nascent_soul"]) / 3600.0)
			reached += 1
			life_left.append(float(row.get("lifespan_left", 0.0)))
			_rank_worst = maxi(_rank_worst, int(row.get("rank", 0)))
		stones_hour.append(float(row.get("stones_per_hour", 0.0)))
		if (n + 1) % 25 == 0:
			print("progress style=%s done=%d/%d" % [style, n + 1, runs])
	print("style=%s runs=%d nascent=%d soft_locks=%d" % [style, runs, reached, locks])
	print("t_first_minor_median_min=%.2f" % _median(first_minor))
	print("t_qi_median_min=%.2f" % _median(qi_times))
	print("t_foundation_median_h=%.2f" % _median(found_times))
	print("t_core_median_h=%.2f" % _median(core_times))
	print("t_nascent_median_h=%.2f" % _median(nascent_times))
	print("lifespan_left_median=%.2f" % _median(life_left))
	print("stones_per_hour_median=%.2f rank_worst=%d" % [_median(stones_hour), _rank_worst])
	var fail: int = 0
	if locks > 0 or reached < runs or _rank_worst > int(content.honors["limits"]["rank_nascent"]):
		fail = 1
	if not _below(_median(first_minor), 3.0) or not _below(_median(qi_times), 15.0):
		fail = 1
	if not _band(_median(found_times), 1.5, 3.75):
		fail = 1
	if not _band(_median(core_times), 7.5, 12.5):
		fail = 1
	if not _band(_median(nascent_times), 22.5, 37.5):
		fail = 1
	if _median(life_left) <= 0.0:
		fail = 1
	if fail == 1:
		print("CONTRACT_FAIL style=%s" % style)
	return fail


func _combat_contracts(content: ContentDB, seed_value: int) -> int:
	var fail: int = 0
	var samples: Array[Dictionary] = [
		{"realm": "body_tempering", "enemy": "dew_hare"},
		{"realm": "qi_condensation", "enemy": "terrace_wolf"},
		{"realm": "foundation", "enemy": "dust_jackal"},
		{"realm": "core_formation", "enemy": "jade_koi"},
		{"realm": "nascent_soul", "enemy": "rime_ape"},
	]
	for sample: Dictionary in samples:
		var rate: float = _win_rate(
			content, str(sample["enemy"]), str(sample["realm"]), "manual_optimal", 80, seed_value
		)
		print("p_regular %s=%.3f" % [str(sample["realm"]), rate])
		if rate < 0.90:
			fail = 1
	var naive: float = _win_rate(
		content, "mist_sovereign", "body_tempering", "naive", 1000, seed_value, ["basic_strike"]
	)
	var skilled: float = _win_rate(
		content, "mist_sovereign", "body_tempering", "manual_optimal", 1000, seed_value
	)
	var auto_rate: float = _win_rate(
		content, "mist_sovereign", "body_tempering", "auto", 1000, seed_value
	)
	print("mist_sovereign naive=%.3f skilled=%.3f auto=%.3f" % [naive, skilled, auto_rate])
	if naive > 0.30:
		fail = 1
	if not _band(skilled, 0.40, 0.60) or not _band(auto_rate, 0.25, 0.45):
		fail = 1
	var prep: Dictionary = TribulationRunner.run_many(
		content,
		"qi_condensation",
		"manual_optimal",
		2000,
		seed_value,
		{"use_pill": true, "use_talisman": true, "use_artifact": true}
	)
	var raw: Dictionary = TribulationRunner.run_many(
		content, "qi_condensation", "naive", 2000, seed_value, {}
	)
	print(
		(
			"trib_foundation prepared=%.3f naive=%.3f"
			% [float(prep.get("ascend_rate", 0.0)), float(raw.get("ascend_rate", 0.0))]
		)
	)
	if not _band(float(prep.get("ascend_rate", 0.0)), 0.70, 0.85):
		fail = 1
	if not _band(float(raw.get("ascend_rate", 0.0)), 0.25, 0.40):
		fail = 1
	if fail == 1:
		print("CONTRACT_FAIL combat")
	return fail


func _offline_contract(content: ContentDB) -> int:
	var clock_a: ManualClock = ManualClock.new()
	var active: GameSim = GameSim.new(SimRng.new(1), clock_a, content)
	_ready_mixed(active)
	active.state.wander_on = true
	var qi_before: float = active.state.qi
	active.advance(8.0 * 3600.0)
	var q_act: float = active.state.qi - qi_before
	var clock_b: ManualClock = ManualClock.new()
	var idle: GameSim = GameSim.new(SimRng.new(1), clock_b, content)
	_ready_mixed(idle)
	idle.state.wander_on = true
	var idle_before: float = idle.state.qi
	clock_b.advance(8.0 * 3600.0)
	idle.apply_offline()
	var q_off: float = idle.state.qi - idle_before
	var ratio: float = 0.0 if q_act <= 0.0 else q_off / q_act
	print("offline_ratio=%.3f q_off=%.1f q_act=%.1f" % [ratio, q_off, q_act])
	if not _band(ratio, 0.35, 0.50):
		print("CONTRACT_FAIL offline")
		return 1
	return 0


func _root_contract(content: ContentDB, seed_value: int) -> int:
	var rng: SimRng = SimRng.new(seed_value)
	var counts: Dictionary = {"heavenly": 0, "true": 0, "mixed": 0, "chaotic": 0}
	var total: int = 20000
	for _i: int in total:
		var root: SpiritRoot = SpiritRoot.roll(rng, content)
		counts[root.tier] = int(counts.get(root.tier, 0)) + 1
	var heavenly: float = float(counts["heavenly"]) / float(total)
	var true_rate: float = float(counts["true"]) / float(total)
	var mixed: float = float(counts["mixed"]) / float(total)
	var chaotic: float = float(counts["chaotic"]) / float(total)
	print(
		(
			"roots heavenly=%.3f true=%.3f mixed=%.3f chaotic=%.3f"
			% [heavenly, true_rate, mixed, chaotic]
		)
	)
	var fail: int = 0
	if absf(heavenly - 0.04) > 0.01 or absf(true_rate - 0.18) > 0.01:
		fail = 1
	if absf(mixed - 0.38) > 0.01 or absf(chaotic - 0.40) > 0.01:
		fail = 1
	if fail == 1:
		print("CONTRACT_FAIL roots")
	return fail


func _soft_sweep(content: ContentDB, runs: int, seed_value: int, bot_script: GDScript) -> int:
	var locks: int = 0
	var styles: Array[String] = ["efficient", "casual", "impatient"]
	for n: int in runs:
		var style: String = styles[n % styles.size()]
		var bot: RefCounted = bot_script.new(content, style, seed_value + n)
		var row: Dictionary = bot.play()
		if bool(row.get("soft_lock", false)):
			locks += 1
		if (n + 1) % 50 == 0:
			print("progress soft done=%d/%d locks=%d" % [n + 1, runs, locks])
	print("soft_sweep runs=%d locks=%d" % [runs, locks])
	return 0 if locks == 0 else 1


func _win_rate(
	content: ContentDB,
	enemy_id: String,
	realm_id: String,
	policy: String,
	runs: int,
	seed_value: int,
	loadout: Array[String] = LOADOUT
) -> float:
	var wins: int = 0
	for n: int in runs:
		var rng: SimRng = SimRng.new(seed_value + n)
		var combat: CombatSim = CombatSim.new(rng, content)
		combat.start(enemy_id, loadout, realm_id)
		var guard: int = 0
		while combat.state.outcome == "ongoing" and guard < 4000:
			CombatPolicy.act(combat, policy)
			combat.tick()
			guard += 1
		if combat.state.outcome == "victory":
			wins += 1
	return float(wins) / float(maxi(runs, 1))


func _ready_mixed(sim: GameSim) -> void:
	sim.prepare_new_life()
	sim.state.root_tier = "mixed"
	sim.apply_command(SimCommand.new("set_name", {"name": "Lin"}))
	sim.apply_command(SimCommand.new("choose_origin", {"origin_id": "orphan"}))
	sim.apply_command(SimCommand.new("begin_life"))


func _median(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var copy: Array[float] = values.duplicate()
	copy.sort()
	var mid: int = copy.size() / 2
	if copy.size() % 2 == 1:
		return copy[mid]
	return (copy[mid - 1] + copy[mid]) * 0.5


func _band(value: float, low: float, high: float) -> bool:
	return value >= low and value <= high


func _below(value: float, high: float) -> bool:
	return value > 0.0 and value < high
