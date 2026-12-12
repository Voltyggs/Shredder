extends Control
var combined_tracks = []

func _ready() -> void:
	$TrackList.item_selected.connect(_on_item_selected)
	$NewTrackButton.pressed.connect(_on_new_track_pressed)
	$EditButton.pressed.connect(_on_edit_pressed)
	$DeleteButton.pressed.connect(_on_delete_pressed)
	$BackButton.pressed.connect(_on_back_pressed)
	$PlayButton.pressed.connect(_on_play_pressed)
	
	_refresh_list()

func _refresh_list() -> void:
	combined_tracks.clear()
	$TrackList.clear()

	for i in Globals.tracks.size():
		var data = Globals.tracks[i]
		combined_tracks.append({"source": "builtin", "index": i, "data": data})
		var label = str(data["name"]) + "   best: " + str(Globals.best_for(i))
		$TrackList.add_item(label)

	var customs = customtracks.load_all()
	for c in customs:
		combined_tracks.append({"source": "custom", "index": -1, "data": c})
		var author_part = ""
		if str(c.get("author", "")) != "":
			author_part = "  by " + str(c["author"])
		$TrackList.add_item(str(c["name"]) + author_part + "   (custom)")

	_update_buttons()

func _update_buttons() -> void:
	var selected = $TrackList.get_selected_items()
	var has_selection = selected.size() > 0
	var is_custom = false
	if has_selection:
		is_custom = combined_tracks[selected[0]]["source"] == "custom"
	$EditButton.disabled = not has_selection
	$DeleteButton.disabled = not is_custom

func _on_item_selected(_index: int) -> void:
	_update_buttons()

func _on_new_track_pressed() -> void:
	var track = customtracks.create_track("New Track", "")
	Globals.editing_track_id = track["id"]
	get_tree().change_scene_to_file("res://level_editor.tscn")

func _on_edit_pressed() -> void:
	var selected = $TrackList.get_selected_items()
	if selected.is_empty():
		return
	var entry = combined_tracks[selected[0]]
	if entry["source"] == "custom":
		Globals.editing_track_id = entry["data"]["id"]
		get_tree().change_scene_to_file("res://level_editor.tscn")
	else:
		_clone_builtin_for_editing(entry["data"])

func _clone_builtin_for_editing(builtin_data: Dictionary) -> void:
	var track = customtracks.create_track(str(builtin_data["name"]) + " (copy)", "",)
	track["notes"] = builtin_data["notes"].duplicate(true)
	track["longnotes"] = builtin_data["longnotes"].duplicate(true)
	customtracks.save_track(track)
	Globals.editing_track_id = track["id"]
	get_tree().change_scene_to_file("res://level_editor.tscn")

func _on_delete_pressed() -> void:
	var selected = $TrackList.get_selected_items()
	if selected.is_empty():
		return
	var entry = combined_tracks[selected[0]]
	if entry["source"] != "custom":
		return
	customtracks.delete_track(entry["data"]["id"])
	_refresh_list()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://Main menu.tscn")

func _on_play_pressed() -> void:
	var selected = $TrackList.get_selected_items()
	if selected.is_empty():
		return
	var entry = combined_tracks[selected[0]]
	if entry["source"] == "builtin":
		Globals.selected_index = entry["index"]
		Globals.selected_track  = entry["data"]
	else:
		Globals.selected_index = -1
		Globals.selected_track = customtracks.load_track(entry["data"]["id"])
	if str(Globals.selected_track.get("stream", "")) == "":
		return
	get_tree().change_scene_to_file("res://Pre start.tscn")
