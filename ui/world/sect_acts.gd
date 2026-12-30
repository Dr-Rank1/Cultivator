class_name SectActs
extends RefCounted

## Commands sent from the sect screen.


static func start(id: String) -> void:
	var pay: float = float(SectMissions.record(Nav.db(), id).get("contribution", 0))
	var kind: String = str(SectMissions.record(Nav.db(), id).get("kind", ""))
	var result: SimResult = Nav.send("start_mission", {"mission_id": id})
	if not result.ok:
		return
	if kind == "hunt":
		Nav.travel(result.data)
	elif kind == "deliver":
		paid(pay)


static func claim() -> void:
	var pay: float = float(
		SectMissions.record(Nav.db(), Nav.state().sect_mission).get("contribution", 0)
	)
	if Nav.send("claim_mission").ok:
		paid(pay)


static func paid(pay: float) -> void:
	Nav.celebrate(
		{
			"kind": "loot",
			"title": Ui.t("ui.mission_done"),
			"items": {"contribution": pay},
			"tier": "spirit"
		}
	)


static func learn(id: String) -> void:
	if Nav.send("learn_technique", {"technique_id": id}).ok:
		Nav.celebrate(Moments.learned(id))


static func buy(id: String) -> void:
	if Nav.send("buy_shop", {"shop_id": id}).ok:
		Feel.cue("claim")
		Feel.toast(Look.named(Nav.db().sect_shop, id), "loot")
		Nav.call_shell("fly_to_bag")


static func rival() -> void:
	var result: SimResult = Nav.send("start_rival")
	if result.ok:
		Nav.travel(result.data)


static func leave() -> void:
	Nav.confirm(
		Ui.t("ui.sect_leave"),
		Ui.t("ui.leave_ask"),
		Ui.t("ui.sect_leave"),
		Nav.send.bind("leave_sect", {})
	)


## The lesson the master offers first, shown large above the others.
static func lesson(id: String) -> Control:
	var s: GameState = Nav.state()
	var db: ContentDB = Nav.db()
	var tech: Dictionary = db.techniques[id]
	var need: int = int(tech.get("rank_needed", 0))
	var cost: float = float(tech.get("learn_cost", 0))
	var block: String = HallInfo.price_block(s, need, cost)
	var tone: Color = Tokens.element(CombatInfo.element(db, id))
	var side: float = Look.tune("crest_side")
	var art: Control = Crest.stage(Look.badge(id, 0, side * 0.7), side, tone, 0.7)
	var tags: Array = [Kit.chip(Kit.num(cost), "rank", "Gold" if block == "" else "Red")]
	if block == "error.sect_rank":
		tags.append(Kit.chip(Ui.t("ui.reach", Ui.t("sect.rank_%d" % need)), "lock"))
	var lines: Array = [
		Kit.label(
			Ui.t("ui.lesson_now" if block == "" else "ui.lesson_next"),
			"LabelChipGood" if block == "" else "LabelChipGold"
		),
		Kit.label(Look.item_name(id), "LabelHeading"),
		Kit.label(JourneyText.technique(id), "LabelCaption"),
		Crest.chips(tags),
	]
	return Crest.side(Look.of("sects", s.sect_id, [])[0], art, lines)
