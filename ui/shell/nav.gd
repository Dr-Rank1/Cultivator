# gdlint: disable=max-public-methods
class_name Nav
extends RefCounted

## The one way screens move around, send commands, and celebrate.

const PAGES: Dictionary = {
	"cultivate": "home/home_page",
	"adventure": "world/map_page",
	"cave": "home/cave_page",
	"sect": "world/sect_page",
	"dao": "meta/dao_page",
	"bag": "items/bag_page",
	"alchemy": "items/alchemy_page",
	"techniques": "items/tech_page",
	"training": "world/training_page",
	"realm": "world/realm_page",
	"codex": "meta/codex_page",
	"rankings": "meta/rankings_page",
}
const SHEETS: Dictionary = {
	"profile": "shell/profile_sheet",
	"titles": "shell/profile_sheet",
	"settings": "shell/settings_sheet",
	"credits": "shell/settings_sheet",
	"seclusion": "home/home_sheets",
	"pills": "home/home_sheets",
	"gifts": "home/home_sheets",
	"earn": "home/home_sheets",
	"wander": "home/home_sheets",
	"item": "items/item_sheet",
	"gear": "items/gear_sheet",
	"forge": "items/gear_sheet",
	"node": "world/world_sheets",
	"regions": "world/world_sheets",
	"puppet": "world/world_sheets",
	"building": "home/cave_sheet",
	"star": "meta/meta_sheets",
	"mandates": "meta/meta_sheets",
	"achievements": "meta/meta_sheets",
	"rebirth": "meta/meta_sheets",
	"heavens": "meta/meta_sheets",
	"entry": "meta/meta_sheets",
	"prep": "combat/prep_sheet",
}
const GOALS: Dictionary = {
	"brewing": "alchemy",
	"brew": "alchemy",
	"seek": "adventure",
	"insight": "adventure",
	"heal": "item",
	"explore": "adventure",
	"learn": "sect",
	"equip": "bag",
	"build": "cave",
	"hunt": "adventure",
}
const GROUP_HOME: Dictionary = {
	"gifts": "gifts",
	"garden": "cave",
	"escort": "sect",
	"learn": "sect",
	"mandates": "mandates",
	"chest": "mandates",
	"codex": "codex",
}

static var shell: Node
static var dots: Dictionary = {}
static var welcome: Dictionary = {}
static var sheets: Array[LiveSheet] = []


static func state() -> GameState:
	return Game.sim.state


static func db() -> ContentDB:
	return Game.content


static func lock(feature: String) -> String:
	return Ui.t(LifeInfo.lock_key(state(), db(), feature))


static func dot(key: String) -> int:
	return int(dots.get(key, 0))


static func go(page: String, arg: String = "") -> void:
	var why: String = lock(page)
	if why != "":
		Feel.cue("deny")
		Feel.toast(why, "error")
		return
	if is_instance_valid(shell):
		shell.call("go", page, arg)


static func back() -> void:
	if is_instance_valid(shell):
		shell.call("back")


static func sheet(kind: String, arg: String = "") -> LiveSheet:
	var why: String = lock(kind)
	if why != "":
		Feel.toast(why, "error")
		return null
	var script: GDScript = load("res://ui/%s.gd" % SHEETS[kind])
	return script.call("open", kind, arg)


static func close() -> void:
	if SheetHost.main != null:
		SheetHost.main.close()


static func close_all() -> void:
	if SheetHost.main != null:
		SheetHost.main.close_all()


static func confirm(title: String, text: String, yes: String, on_yes: Callable) -> void:
	SheetHost.main.confirm(title, text, yes, on_yes)


static func follow(goal: Dictionary) -> void:
	var kind: String = str(goal.get("kind", ""))
	var id: String = str(goal.get("id", ""))
	var where: String = str(GOALS.get(kind, "cultivate"))
	if kind == "claim":
		where = str(GROUP_HOME.get(id, "cultivate"))
		id = ""
	if SHEETS.has(where):
		sheet(where, id)
	else:
		go(where, id if id != "" else "goal:" + kind)


## Sends a command, explains a refusal, and refreshes what is on screen.
static func send(kind: String, payload: Dictionary = {}) -> SimResult:
	var result: SimResult = Game.send(SimCommand.new(kind, payload))
	if not result.ok:
		Feel.cue("deny")
		Feel.buzz("deny")
		Feel.toast(Ui.t(result.error_key), "error")
	refresh()
	return result


static func refresh() -> void:
	if is_instance_valid(shell):
		shell.call("refresh")


## Claims a reward and shows it in a ceremony.
static func claim(kind: String, payload: Dictionary, title: String, tier: String = "") -> void:
	var result: SimResult = send(kind, payload)
	if not result.ok:
		return
	var items: Dictionary = result.data.get("items", {})
	celebrate(
		{
			"kind": "chest",
			"title": title,
			"items": items,
			"tier": tier if tier != "" else Look.best_tier(items),
		}
	)


static func celebrate(spec: Dictionary) -> void:
	if CeremonyDirector.main != null:
		CeremonyDirector.main.play(spec)
	elif spec.has("done"):
		(spec["done"] as Callable).call()


static func fight(enemy_id: String) -> void:
	if is_instance_valid(shell):
		shell.call("fight", enemy_id)


static func event(event_id: String, path: String) -> void:
	if is_instance_valid(shell):
		shell.call("event", event_id, path)


static func call_shell(method: String, arg: Variant = null) -> void:
	if is_instance_valid(shell):
		if arg == null:
			shell.call(method)
		else:
			shell.call(method, arg)


## Acts on the result of exploring or starting a mission.
static func travel(data: Dictionary) -> void:
	match str(data.get("action", "")):
		"fight":
			fight(str(data.get("enemy_id", "")))
		"event":
			event(str(data.get("event_id", "")), str(data.get("file", "")))
		_:
			for id: String in LifeInfo.loot_taught(data):
				celebrate(Moments.learned(id))
			var items: Dictionary = LifeInfo.loot_items(data)
			if items.is_empty():
				Feel.toast(Ui.t("ui.toast_loot"), "loot")
			elif Tokens.tier_rank(Look.best_tier(items)) >= 2:
				celebrate({"kind": "loot", "title": Ui.t("ui.found"), "items": items})
			else:
				Feel.cue("claim")
				Feel.toast(" · ".join(JourneyText.loot(data)), "loot")
				call_shell("fly_to_bag")
