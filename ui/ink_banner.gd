extends Control

## Parallax banner. Drift stops when reduced motion or ink effects are off.

const SPEEDS: Array[float] = [6.0, 12.0, 18.0]

var art_id: String = "misty_woods"
var _layers: Array[TextureRect] = []
var _time: float = 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(0, 220)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer_name: String in ["far", "mid", "near"]:
		var view: TextureRect = TextureRect.new()
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		view.texture = ArtCatalog.region_layer(art_id, layer_name)
		add_child(view)
		_layers.append(view)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var lively: bool = Settings.fx_high and not Settings.reduced_motion
	if not lively:
		for layer: TextureRect in _layers:
			layer.position.x = 0.0
		return
	_time += delta
	for i: int in _layers.size():
		_layers[i].position.x = sin(_time * 0.15 * float(i + 1)) * SPEEDS[i]
