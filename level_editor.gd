extends Control

var track: Dictionary = {}

func _ready() -> void:
	track = customtracks.load_track(Globals.editing_track_id)
	if track.is_empty():
		get_tree().change_scene_to_file("res://track_browser.tscn")
		return
	$NameEdit.text = str(track["name"])
	$AuthorEdit.text = str(track["author"])
	$SaveButton.pressed.connect(_on_save_pressed)
	$BackButton.pressed.connect(_on_back_pressed)	
	$ImportAudioButton.pressed.connect(_on_import_audio_pressed)
	$AudioDialog.file_selected.connect(_on_audio_file_selected)
	$CoverButton.pressed.connect(_on_import_cover_pressed)
	$CoverDialog.file_selected.connect(_on_cover_file_selected)
	$PlayButton.pressed.connect(_on_play_pressed)
	$StopButton.pressed.connect(_on_stop_pressed)
	
	_refresh_cover()

func _on_save_pressed() -> void:
	track["name"] = $NameEdit.text
	track["author"] = $AuthorEdit.text
	customtracks.save_track(track)

func _on_back_pressed() -> void:
	$Preview.stop()
	get_tree().change_scene_to_file("res://track_browser.tscn")
func _on_import_audio_pressed() -> void:
	$AudioDialog.popup_centered(Vector2i(700, 500))

func _on_audio_file_selected(path: String) -> void:
	var ok := customtracks.import_audio_file(track, path)
	if ok:
		customtracks.save_track(track)

func _on_play_pressed() -> void:
	if str(track.get("stream", "")) == "":
		return
	$Preview.stream = customtracks.load_audio_stream(track["stream"])
	if $Preview.stream == null:
		return
	$Preview.play()
	
func _on_stop_pressed() -> void:
	$Preview.stop()
	

func _on_import_cover_pressed() -> void:
	$CoverDialog.popup_centered(Vector2i(700, 500))

func _on_cover_file_selected(path: String) -> void:
	var ok := customtracks.import_cover_file(track, path)
	if ok:
		customtracks.save_track(track)
		_refresh_cover()

func _refresh_cover() -> void:
	var cover_path := str(track.get("cover_path", ""))
	if cover_path == "":
		$CoverPreview.texture = null
		return
	$CoverPreview.texture = customtracks.load_cover_texture(cover_path)
