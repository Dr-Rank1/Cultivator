class_name SaveStore
extends RefCounted

## Atomic save, rolling backups, and corrupt-save recovery.

const BACKUP_COUNT: int = 3

var last_message_key: String = ""

var _fs: SaveFs
var _codec: SaveCodec
var _dir: String
var _slot: String


func _init(fs: SaveFs, dir_path: String, slot: String = "slot0") -> void:
	_fs = fs
	_codec = SaveCodec.new()
	_dir = dir_path
	_slot = slot
	_fs.ensure_dir(_dir)


func save_path() -> String:
	return _dir.path_join("%s.json" % _slot)


func temp_path() -> String:
	return _dir.path_join("%s.json.tmp" % _slot)


func backup_path(index: int) -> String:
	return _dir.path_join("%s.bak%d.json" % [_slot, index])


func write_state(state: GameState) -> bool:
	last_message_key = ""
	var text: String = _codec.encode(state)
	if not _fs.write_text(temp_path(), text):
		last_message_key = "error.save_write"
		return false
	if _fs.exists(save_path()) and _try_load(save_path()) != null:
		_rotate_backups()
		if not _fs.rename_file(save_path(), backup_path(1)):
			last_message_key = "error.save_rename"
			return false
	elif _fs.exists(save_path()):
		_fs.remove_file(save_path())
	if not _fs.rename_file(temp_path(), save_path()):
		last_message_key = "error.save_rename"
		if _fs.exists(backup_path(1)) and not _fs.exists(save_path()):
			_fs.rename_file(backup_path(1), save_path())
		return false
	return true


func delete_all() -> void:
	_fs.remove_file(save_path())
	_fs.remove_file(temp_path())
	for i: int in range(1, BACKUP_COUNT + 1):
		_fs.remove_file(backup_path(i))


func export_text(state: GameState) -> String:
	return _codec.encode(state)


func import_text(text: String) -> Variant:
	return _codec.decode(text)


func load_state() -> Variant:
	last_message_key = ""
	var primary: GameState = _try_load(save_path())
	if primary != null:
		return primary
	for i: int in range(1, BACKUP_COUNT + 1):
		var backup: GameState = _try_load(backup_path(i))
		if backup != null:
			last_message_key = "error.save_recovered"
			backup.recovery_key = last_message_key
			return backup
	last_message_key = "error.save_missing"
	return null


func _try_load(path: String) -> Variant:
	if not _fs.exists(path):
		return null
	return _codec.decode(_fs.read_text(path))


func _rotate_backups() -> void:
	if _fs.exists(backup_path(BACKUP_COUNT)):
		_fs.remove_file(backup_path(BACKUP_COUNT))
	for i: int in range(BACKUP_COUNT - 1, 0, -1):
		var src: String = backup_path(i)
		if _fs.exists(src):
			_fs.rename_file(src, backup_path(i + 1))
