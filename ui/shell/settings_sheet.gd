extends RefCounted

const LICENSES: Array[String] = [
	"res://assets/fonts/OFL-SourceSans3.txt",
	"res://assets/fonts/OFL-CormorantGaramond.txt",
	"res://assets/fonts/OFL-MaShanZheng.txt",
	"res://addons/dialogue_manager/LICENSE",
]
const TOGGLES: Array = [
	["timing_assist", "ui.timing_assist", "goal"],
	["auto_guard", "ui.auto_guard", "guard"],
	["reduced_motion", "ui.reduced_motion", "rest"],
	["haptics_off", "ui.haptics_off", "lightning"],
	["large_text", "ui.large_text", "info"],
	["tilt", "ui.tilt", "adventure"],
	["chinese_units", "ui.chinese_units", "coins"],
]
const VOLUMES: Array[String] = ["master_volume", "music_volume", "sfx_volume"]


static func open(kind: String, _arg: String) -> LiveSheet:
	if kind == "credits":
		return LiveSheet.open(Ui.t("ui.credits"), kind, _credits)
	return LiveSheet.open(
		Ui.t("ui.settings"),
		kind,
		_fill,
		func() -> String:
			var parts: Array = [Settings.quality]
			for t: Array in TOGGLES:
				parts.append(Settings.get(t[0]))
			return str(parts)
	)


static func _fill(sheet: LiveSheet) -> void:
	var side: float = Look.tune("crest_small")
	var gear: TextureRect = Kit.picture(Kit.icon("settings"))
	gear.self_modulate = Tokens.c("gold")
	var art: Control = Crest.stage(gear, side, Tokens.c("jade"), 0.6)
	var shown: String = "%s: %s" % [Ui.t("ui.quality"), Ui.t("quality_fx." + Settings.quality)]
	var lines: Array = [
		Kit.label(Ui.t("ui.settings_head"), "LabelHeading"),
		(
			Crest
			. chips(
				[
					Kit.chip(shown, "sparkle", "Jade"),
					Kit.chip("%s %s" % [Ui.t("ui.version"), Game.version_text]),
				]
			)
		),
	]
	sheet.add(Crest.side("misty_woods", art, lines))
	if sheet.body.has_meta("seen") and not Feel.calm():
		gear.offset_transform_enabled = true
		(
			Ui
			. tween(gear)
			. set_trans(Tween.TRANS_BACK)
			. set_ease(Tween.EASE_OUT)
			. tween_property(gear, "offset_transform_rotation", 0.0, 0.5)
			. from(-PI * 0.5)
		)
	sheet.body.set_meta("seen", true)
	sheet.add(Ui.heading(Ui.t("ui.sound")))
	var sound: VBoxContainer = Kit.col([], 0)
	for key: String in VOLUMES:
		var title: Label = Kit.label(Ui.t("ui." + key), "LabelMuted")
		title.size_flags_stretch_ratio = 0.5
		var slider: HSlider = Kit.slider(float(Settings.get(key)), _volume.bind(key), title.text)
		slider.drag_ended.connect(func(_c: bool) -> void: Settings.save_to_disk())
		sound.add_child(Kit.row([title, slider]))
	sheet.add(Kit.panel("RowCard", sound))
	sheet.add(Ui.heading(Ui.t("ui.quality")))
	var levels: HFlowContainer = Kit.flow([], 8)
	for level: String in Tokens.table("quality"):
		levels.add_child(
			Kit.filter(Ui.t("quality_fx." + level), Settings.quality == level, _quality.bind(level))
		)
	sheet.add(levels)
	sheet.add(Ui.heading(Ui.t("ui.comfort")))
	for t: Array in TOGGLES:
		var on: bool = bool(Settings.get(t[0]))
		var row: RewardRow = RewardRow.of(t[2], Ui.t(t[1]))
		row.act(
			Ui.t("ui.on" if on else "ui.off"),
			_toggle.bind(t[0]),
			"ButtonSelected" if on else "ButtonSecondary"
		)
		row.action.cue = "toggle"
		row.action.accessibility_name = "%s: %s" % [Ui.t(t[1]), row.action.text]
		sheet.add(row)
	sheet.add(RewardRow.of("event", Ui.t("ui.language")).reward("", Ui.t("ui.english")))
	sheet.add(Ui.heading(Ui.t("ui.save_data")))
	(
		sheet
		. add(
			(
				Kit
				. row(
					[
						Ui.button(Ui.t("ui.export_save"), _export, "up"),
						Ui.button(Ui.t("ui.import_save"), _ask_import, "down"),
					]
				)
			)
		)
	)
	sheet.add(
		Ui.button(
			Ui.t("ui.delete_save"),
			Nav.confirm.bind(
				Ui.t("ui.delete_save"), Ui.t("ui.delete_ask"), Ui.t("ui.delete_save"), _delete
			),
			"dismantle",
			"ButtonDanger"
		)
	)
	(
		sheet
		. add(
			(
				Kit
				. row(
					[
						Ui.button(Ui.t("ui.credits"), Nav.sheet.bind("credits", ""), "library"),
						Ui.button(Ui.t("ui.copy_diagnostics"), _diagnose, "info"),
					]
				)
			)
		)
	)

	DebugHooks.attach("sheet", sheet.body, Nav.shell)
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _volume(value: float, key: String) -> void:
	Settings.set(key, value)
	Audio.refresh_volumes()


