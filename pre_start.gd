extends Control

var shown_value = 120
var in_overlay := false
var preview_id := 0

func _ready() -> void:
	if not $HSlider.value_changed.is_connected(_on_h_slider_value_changed):
		$HSlider.value_changed.connect(_on_h_slider_value_changed)
	shown_value = $HSlider.value
	for song in Globals.tracks:
		$songselect.add_item(song["name"])
	for c in customtracks.load_all():
		$songselect.add_item(str(c["name"]) + "   (custom)")
	$songselect.select(Globals.track_index)
	$songselect.ensure_current_is_visible()
	$songselect.item_selected.connect(_on_song_selected)
	if in_overlay:
		$songselect.hide()
	if not in_overlay:
		play_preview(Globals.track_index)

func play_preview(index: int) -> void:
	preview_id += 1
	var my_id = preview_id
	var player = $preview
	player.stop()
	player.stream = load_stream_for(index)
	player.play(0.0)
	await get_tree().create_timer(10.0).timeout
	if is_instance_valid(player) and my_id == preview_id:
		player.stop()
func _on_song_selected(index : int) -> void:
	Globals.track_index = index
	play_preview(index)

func _on_h_slider_value_changed(value: float) -> void:
	shown_value = value
	queue_redraw()

func _draw() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(365, 120), "BPM: " + str(shown_value), HORIZONTAL_ALIGNMENT_CENTER, -1, 32, Color(0.0, 0.0, 0.0, 1.0))


func _on_button_pressed() -> void:
	Globals.bpm = shown_value
	Globals.random_bpm = false
	Globals.health_enabled = false
	get_tree().change_scene_to_file("res://main.tscn")


func _on_invert_pressed() -> void:
	shown_value = -shown_value
	queue_redraw()


func _on_random_bpm_pressed() -> void:
	Globals.random_bpm = true
	get_tree().change_scene_to_file("res://main.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Main menu.tscn")

func _on_health_mode_pressed() -> void:
	Globals.bpm = shown_value
	Globals.health_enabled = true
	Globals.random_bpm = false
	get_tree().change_scene_to_file("res://main.tscn")

func load_stream_for(index: int) -> AudioStream:
	if index < Globals.tracks.size():
		return load(Globals.tracks[index]["stream"])
	var customs = customtracks.load_all()
	var custom_index = index - Globals.tracks.size()
	return customtracks.load_audio_stream(customs[custom_index]["stream"])
