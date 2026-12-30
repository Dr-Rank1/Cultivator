class_name Rankings
extends RefCounted

## Offline ladder of seeded cultivators with fixed power bands per realm.

static var _ladder: Array[Dictionary] = []


static func _tune(content: ContentDB) -> Dictionary:
	return content.honors.get("ranking", {})


## Strongest first. Each row: name, key, realm, power, rival.
static func ladder(content: ContentDB) -> Array[Dictionary]:
	if not _ladder.is_empty():
		return _ladder
	var tune: Dictionary = _tune(content)
	var rng: SimRng = SimRng.new(int(tune.get("seed", 1)))
	var names: Array[String] = []
	for surname: String in tune.get("surnames", []):
		for given: String in tune.get("given", []):
			names.append("%s %s" % [surname, given])
	rng.shuffle(names)
	var rows: Array[Dictionary] = []
	var share: Dictionary = tune.get("share", {})
	for realm_id: String in share:
		var band: Array = tune["bands"][realm_id]
		var count: int = int(share[realm_id])
		for i: int in count:
			var k: float = (float(i) + rng.randf_range(0.2, 0.8)) / float(count)
			rows.append(
				{
					"name": names[rows.size()],
					"key": "",
					"realm": realm_id,
					"power": roundf(lerpf(band[0], band[1], k)),
					"rival": false
				}
			)
	rows.reverse()
	var rival: int = int(tune.get("rival_rank", 4)) - 1
	if rival < rows.size():
		rows[rival]["key"] = str(tune.get("rival_key", ""))
		rows[rival]["rival"] = true
	_ladder = rows
	return _ladder


static func power(state: GameState, content: ContentDB) -> float:
	var tune: Dictionary = _tune(content)
	var band: Array = (tune.get("bands", {}) as Dictionary).get(state.realm_id, [0, 0])
	var stages: float = maxf(float(content.stage_count(state.realm_id)), 1.0)
	var extra: float = (
		float(Loadout.known(state, content).size()) * float(tune.get("tech_weight", 0.0))
		+ float(state.equipped.size()) * float(tune.get("gear_weight", 0.0))
		+ float(state.bestiary.size()) * float(tune.get("hunt_weight", 0.0))
	)
	var k: float = (
		float(state.stage_index) / stages * float(tune.get("stage_weight", 0.7))
		+ minf(extra, float(tune.get("extra_cap", 0.3)))
	)
	return roundf(lerpf(float(band[0]), float(band[1]), k))


## Player place, 1 is best.
static func rank(state: GameState, content: ContentDB) -> int:
	var mine: float = power(state, content)
	var place: int = 1
	for row: Dictionary in ladder(content):
		if float(row["power"]) > mine:
			place += 1
		else:
			break
	return place


## The cultivator at a place on the combined ladder.
static func npc(content: ContentDB, place: int) -> Dictionary:
	var rows: Array[Dictionary] = ladder(content)
	return rows[clampi(place - 2, 0, rows.size() - 1)]


static func board(state: GameState, content: ContentDB) -> Array[Dictionary]:
	var rows: Array[Dictionary] = ladder(content).duplicate()
	rows.insert(
		rank(state, content) - 1,
		{
			"name": state.cultivator_name,
			"key": "",
			"realm": state.realm_id,
			"power": power(state, content),
			"rival": false,
			"player": true
		}
	)
	return rows