static func _toggle(key: String) -> void:
	Settings.set(key, not bool(Settings.get(key)))
	_apply()


static func _quality(level: String) -> void:
	Settings.set_quality(level)
	_apply()


static func _apply() -> void:
	Settings.save_to_disk()
	LiveSheet.refresh_all()
	if is_instance_valid(Nav.shell):
		ShellChrome.refresh_fonts(Nav.shell)
		Nav.call_shell("rebuild")


static func _export() -> void:
	DisplayServer.clipboard_set(Save.export_text())
	Feel.toast(Ui.t("ui.export_ok"), "good")


static func _diagnose() -> void:
	DisplayServer.clipboard_set(ShellChrome.diagnostics_text())
	Feel.toast(Ui.t("ui.diagnostics_ok"), "good")


static func _ask_import() -> void:
	Nav.confirm(Ui.t("ui.import_save"), Ui.t("ui.import_ask"), Ui.t("ui.import_save"), _import)


static func _import() -> void:
	if GameSession.import_save(DisplayServer.clipboard_get()):
		Game.combat = null
		Game.tribulation = null
		Nav.call_shell("reset")
		Feel.toast(Ui.t("ui.import_ok"), "good")
	else:
		Feel.toast(Ui.t("ui.import_bad"), "error")


static func _delete() -> void:
	Save.delete_save()
	GameSession.begin_fresh()
	Nav.call_shell("reset")


static func _credits(sheet: LiveSheet) -> void:
	var sections: PackedStringArray = FileAccess.get_file_as_string("res://CREDITS.md").split(
		"\n## "
	)
	var side: float = Look.tune("crest_side")
	var moon: TextureRect = Kit.picture(Kit.art("moon"))
	moon.add_child(Kit.fill(Ui.brush(Look.glyph("title"), int(side * 0.5), Tokens.c("ink-night"))))
	var lines: Array = [
		Kit.label(Ui.t("ui.title"), "LabelTitle"),
		Kit.label(Ui.t("ui.credits_head"), "LabelMuted"),
	]
	sheet.add(Crest.side("azure_peaks", Crest.stage(moon, side, Tokens.c("jade"), 0.7), lines))
	for i: int in range(1, sections.size()):
		var cut: int = sections[i].find("\n")
		var card: VBoxContainer = (
			Kit
			. col(
				[
					(
						Kit
						. row(
							[
								Kit.glyph(_mark(i), 48, Tokens.c("gold")),
								Ui.heading(sections[i].left(cut).strip_edges()),
							]
						)
					),
					Kit.label(CreditsText.plain(sections[i].substr(cut)), "LabelCaption"),
				]
			)
		)
		sheet.add(Kit.panel("RowCard", card))
	var parts: PackedStringArray = []
	for path: String in LICENSES:
		if FileAccess.file_exists(path):
			parts.append(FileAccess.get_file_as_string(path))
	parts.append(Engine.get_license_text())
	for part: String in parts:
		sheet.add(Kit.label(part, "LabelCaption"))
	sheet.act(Ui.primary(Ui.t("ui.continue"), Nav.close))


static func _mark(i: int) -> String:
	var marks: Array = Look.data().get("credit_marks", ["library"])
	return str(marks[(i - 1) % marks.size()])
