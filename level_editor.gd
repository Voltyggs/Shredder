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

func _on_save_pressed() -> void:
	track["name"] = $NameEdit.text
	track["author"] = $AuthorEdit.text
	customtracks.save_track(track)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://track_browser.tscn")

func _on_import_audio_pressed() -> void:
	$AudioDialog.popup_centered(Vector2i(700, 500))

func _on_audio_file_selected(path: String) -> void:
	var ok := customtracks.import_audio_file(track, path)
	if ok:
		customtracks.save_track(track)
