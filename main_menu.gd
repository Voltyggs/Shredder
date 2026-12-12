extends Control
func _ready() -> void:
	#customtracks.create_track("Test Song", "Me")
	#print("custom tracks: ", customtracks.load_all().size())
	pass
func _on_start_pressed() -> void:
	print("pressed start")
	get_tree().change_scene_to_file("res://track_browser.tscn")
	
func _on_options_pressed() -> void:
	print("pressed options")
	get_tree().change_scene_to_file("res://options.tscn")

func _on_exit_pressed() -> void:
	print("pressed exit")
	get_tree().quit()
