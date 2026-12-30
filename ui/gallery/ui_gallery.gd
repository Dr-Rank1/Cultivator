extends Control

## Every kit component in every state. Sample words come from the game's own strings.

var scroller: ScrollContainer
var _list: VBoxContainer
var _sheets: SheetHost
var _coins: CurrencyChip


func _ready() -> void:
	var back: ColorRect = ColorRect.new()
	back.color = Tokens.c("ink-night")
	add_child(Kit.fill(back))
	_list = Kit.col([], 24)
	scroller = Kit.scroll(Kit.pad(_list, 32, 48, 96))
	add_child(Kit.fill(scroller))
	_sheets = SheetHost.new()
	add_child(_sheets)
	Feel.shake_target = scroller
	_list.add_child(Kit.label(tr("ui.title"), "LabelTitle", true))
	_buttons()
	_icons()
	_chips()
	_bars()
	_slots()
	_rows()
	_panels()
	_tabs()


func _head(key: String) -> void:
	_list.add_child(Kit.label(tr(key), "LabelHeading"))


func _buttons() -> void:
	_head("ui.breakthrough")
	_list.add_child(Kit.primary(tr("ui.breakthrough"), _open_sheet))
	var off: FeelButton = Kit.primary(tr("ui.breakthrough"))
	off.block(tr("ui.seclusion_locked"))
	_list.add_child(off)
	var on: FeelButton = Kit.button(tr("ui.bag"))
	on.select(true)
	_list.add_child(Kit.row([_wide(Kit.button(tr("ui.bag"))), _wide(on)]))
	var locked: FeelButton = Kit.button(tr("ui.cave"))
	locked.block(tr("ui.seclusion_locked"))
	_list.add_child(
		Kit.row([_wide(locked), _wide(Kit.button(tr("ui.exit_confirm"), _ask, "ButtonDanger"))])
	)
	var claimable: FeelButton = Kit.button(tr("ui.claim"), Callable(), "ButtonClaim")
	claimable.set_dot(1)
	var fresh: FeelButton = Kit.button(tr("ui.alchemy"), Callable(), "ButtonSecondary", "furnace")
	fresh.set_new(true)
	_list.add_child(Kit.row([_wide(claimable), _wide(fresh)]))


func _icons() -> void:
	_head("ui.seclusion")
	var a: FeelButton = FeelButton.round_icon("seclusion", tr("ui.seclusion"), Callable())
	var b: FeelButton = FeelButton.round_icon("pills", tr("ui.bag"), Callable())
	b.set_dot(3)
	var c: FeelButton = FeelButton.round_icon("techniques", tr("ui.training"), Callable())
	c.select(true)
	c.set_new(true)
	var d: FeelButton = FeelButton.round_icon("wander", tr("ui.wander"), Callable())
	d.block(tr("ui.seclusion_locked"), true)
	_list.add_child(Kit.flow([a, b, c, d], 32))


func _chips() -> void:
	_head("item.stones")
	_coins = CurrencyChip.new("stones")
	_coins.show_value(1250)
	var insight: CurrencyChip = CurrencyChip.new("insight", "Gold", Tokens.c("gold"))
	insight.show_value(42)
	var add: FeelButton = FeelButton.round_icon("up", tr("ui.claim"), _add, 96, false)
	_list.add_child(Kit.flow([_coins, insight, add, Kit.delta("12", true), Kit.delta("8", false)]))
	_list.add_child(
		Kit.flow(
			[
				Kit.filter(tr("ui.bag"), true, Callable()),
				Kit.filter(tr("ui.alchemy"), false, Callable()),
				Kit.chip(tr("ui.injured"), "injury", "Red")
			]
		)
	)


func _bars() -> void:
	_head("ui.qi")
	for pair: Array in [["BarQi", 0.95, 0.0], ["BarHP", 0.6, 0.3], ["BarGold", 0.4, 0.0]]:
		var bar: ProgressBarFancy = ProgressBarFancy.new(pair[0])
		bar.show_ratio(pair[1], true, pair[2])
		_list.add_child(Kit.row([bar, Kit.line(Kit.num(pair[1] * 100))]))
	_list.add_child(Kit.slider(0.6, func(_v: float) -> void: pass, tr("ui.settings")))
	_list.add_child(Kit.field(tr("ui.title")))


