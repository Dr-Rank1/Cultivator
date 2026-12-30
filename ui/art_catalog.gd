class_name ArtCatalog
extends RefCounted

## Loads processed ink-wash art. Missing files fall back to empty textures.

## The only portraits in Android builds. export_presets.cfg leaves out the rest.
const SPEAKERS: Array[String] = [
	"mei", "shen_wuya", "lin_qingyan", "su_wan", "tie_heng", "player", "heavenly_dao"
]


static func texture(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


static func region_bg(region_id: String) -> Texture2D:
	var found: Texture2D = texture("res://assets/bg/%s.webp" % region_id)
	if found != null:
		return found
	return texture("res://assets/bg/%s.jpg" % region_id)


static func region_layer(region_id: String, layer: String) -> Texture2D:
	var layered: Texture2D = texture("res://assets/bg/layers/%s_%s.webp" % [region_id, layer])
	if layered != null:
		return layered
	return region_bg(region_id)


static func portrait(portrait_id: String) -> Texture2D:
	var found: Texture2D = texture("res://assets/portraits/%s.webp" % portrait_id)
	if found != null:
		return found
	found = texture("res://assets/portraits/%s.jpg" % portrait_id)
	if found != null:
		return found
	return texture("res://assets/portraits/mist_fox.webp")


static func sect_bg(sect_id: String) -> Texture2D:
	match sect_id:
		"jade_furnace":
			return region_bg("sect_jade")
		"iron_mountain":
			return region_bg("sect_iron")
		_:
			return region_bg("sect_azure")


static func speaker_portrait(speaker_id: String) -> Texture2D:
	return portrait(speaker_id if SPEAKERS.has(speaker_id) else "heavenly_dao")


static func icon(icon_id: String) -> Texture2D:
	var webp: Texture2D = texture("res://assets/icons/%s.webp" % icon_id)
	if webp != null:
		return webp
	return texture("res://assets/icons/%s.svg" % icon_id)


static func backdrop_for_realm(realm_id: String) -> Texture2D:
	match realm_id:
		"qi_condensation":
			return region_bg("azure_peaks")
		"foundation":
			return region_bg("blackwind_canyon")
		"core_formation":
			return region_bg("sunken_jade")
		"nascent_soul":
			return region_bg("frostpeak_ruins")
		_:
			return region_bg("misty_woods")
