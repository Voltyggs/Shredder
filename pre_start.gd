extends Control

var shown_value = 120

func _ready() -> void:
	if not $HSlider.value_changed.is_connected(_on_h_slider_value_changed):
		$HSlider.value_changed.connect(_on_h_slider_value_changed)
	shown_value = $HSlider.value
	
func _on_h_slider_value_changed(value: float) -> void:
	shown_value = value
	queue_redraw()

func _draw() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(365, 120), "BPM: " + str(shown_value), HORIZONTAL_ALIGNMENT_CENTER, -1, 32, Color(0.0, 0.0, 0.0, 1.0))


func _on_button_pressed() -> void:
	Globals.bpm = shown_value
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
	get_tree().change_scene_to_file("res://main.tscn")
