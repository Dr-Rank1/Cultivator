extends RefCounted

## Plays seeded lives, in this process or spread over worker processes.

const STYLES: Array[String] = ["efficient", "casual", "impatient"]
const RUNNER: String = "res://tools/sim_balance.gd"


## One job is [style, seed]. Mixed styles rotate, as the soft-lock sweep does.
static func jobs(style: String, runs: int, seed_value: int) -> Array:
	var list: Array = []
	for n: int in runs:
		list.append([STYLES[n % STYLES.size()] if style == "mixed" else style, seed_value + n])
	return list


static func play(content: ContentDB, list: Array, first: int = 0, stride: int = 1) -> Array:
	var bot_script: GDScript = load("res://tools/bot_player.gd")
	var rows: Array = []
	for i: int in range(first, list.size(), stride):
		var bot: RefCounted = bot_script.new(content, str(list[i][0]), int(list[i][1]))
		var row: Dictionary = bot.play()
		rows.append(row)
		if rows.size() % 25 == 0:
			print("progress style=%s done=%d" % [str(list[i][0]), rows.size()])
	return rows


## Worker side: plays every stride-th life and writes the rows to a file.
static func work(content: ContentDB, list: Array, part: String, out: String) -> void:
	var cut: PackedStringArray = part.split("/")
	var rows: Array = play(content, list, int(cut[0]), int(cut[1]))
	var file: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	file.store_var(rows)
	file.close()


static func gather(
	content: ContentDB, style: String, runs: int, seed_value: int, workers: int
) -> Array:
	var list: Array = jobs(style, runs, seed_value)
	var count: int = mini(workers, runs)
	if count <= 1:
		return play(content, list)
	var dir: String = OS.get_temp_dir().path_join("ninefold_balance_%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(dir)
	var pids: Array[int] = []
	for k: int in count:
		var args: PackedStringArray = [
			"--headless",
			"--path",
			ProjectSettings.globalize_path("res://"),
			"-s",
			RUNNER,
			"--",
			"--runs",
			str(runs),
			"--styles",
			style,
			"--seed",
			str(seed_value),
			"--part",
			"%d/%d" % [k, count],
			"--out",
			dir.path_join("%d.rows" % k),
		]
		pids.append(OS.create_process(OS.get_executable_path(), args))
	var waited: int = 0
	while pids.any(func(pid: int) -> bool: return OS.is_process_running(pid)):
		OS.delay_msec(500)
		waited += 1
		if waited % 240 == 0:
			print("progress style=%s workers=%d minutes=%d" % [style, count, waited / 120])
	var parts: Array = []
	for k: int in count:
		var path: String = dir.path_join("%d.rows" % k)
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			push_error("balance worker %d left no rows" % k)
			return []
		parts.append(file.get_var())
		file.close()
		DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(dir)
	return merge(parts, runs)


## Restores seed order from rows dealt out in turn.
static func merge(parts: Array, total: int) -> Array:
	var rows: Array = []
	for i: int in total:
		rows.append(parts[i % parts.size()][floori(float(i) / float(parts.size()))])
	return rows
