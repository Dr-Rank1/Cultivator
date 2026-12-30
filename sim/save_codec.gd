class_name SaveCodec
extends RefCounted

## Versioned JSON envelope with an integrity hash. Not anti-cheat.

const CURRENT_VERSION: int = 7


func encode(state: GameState) -> String:
	var payload: Dictionary = state.to_dict()
	payload["save_version"] = CURRENT_VERSION
	var body: String = JSON.stringify(payload, "", true)
	var envelope: Dictionary = {
		"save_version": CURRENT_VERSION,
		"hash": _hash_text(body),
		"payload": body,
	}
	return JSON.stringify(envelope, "\t", true)


func decode(text: String) -> Variant:
	var envelope: Dictionary = _parse_dict(text)
	if envelope.is_empty() or not envelope.has("payload") or not envelope.has("hash"):
		return null
	var body: String = str(envelope["payload"])
	if str(envelope["hash"]) != _hash_text(body):
		return null
	var payload: Dictionary = _parse_dict(body)
	if payload.is_empty():
		return null
	var migrated: Dictionary = migrate(payload)
	if migrated.is_empty():
		return null
	return GameState.from_dict(migrated)


func _parse_dict(text: String) -> Dictionary:
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return {}
	if typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


func migrate(payload: Dictionary) -> Dictionary:
	var version: int = int(payload.get("save_version", 0))
	var current: Dictionary = payload.duplicate(true)
	while version < CURRENT_VERSION:
		current = _migrate_step(current, version)
		if current.is_empty():
			return {}
		version = int(current.get("save_version", version + 1))
	if version != CURRENT_VERSION:
		return {}
	return current


func _migrate_step(payload: Dictionary, from_version: int) -> Dictionary:
	if from_version == 6:
		return Honors.migrate_v6(payload)
	if from_version == 5:
		return JourneyPersist.migrate_v5(payload)
	return _migrate_early(payload, from_version)


func _migrate_early(payload: Dictionary, from_version: int) -> Dictionary:
	if from_version == 0:
		var next: Dictionary = payload.duplicate(true)
		next["save_version"] = 1
		if not next.has("qi"):
			next["qi"] = 0.0
		return next
	if from_version == 1:
		var upgraded: Dictionary = payload.duplicate(true)
		upgraded["save_version"] = 2
		if not upgraded.has("inventory"):
			upgraded["inventory"] = {}
		return upgraded
	if from_version == 2:
		var cave: Dictionary = payload.duplicate(true)
		cave["save_version"] = 3
		if not cave.has("cave_ranks"):
			cave["cave_ranks"] = {}
		if not cave.has("cave_queue"):
			cave["cave_queue"] = []
		if not cave.has("sect_id"):
			cave["sect_id"] = ""
		return cave
	if from_version == 3:
		var realm: Dictionary = payload.duplicate(true)
		realm["save_version"] = 4
		if not realm.has("realm_run"):
			realm["realm_run"] = {}
		if not realm.has("dao_insight"):
			realm["dao_insight"] = 0.0
		if not realm.has("realm_tier_cleared"):
			realm["realm_tier_cleared"] = 0
		return realm
	if from_version == 4:
		var meta: Dictionary = payload.duplicate(true)
		meta["save_version"] = 5
		if not meta.has("dao_nodes"):
			meta["dao_nodes"] = []
		if not meta.has("achievements"):
			meta["achievements"] = {}
		if not meta.has("lives_lived"):
			meta["lives_lived"] = 1 if bool(meta.get("life_started", false)) else 0
		return meta
	return {}


func _hash_text(text: String) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(text.to_utf8_buffer())
	return ctx.finish().hex_encode()
