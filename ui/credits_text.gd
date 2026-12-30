class_name CreditsText
extends RefCounted

## Turns the Markdown tables in CREDITS.md into readable lines.


static func plain(markdown: String) -> String:
	var out: PackedStringArray = []
	var in_table: bool = false
	for raw: String in markdown.split("\n"):
		var line: String = raw.strip_edges().replace("`", "")
		if line.begins_with("|"):
			if in_table and not line.begins_with("| ---"):
				out.append(_row(line))
			in_table = true
			continue
		in_table = false
		if line.begins_with("#"):
			out.append(line.lstrip("# "))
		elif line != "" or (not out.is_empty() and out[out.size() - 1] != ""):
			out.append(line)
	return "\n".join(out).strip_edges()


static func _row(line: String) -> String:
	var cells: PackedStringArray = []
	for cell: String in line.trim_prefix("|").trim_suffix("|").split("|"):
		cells.append(cell.strip_edges())
	var title: String = cells[0]
	if title.begins_with("assets/"):
		title = title.get_file().get_basename().replace("_", " ")
	cells.remove_at(0)
	return "%s\n%s\n" % [title, " · ".join(cells)]
