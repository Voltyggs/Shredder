class_name customtracks
extends RefCounted

const root = "user://coustom_track"
const audio_extensions = ["wav", "ogg", "mp3"]
const IMAGE_EXTENSIONS := ["png", "jpg", "jpeg", "webp"]

static func folder_for(id: String) -> String:
	return root + "/" + id
	
static func new_id() -> String:
	return str(int(Time.get_unix_time_from_system())) + "_" + str(randi() % 100000)
	
static func fix_lanes(value) -> Array:
	var lanes = []
	for i in 4:
		if value is Array and i < value.size() and value[i] is Array:
			lanes.append(value[i].duplicate(true))
		else:
			lanes.append([])
	return lanes
	
static func _new_id() -> String:
	return str(int(Time.get_unix_time_from_system())) + "_" + str(randi() % 100000)
	
static func load_track(id: string) -> Dictionary:
	var folder = folder_for(id)
	var path = folder + "/track.json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return {}
	var track = parsed
	track["id"] = id
	track["folder"] = folder
	track["custom"] = true
	track["name"] = str(track.get("name", "untiteld"))
	track["author"] = str(track.get("author", ""))
	track["bpm"] = float(track.get("bpm", "120"))
	track["track_offset"] = float(track.get("offset_ms", "0.0"))
	
