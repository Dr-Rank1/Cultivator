class_name HonorsValidator
extends RefCounted

## Checks data/honors.json against content and the reward contracts.


func validate(db: ContentDB, i18n_keys: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var limits: Dictionary = db.honors.get("limits", {})
	var once: float = 0.0
	for gift: Dictionary in Honors.gifts(db):
		if not db.has_realm(str(gift.get("id", ""))):
			errors.append("gift %s has no realm" % gift.get("id", ""))
		once += _table(db, gift.get("items", {}), errors)
	for step: Variant in Codex.steps(db):
		once += _table(db, Codex.reward(db, int(step)), errors) * Codex.categories(db).size()
	if once > float(limits.get("one_time_stones", 0)):
		errors.append("one-time rewards pay %d stones" % once)
	var chest: Dictionary = Honors.chest(db)
	var per_day: float = float(db.meta_tuning.get("mandate_count", 3))
	var paid: float = _table(db, chest.get("items", {}), errors)
	if paid * per_day / float(chest.get("need", 1)) > float(limits.get("chest_stones_per_day", 0)):
		errors.append("mandate chest pays too much")
	_titles(db, i18n_keys, errors)
	_ladder(db, i18n_keys, limits, errors)
	var unlocks: Dictionary = db.honors.get("unlocks", {})
	for realm_id: String in unlocks:
		for key: String in unlocks[realm_id]:
			if not i18n_keys.has(key):
				errors.append("unlock missing %s" % key)
	return errors


func _table(db: ContentDB, items: Dictionary, errors: Array[String]) -> float:
	var banned: Array = (db.honors.get("gates", {}) as Dictionary).values() + ["insight"]
	for item_id: String in items:
		if banned.has(item_id):
			errors.append("reward holds %s" % item_id)
		elif item_id != "stones" and not db.items.has(item_id):
			errors.append("reward %s unknown" % item_id)
	return float(items.get("stones", 0))


func _titles(db: ContentDB, i18n_keys: Dictionary, errors: Array[String]) -> void:
	for title: Dictionary in Honors.titles(db):
		var need: String = str(title.get("achievement", ""))
		if need != "" and not db.achievements.has(need):
			errors.append("title %s needs unknown %s" % [title["id"], need])
		if not i18n_keys.has(str(title.get("name_key", ""))):
			errors.append("title %s missing i18n" % title["id"])


func _ladder(
	db: ContentDB, i18n_keys: Dictionary, limits: Dictionary, errors: Array[String]
) -> void:
	var tune: Dictionary = db.honors.get("ranking", {})
	if Rankings.ladder(db).size() != int(tune.get("count", -1)):
		errors.append("ranking size mismatch")
	if not i18n_keys.has(str(tune.get("rival_key", ""))):
		errors.append("rival missing i18n")
	var probe: GameState = GameState.new()
	if Rankings.rank(probe, db) < int(limits.get("rank_start", 100)):
		errors.append("starting rank too high")
	probe.realm_id = "nascent_soul"
	if Rankings.rank(probe, db) > int(limits.get("rank_nascent", 0)):
		errors.append("nascent rank too low")
