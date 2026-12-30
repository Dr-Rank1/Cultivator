extends Control

## One button per ceremony. Run tools/ceremony_demo.tscn.

const Stage: GDScript = preload("res://tests/ui_stage.gd")


func _ready() -> void:
	theme = Kit.theme()
	GameSession.begin_fresh()
	Stage.mid(Stage.begin())
	add_child(Ui.cover(Look.night("misty_woods")))
	add_child(Ui.veil(Tokens.c("ink-night", 0.6)))
	var grid: GridContainer = Kit.grid(2)
	add_child(Kit.fill(Kit.scroll(Kit.pad(grid, 32, 64, 64))))
	var director: CeremonyDirector = CeremonyDirector.new()
	var specs: Dictionary = Stage.ceremonies()
	for id: String in specs:
		var node: FeelButton = Ui.button(
			id.capitalize(), func() -> void: director.play(Stage.ceremonies()[id])
		)
		node.custom_minimum_size = Vector2(480, 128)
		grid.add_child(node)
	add_child(director)
