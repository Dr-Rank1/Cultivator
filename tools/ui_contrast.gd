extends RefCounted

## Measures text contrast in a captured frame, label by label.


static func measure(root: Control, image: Image) -> Dictionary:
	var ratios: Array[float] = []
	var worst: String = ""
	var low: float = 99.0
	var k: float = float(image.get_width()) / root.get_viewport_rect().size.x
	for node: Node in root.find_children("*", "Label", true, false):
		var label: Label = node
		if not label.is_visible_in_tree() or label.text.strip_edges().length() < 3:
			continue
		if label.modulate.a < 0.9 or _faded(label):
			continue
		var box: Rect2 = label.get_global_rect()
		if not _inside(label, box):
			continue
		var r: float = _ratio(image, Rect2i(box.position * k, box.size * k), label)
		if r <= 0.0:
			continue
		ratios.append(r)
		if r < low:
			low = r
			worst = label.text.left(40)
	ratios.sort()
	if ratios.is_empty():
		return {"n": 0}
	return {
		"n": ratios.size(),
		"median": snappedf(ratios[floori(ratios.size() / 2.0)], 0.1),
		"p10": snappedf(ratios[floori(ratios.size() / 10.0)], 0.1),
		"low": snappedf(low, 0.1),
		"worst": worst,
	}


static func _faded(node: Node) -> bool:
	while node is CanvasItem:
		if (node as CanvasItem).modulate.a < 0.9:
			return true
		node = node.get_parent()
	return false


static func _inside(node: Control, box: Rect2) -> bool:
	if not node.get_viewport_rect().encloses(box):
		return false
	var up: Node = node.get_parent()
	while up is Control:
		if (up as Control).clip_contents and not (up as Control).get_global_rect().encloses(box):
			return false
		up = up.get_parent()
	return true


static func _ratio(image: Image, box: Rect2i, label: Label) -> float:
	box = box.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if box.size.x < 8 or box.size.y < 8:
		return 0.0
	var ink: float = _lum(label.get_theme_color("font_color"))
	var seen: Array[float] = []
	var step: int = maxi(2, int(sqrt(box.get_area() / 600.0)))
	for y: int in range(box.position.y, box.end.y, step):
		for x: int in range(box.position.x, box.end.x, step):
			seen.append(_lum(image.get_pixel(x, y)))
	seen.sort()
	var ground: float = seen[seen.size() / 2]
	return (maxf(ink, ground) + 0.05) / (minf(ink, ground) + 0.05)


static func _lum(c: Color) -> float:
	var l: Color = c.srgb_to_linear()
	return 0.2126 * l.r + 0.7152 * l.g + 0.0722 * l.b
