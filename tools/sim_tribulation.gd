extends SceneTree

## Headless tribulation simulator. Args after -- :
## <realm_id> --runs 2000 --policy manual_optimal --seed 1 --prepared


func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var realm_id: String = "body_tempering"
	var runs: int = 2000
	var policy: String = "manual_optimal"
	var seed_value: int = 1
	var prepared: bool = false
	var i: int = 0
	if args.size() > 0 and not str(args[0]).begins_with("--"):
		realm_id = str(args[0])
		i = 1
	while i < args.size():
		var key: String = str(args[i])
		var value: String = str(args[i + 1]) if i + 1 < args.size() else ""
		if key == "--prepared":
			prepared = true
			i += 1
			continue
		match key:
			"--runs":
				runs = int(value)
			"--policy":
				policy = value
			"--seed":
				seed_value = int(value)
		i += 2
	var content: ContentDB = ContentDB.new()
	content.load_from_dir()
	var loadout: Dictionary = {}
	if prepared:
		loadout = {"use_pill": true, "use_talisman": true, "use_artifact": true}
	var summary: Dictionary = TribulationRunner.run_many(
		content, realm_id, policy, runs, seed_value, loadout
	)
	print(
		(
			"realm=%s policy=%s runs=%d seed=%d prepared=%s"
			% [realm_id, policy, runs, seed_value, str(prepared)]
		)
	)
	print("ascend_rate=%.4f" % float(summary.get("ascend_rate", 0.0)))
	print("median_score=%.1f" % float(summary.get("median_score", 0.0)))
	quit(0)
