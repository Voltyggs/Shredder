extends Control


func _ready() -> void:
	hide()

func _process(delta: float) -> void:
	pass


func _on_resume_pressed() -> void:
	get_tree().paused = false
	hide()

func _on_options_pressed() -> void:
	pass


func _on_exit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Main menu.tscn")
