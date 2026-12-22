class_name SaveFs
extends RefCounted

## Filesystem adapter so save tests can inject a failing rename.


func write_text(_path: String, _text: String) -> bool:
	return false


func read_text(_path: String) -> String:
	return ""


func exists(_path: String) -> bool:
	return false


func remove_file(_path: String) -> bool:
	return false


func rename_file(_from_path: String, _to_path: String) -> bool:
	return false


func ensure_dir(_path: String) -> bool:
	return false
