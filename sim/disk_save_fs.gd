class_name DiskSaveFs
extends SaveFs

## Real disk adapter using FileAccess and DirAccess.


func write_text(path: String, text: String) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	if not file.store_string(text):
		return false
	file.flush()
	return file.get_error() == OK


func read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return ""
	return file.get_as_text()


func exists(path: String) -> bool:
	return FileAccess.file_exists(path)


func remove_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	return DirAccess.remove_absolute(path) == OK


func rename_file(from_path: String, to_path: String) -> bool:
	if exists(to_path):
		remove_file(to_path)
	return DirAccess.rename_absolute(from_path, to_path) == OK


func ensure_dir(path: String) -> bool:
	return DirAccess.make_dir_recursive_absolute(path) == OK
