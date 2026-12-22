class_name CombatActor
extends RefCounted

## One fighter: stats, qi, statuses, and cooldowns.

var id: String = ""
var element: String = "wood"
var hp: float = 1.0
var max_hp: float = 1.0
var qi: float = 0.0
var max_qi: float = 0.0
var atk: float = 1.0
var defense: float = 1.0
var shield: float = 0.0
var realm_stat: float = 1.0
var guarding: bool = false
var dodge_left: int = 0
var dodge_cd: int = 0
var parry_tick: int = -999
var last_element: String = ""
var resonance: int = 0
var basic_cd: int = 0
var loadout: Array[String] = []
var cooldowns: Dictionary = {}
var statuses: Array[Dictionary] = []
var staggered: bool = false
var entangled: bool = false
var sundered: bool = false
var chilled: bool = false
var cooldown_mult: float = 1.0


func clear_flag(status_id: String) -> void:
	match status_id:
		"stagger":
			staggered = false
		"entangle":
			entangled = false
		"sunder":
			sundered = false
		"chill":
			chilled = false
		_:
			pass


func has_status(status_id: String) -> bool:
	for row: Dictionary in statuses:
		if str(row.get("id", "")) == status_id and int(row.get("ticks", 0)) > 0:
			return true
	return false


func status_ticks(status_id: String) -> int:
	for row: Dictionary in statuses:
		if str(row.get("id", "")) == status_id:
			return int(row.get("ticks", 0))
	return 0


func apply_status(status_id: String, ticks: int) -> void:
	if status_id == "stagger":
		staggered = ticks > 0
	elif status_id == "entangle":
		entangled = ticks > 0
	elif status_id == "sunder":
		sundered = ticks > 0
	elif status_id == "chill":
		chilled = ticks > 0
	for row: Dictionary in statuses:
		if str(row.get("id", "")) == status_id:
			row["ticks"] = ticks
			return
	statuses.append({"id": status_id, "ticks": ticks})


func dispel() -> void:
	statuses.clear()
	staggered = false
	entangled = false
	sundered = false
	chilled = false


func effective_def(content: ContentDB) -> float:
	if sundered:
		return defense * (1.0 - content.combat_float("status_sunder_def", 0.2))
	return defense


func to_dict() -> Dictionary:
	var status_rows: Array = []
	for row: Dictionary in statuses:
		status_rows.append({"id": str(row.get("id", "")), "ticks": int(row.get("ticks", 0))})
	return {
		"id": id,
		"element": element,
		"hp": hp,
		"max_hp": max_hp,
		"qi": qi,
		"max_qi": max_qi,
		"atk": atk,
		"defense": defense,
		"shield": shield,
		"realm_stat": realm_stat,
		"guarding": guarding,
		"dodge_left": dodge_left,
		"dodge_cd": dodge_cd,
		"parry_tick": parry_tick,
		"last_element": last_element,
		"resonance": resonance,
		"basic_cd": basic_cd,
		"loadout": loadout.duplicate(),
		"cooldowns": cooldowns.duplicate(),
		"statuses": status_rows,
		"staggered": staggered,
		"entangled": entangled,
		"sundered": sundered,
		"chilled": chilled,
		"cooldown_mult": cooldown_mult,
	}


func from_dict(data: Dictionary) -> void:
	id = str(data.get("id", ""))
	element = str(data.get("element", "wood"))
	hp = float(data.get("hp", 1.0))
	max_hp = float(data.get("max_hp", 1.0))
	qi = float(data.get("qi", 0.0))
	max_qi = float(data.get("max_qi", 0.0))
	atk = float(data.get("atk", 1.0))
	defense = float(data.get("defense", 1.0))
	shield = float(data.get("shield", 0.0))
	realm_stat = float(data.get("realm_stat", 1.0))
	guarding = bool(data.get("guarding", false))
	dodge_left = int(data.get("dodge_left", 0))
	dodge_cd = int(data.get("dodge_cd", 0))
	parry_tick = int(data.get("parry_tick", -999))
	last_element = str(data.get("last_element", ""))
	resonance = int(data.get("resonance", 0))
	basic_cd = int(data.get("basic_cd", 0))
	loadout.clear()
	var loaded: Variant = data.get("loadout", [])
	if typeof(loaded) == TYPE_ARRAY:
		for item: Variant in loaded:
			loadout.append(str(item))
	cooldowns = {}
	var cds: Variant = data.get("cooldowns", {})
	if typeof(cds) == TYPE_DICTIONARY:
		var raw: Dictionary = cds
		for key: Variant in raw.keys():
			cooldowns[str(key)] = int(raw[key])
	statuses.clear()
	var rows: Variant = data.get("statuses", [])
	if typeof(rows) == TYPE_ARRAY:
		for row: Variant in rows:
			if typeof(row) == TYPE_DICTIONARY:
				var status: Dictionary = row
				statuses.append(
					{"id": str(status.get("id", "")), "ticks": int(status.get("ticks", 0))}
				)
	staggered = bool(data.get("staggered", has_status("stagger")))
	entangled = bool(data.get("entangled", has_status("entangle")))
	sundered = bool(data.get("sundered", has_status("sunder")))
	chilled = bool(data.get("chilled", has_status("chill")))
	cooldown_mult = float(data.get("cooldown_mult", 1.0))