func _slots() -> void:
	_head("ui.artifacts")
	var grid: GridContainer = Kit.grid(5, 24)
	var names: Array[String] = ["herb", "pill", "core", "weapon", "ring"]
	for i: int in 5:
		var slot: RarityFrame = RarityFrame.new(Tokens.tiers()[i], Kit.icon(names[i]))
		slot.set_count(12 * (i + 1))
		slot.acted.connect(
			func() -> void: Feel.reward_burst(slot.get_global_rect().get_center(), slot.tier)
		)
		grid.add_child(slot)
	var picked: RarityFrame = RarityFrame.new("spirit", Kit.icon("robe"))
	picked.select(true)
	var locked: RarityFrame = RarityFrame.new("earth", Kit.icon("robe"))
	locked.set_locked(true)
	var claimable: RarityFrame = RarityFrame.new("heaven", Kit.icon("gift"))
	claimable.set_dot(1)
	var fresh: RarityFrame = RarityFrame.new("mortal", Kit.icon("ore"))
	fresh.set_new(true)
	fresh.set_hint(true)
	for slot: RarityFrame in [picked, locked, claimable, fresh, RarityFrame.new("empty")]:
		grid.add_child(slot)
	_list.add_child(grid)
	var glyphs: HBoxContainer = Kit.row([], 24, true)
	for element: String in Tokens.table("elements"):
		glyphs.add_child(ElementGlyph.new(element, 80))
	_list.add_child(glyphs)
	_list.add_child(
		Kit.row(
			[
				SealStamp.new("seal_peak"),
				SealStamp.new("seal_crane", "azure"),
				SealStamp.new("seal_lotus", "jade"),
				SealStamp.new("道", "gold")
			],
			24,
			true
		)
	)


func _rows() -> void:
	_head("ui.mandates")
	_list.add_child(
		RewardRow.of("mandate", tr("ui.breath"), tr("ui.qi")).reward("stones", "50").act(
			tr("ui.claim"), Callable(), "ButtonClaim"
		)
	)
	_list.add_child(
		RewardRow.of("hunt", tr("ui.training"), tr("region.misty_woods")).act(
			tr("ui.wander"), Callable()
		)
	)
	_list.add_child(RewardRow.of("gather", tr("item.qi_pill"), tr("ui.alchemy")).done())
	_list.add_child(RewardRow.of("cave", tr("ui.cave")).locked(tr("ui.seclusion_locked")))


func _panels() -> void:
	_head("ui.offline_title")
	_list.add_child(
		Kit.panel(
			"PanelLacquer",
			Kit.col(
				[
					Kit.label(tr("realm.foundation"), "LabelTitle", true),
					Kit.label(tr("ui.exit_body"), "LabelMuted", true)
				]
			)
		)
	)
	var glyphs: HBoxContainer = Kit.row([], 16, true)
	for element: String in Tokens.table("elements"):
		glyphs.add_child(ElementGlyph.new(element, 64))
	(
		_list
		. add_child(
			(
				Kit
				. panel(
					"PanelScroll",
					(
						Kit
						. col(
							[
								Kit.label(tr("technique.basic_strike"), "LabelInkHeading", true),
								Kit.label(tr("ui.exit_body"), "LabelInk", true),
								Kit.label(tr("ui.qi"), "LabelInkMuted", true),
								Kit.row(
									[
										Kit.label(tr("ui.perfect"), "LabelInkGood", true),
										Kit.label(tr("ui.miss"), "LabelInkBad", true)
									]
								),
								glyphs,
								Kit.row(
									[
										RarityFrame.new("heaven", Kit.icon("weapon")),
										Kit.button(tr("ui.continue"))
									],
									24,
									true
								),
							]
						)
					)
				)
			)
		)
	)
	_list.add_child(
		Kit.panel(
			"ToastCard",
			Kit.row([Kit.glyph("treasure", 44, Tokens.c("gold")), Kit.label(tr("ui.toast_loot"))])
		)
	)
	_list.add_child(
		Kit.panel(
			"ToastError",
			Kit.row(
				[
					Kit.glyph("injury", 44, Tokens.c("cinnabar-text")),
					Kit.label(tr("ui.seclusion_locked"))
				]
			)
		)
	)
	_list.add_child(Kit.panel("Tooltip", Kit.label(tr("ui.exit_body"), "LabelChip")))
	_list.add_child(
		Kit.button(tr("ui.toast_loot"), func() -> void: Feel.toast(tr("ui.toast_loot"), "loot"))
	)


func _tabs() -> void:
	var bar: TabBarGame = TabBarGame.new(["cultivate", "adventure", "cave", "sect", "dao"])
	bar.light("cultivate")
	bar.lock("sect", tr("ui.seclusion_locked"))
	bar.set_dot("adventure", 1)
	bar.set_dot("dao", 12)
	bar.picked.connect(bar.light)
	_list.add_child(bar)


func _wide(node: Control) -> Control:
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return node


func _add() -> void:
	Feel.fly_currency(_list.get_child(1), _coins, "stones")
	_coins.show_value(_coins.value + 400)


func _ask() -> void:
	_sheets.confirm(tr("ui.exit_title"), tr("ui.exit_body"), tr("ui.exit_confirm"), Callable())


func _open_sheet() -> void:
	var body: VBoxContainer = _sheets.open(tr("item.qi_pill"))
	body.add_child(RarityFrame.new("spirit", Kit.icon("pill")))
	body.add_child(Kit.label(tr("ui.exit_body"), "LabelMuted", true))
	_sheets.actions().add_child(Kit.primary(tr("ui.continue"), _sheets.close))
