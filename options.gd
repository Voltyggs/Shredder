extends Control

func _draw() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(90,90), "Volume: " + str(Globals.volume), HORIZONTAL_ALIGNMENT_CENTER, -1 -1, 36, Color(0.0, 0.0, 0.0, 1.0))

func _on_sound_slider_value_changed(value: float) -> void:
	Globals.volume = value
	Globals._setvolume(Globals.volume)
	queue_redraw()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Main menu.tscn")
