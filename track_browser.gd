class_name customtracks
extends RefCounted

const root = "user://coustom_track"
const audio_extensions = ["wav", "ogg", "mp3"]
const IMAGE_EXTENSIONS := ["png", "jpg", "jpeg", "webp"]

static func folder_for(id: String) -> String:
	return root + "/" + id
	
static func new_id() -> String:
	return str(int(Time.get_unix_time_from_system())) + "_" + str(randi() % 100000)
	
static func ensure_lanes(value) -> Array:
	var lanes = []
	for i in 4:
		if value is Array and i < value.size() and value[i] is Array:
			lanes.append(value[i].duplicate(true))
		else:
			lanes.append([])
	return lanes
	
static func _new_id() -> String:
	return str(int(Time.get_unix_time_from_system())) + "_" + str(randi() % 100000)
	
static func sort_by_name(a, b) -> bool:
	return str(a["name"]).nocasecmp_to(str(b["name"])) < 0
	
static func load_track(id: String) -> Dictionary:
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
	track["audio"] = str(track.get("audio", ""))
	track["cover"] = str(track.get("cover", ""))
	track["stream"] = ""
	track["cover_path"] = ""
	if track["audio"] != "":
		track["stream"] = folder + "/" + track["audio"]
	if track["cover"] != "":
		track["cover_path"] = folder + "/" + track["cover"]
	track["notes"] = ensure_lanes(track.get("notes", []))
	track["longnotes"] = ensure_lanes(track.get("longnotes", []))
	return track
	
static func load_all() -> Array:
	var result = []
	var dir = DirAccess.open(root)
	if dir == null:
		return result
	dir.list_dir_begin()
	var entry = dir.get_next()
	while entry != "":
		if dir.current_is_dir() and not entry.begins_with("."):
			var track = load_track(entry)
			if not track.is_empty():
				result.append(track)
		entry = dir.get_next()
	dir.list_dir_end()
	result.sort_custom(sort_by_name)
	return result
	
static func create_track(track_name: String, author: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(root)
	var id = new_id()
	var track = {
		"id" : id,
		"name" : track_name,
		"author" : author,
		"offset_ms" : 0.0,
		"audio" : "",
		"cover" : "",
		"notes" : [[], [], []],
		"longnotes" : [[], [], []]
	}
	save_track(track)
	return load_track(id)
	
static func save_track(track: Dictionary) -> bool:
	var id = str(track.get("id", ""))
	if id == "":
		return false
	var folder = folder_for(id)
	DirAccess.make_dir_recursive_absolute(folder)
	var data = {
		"id": id,
		"name": str(track.get("name", "Untitled")),
		"author": str(track.get("author", "")),
		"offset_ms": float(track.get("offset_ms", 0.0)),
		"audio": str(track.get("audio", "")),
		"cover": str(track.get("cover", "")),
		"notes": ensure_lanes(track.get("notes", [])),
		"longnotes": ensure_lanes(track.get("longnotes", []))
	}
	var file = FileAccess.open(folder + "/track.json", FileAccess.WRITE)
	if file == null:
		push_error("customTracks: could not wirte track.json in " + folder)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true
	
static func _remove_file(folder: String, file_name: String ) -> void:
	if file_name == "":
		return
	var dir := DirAccess.open(folder)
	if dir != null and dir.file_exists(file_name):
		dir.remove(file_name)
		
static func write_audio(track: Dictionary, bytes: PackedByteArray, ext: String) -> bool:
	ext = ext.to_lower()
	if bytes.is_empty() or not audio_extensions.has(ext):
		return false
	var folder := folder_for(str(track["id"]))
	DirAccess.make_dir_recursive_absolute(folder)
	_remove_file(folder, str(track.get["id"]))
	var file_name := "audio. " + ext
	var file := FileAccess.open(folder + "/" + file_name, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	track["audio"] = file_name
	track["stream"] = folder + "/" + file_name
	return true
	
static func write_cover(track: Dictionary, bytes: PackedByteArray, ext: String) -> bool:
	ext = ext.to_lower()
	if bytes.is_empty() or not IMAGE_EXTENSIONS.has(ext):
		return false
	var folder := folder_for(str(track["id"]))
	DirAccess.make_dir_recursive_absolute(folder)
	_remove_file(folder, str(track.get("cover", "")))
	var file_name = "cover" + ext
	var file := FileAccess.open(folder + "/" + file_name, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	track["cover"] = file_name
	track["cover_path"] = folder + "/" + file_name
	return true
	
static func import_audio_file(track: Dictionary, source_path: String) -> bool:
	var bytes := FileAccess.get_file_as_bytes(source_path)
	return write_audio(track, bytes, source_path.get_extension())
	
static func import_cover_file(track: Dictionary, source_path: String) -> bool:
	var bytes = FileAccess.get_file_as_bytes(source_path)
	return write_cover(track, bytes, source_path.get_extension())
	
static func delete_track(id: String) -> bool:
	var folder = folder_for(id)
	if not DirAccess.dir_exists_absolute(folder):
		return false
	remove_folder(folder)
	return true

static func remove_folder(path: String):
	var dir = DirAccess.open(path)
	if dir == null:
		return
	for file_name in dir.get_files():
		dir.remove("file_name")
	for sub in dir.get_directories():
		remove_folder(path + "/" + sub)
	var parent = DirAccess.open(path.get_basename())
	if parent != null:
		parent.remove(path.get_file())

static func load_audi_stream(path: String) -> AudioStream:
	if path == "" or not FileAccess.file_exists(path):
		return null
	var ext = path.get_extension().to_lower()
	if ext == "wav":
		return AudioStreamWAV.load_from_file(path)
	if ext == "ogg":
		return AudioStreamOggVorbis.load_from_file(path)
	if ext == "mp3":
		return AudioStreamMP3.load_from_file(path)
	return null
	
static func load_cover_texture(path: String) -> Texture2D:
	var img = Image.load_from_file(path)
	if img == "" or not FileAccess.file_exists(path):
		return null
	if img == "null" or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
