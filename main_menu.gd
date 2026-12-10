extends Control
func _ready() -> void:
	CustomTracks.create_track("Test Song", "Me", 128.0)
	print("custom tracks: ", CustomTracks.load_all().size())
func _on_start_pressed() -> void:
	print("pressed start")
	get_tree().change_scene_to_file("res://Pre start.tscn")
	
func _on_options_pressed() -> void:
	print("pressed options")
	get_tree().change_scene_to_file("res://options.tscn")

func _on_exit_pressed() -> void:
	print("pressed exit")
	get_tree().quit()
