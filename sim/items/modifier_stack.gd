class_name ModifierStack
extends RefCounted

## One traceable bonus stack for qi, combat stats, and cooldowns.

var _rows: Array[Dictionary] = []


func add_mod(source: String, stat: String, kind: String, amount: float) -> void:
	if source.is_empty() or stat.is_empty():
		return
	_rows.append({"source": source, "stat": stat, "kind": kind, "amount": amount})


func total(stat: String, base: float) -> float:
	var value: float = base
	for row: Dictionary in _rows:
		if str(row.get("stat", "")) != stat:
			continue
		if str(row.get("kind", "")) == "add":
			value += float(row.get("amount", 0.0))
	for row: Dictionary in _rows:
		if str(row.get("stat", "")) != stat:
			continue
		if str(row.get("kind", "")) == "mult":
			value *= float(row.get("amount", 1.0))
	return value


func explain(stat: String) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	for row: Dictionary in _rows:
		if str(row.get("stat", "")) == stat:
			lines.append(row.duplicate())
	return lines
