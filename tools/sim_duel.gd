extends SceneTree

## Headless duel simulator. Args after -- :
## <enemy_id> --loadout id,id --runs 2000 --policy auto --seed 1 --prepared
## Without --loadout the player carries the automatic loadout for the enemy's realm.


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var enemy_id: String = "mist_sovereign"
	var loadout_text: String = ""
	var prepared: bool = false
	var runs: int = 2000
	var policy: String = "auto"
	var seed_value: int = 1
	var i: int = 0
	if args.size() > 0 and not str(args[0]).begins_with("--"):
		enemy_id = str(args[0])
		i = 1
	while i < args.size():
		var key: String = str(args[i])
		var value: String = str(args[i + 1]) if i + 1 < args.size() else ""
		if key == "--prepared":
			prepared = true
			i += 1
			continue
		match key:
			"--loadout":
				loadout_text = value
			"--runs":
				runs = int(value)
			"--policy":
				policy = value
			"--seed":
				seed_value = int(value)
		i += 2
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var loadout: Array[String] = []
	if loadout_text == "":
		loadout = DuelRunner.realm_loadout(content, enemy_id)
	for part: String in loadout_text.split(","):
		if part.strip_edges() != "":
			loadout.append(part.strip_edges())
	var summary: Dictionary = DuelRunner.run_many(
		content, enemy_id, loadout, policy, runs, seed_value, prepared
	)
	print("enemy=%s policy=%s runs=%d seed=%d" % [enemy_id, policy, runs, seed_value])
	print("win_rate=%.4f" % float(summary.get("win_rate", 0.0)))
	print("median_duration=%.1f" % float(summary.get("median_duration", 0.0)))
	print("median_damage=%.2f" % float(summary.get("median_damage", 0.0)))
	print("resonance_uptime=%.4f" % float(summary.get("resonance_uptime", 0.0)))
	quit(0)
