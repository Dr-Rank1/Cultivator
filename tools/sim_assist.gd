extends SceneTree

## Full playthroughs with timing assist on. Args after -- : --runs 5 --seed 1


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var runs: int = 5
	var seed_value: int = 1
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var i: int = 0
	while i + 1 < args.size():
		match str(args[i]):
			"--runs":
				runs = int(args[i + 1])
			"--seed":
				seed_value = int(args[i + 1])
		i += 2
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var bot_script: GDScript = load("res://tools/bot_player.gd")
	var missed: int = 0
	for style: String in ["efficient", "casual", "impatient"]:
		var reached: int = 0
		var hours: float = 0.0
		var tries: int = 0
		var ascends: int = 0
		for n: int in runs:
			var bot: RefCounted = bot_script.new(content, style, seed_value + n)
			bot.set("timing_assist", true)
			var row: Dictionary = bot.play()
			tries += int(row["trib_tries"])
			ascends += int(row["trib_ascends"])
			if str(row["realm_id"]) == "nascent_soul" and not bool(row["soft_lock"]):
				reached += 1
				hours += float(row["elapsed_s"]) / 3600.0
			else:
				missed += 1
				print("miss style=%s seed=%d realm=%s" % [style, seed_value + n, row["realm_id"]])
		var mean: float = hours / float(maxi(reached, 1))
		var line: String = "assist style=%s runs=%d nascent=%d mean_h=%.2f trib=%d/%d"
		print(line % [style, runs, reached, mean, ascends, tries])
	quit(0 if missed == 0 else 1)
