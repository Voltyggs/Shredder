extends Control

func _draw() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(470, 160), "Score: " + str(Globals.final_score), HORIZONTAL_ALIGNMENT_CENTER, -1, 70, Color(0.0, 0.0, 0.0, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(485, 240), "High Score: " + str(Globals.high_score), HORIZONTAL_ALIGNMENT_CENTER, -1, 40, Color(0.0, 0.0, 0.0, 1.0))
	draw_string(ThemeDB.fallback_font, Vector2(485, 290), "Accuracy: %.1f%%" % Globals.final_accuracy, HORIZONTAL_ALIGNMENT_CENTER, -1, 32, Color(0.0, 0.0, 0.0, 1.0))

func _on_retry_pressed() -> void:
	get_tree().change_scene_to_file("res://Pre start.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Main menu.tscn")
