class_name MemorySaveFs
extends SaveFs

## In-memory save filesystem for tests.

var files: Dictionary = {}
var fail_rename_to: String = ""


func write_text(path: String, text: String) -> bool:
	files[path] = text
	return true


func read_text(path: String) -> String:
	if not files.has(path):
		return ""
	return str(files[path])


func exists(path: String) -> bool:
	return files.has(path)


func remove_file(path: String) -> bool:
	files.erase(path)
	return true


func rename_file(from_path: String, to_path: String) -> bool:
	if fail_rename_to == to_path:
		fail_rename_to = ""
		return false
	if not files.has(from_path):
		return false
	files[to_path] = files[from_path]
	files.erase(from_path)
	return true


func ensure_dir(_path: String) -> bool:
	return true
