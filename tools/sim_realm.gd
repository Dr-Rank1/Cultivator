extends SceneTree

## Headless Secret Realm balance bands.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var runs: int = 80
	var seed_value: int = 1
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i < args.size():
		if args[i] == "--runs" and i + 1 < args.size():
			runs = int(args[i + 1])
			i += 2
			continue
		if args[i] == "--seed" and i + 1 < args.size():
			seed_value = int(args[i + 1])
			i += 2
			continue
		i += 1
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var targets: Array[float] = [0.85, 0.60, 0.35]
	var failed: int = 0
	for tier: int in [1, 2, 3]:
		var row: Dictionary = RealmBot.run_many(content, tier, runs, seed_value)
		var rate: float = float(row.get("win_rate", 0.0))
		var median: float = float(row.get("median_seconds", 0.0))
		print(
			(
				"tier %d win_rate=%.4f median_s=%.1f target=%.2f"
				% [tier, rate, median, targets[tier - 1]]
			)
		)
		if absf(rate - targets[tier - 1]) > 0.12:
			failed += 1
		if median < 300.0 or median > 480.0:
			failed += 1
	quit(1 if failed > 0 else 0)
