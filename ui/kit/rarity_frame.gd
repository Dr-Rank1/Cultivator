class_name RarityFrame
extends FeelButton

## Slot in the one rarity language: frame, glow, and a shimmer for Immortal.

static var _animated: int = 0

var tier: String = "mortal"
var art_node: TextureRect
var count_node: Label
var _glow: TextureRect
var _pick: TextureRect
var _lock: TextureRect
var _hint: TextureRect
var _counted: bool = false


func _init(tier_name: String = "mortal", texture: Texture2D = null, extent: float = 0.0) -> void:
	setup("", "Slot_Mortal", Callable())
	var side: float = maxf(extent if extent > 0.0 else Tokens.px("slot"), Tokens.px("touch"))
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_glow = Kit.glow(Color.TRANSPARENT)
	_glow.show_behind_parent = true
	add_child(Kit.fill(_glow, -side * 0.3))
	art_node = Kit.picture(texture)
	add_child(Kit.fill(art_node, side * 0.2))
	_pick = Kit.picture(Kit.tex("slot_select"))
	_pick.visible = false
	add_child(Kit.fill(_pick))
	count_node = Kit.line("", "LabelScene")
	count_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_node.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_child(Kit.fill(count_node, side * 0.08))
	set_tier(tier_name)


func set_tier(tier_name: String) -> void:
	tier = tier_name
	theme_type_variation = "Slot_" + tier.capitalize()
	var strength: float = Tokens.tier_value("rarity_glow", tier)
	_glow.self_modulate = Tokens.tier_color(tier, strength)
	_glow.visible = strength > 0.0
	if tier == "immortal" and not Settings.reduced_motion and material == null:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = load("res://ui/fx/shimmer.gdshader")
		material = mat


func set_count(amount: float) -> void:
	count_node.text = Kit.num(amount) if amount > 1.0 else ""


func select(on: bool) -> void:
	_pick.visible = on


func set_locked(on: bool) -> void:
	art_node.modulate.a = Tokens.px("dim") if on else 1.0
	if on and _lock == null:
		_lock = Kit.glyph("lock", 0, Tokens.c("text-light"))
		add_child(Kit.fill(_lock, custom_minimum_size.x * 0.34))
	if _lock != null:
		_lock.visible = on


## Suggestion mark for better gear.
func set_hint(on: bool) -> void:
	if on and _hint == null:
		_hint = Kit.glyph("up", 0, Tokens.c("jade"))
		add_child(Kit.pin(_hint, Vector2(0, 0), Vector2(36, 36), Vector2(28, 28)))
	if _hint != null:
		_hint.visible = on


func _ready() -> void:
	if _glow.visible and not Settings.reduced_motion and _animated < Tokens.budget("glows"):
		_animated += 1
		_counted = true
		Feel.loop(_glow, "modulate:a", 0.5, 1.0, Tokens.t("pulse") * 1.5)


func _exit_tree() -> void:
	if _counted:
		_animated -= 1
		_counted = false
