extends Node

const save_path = "user://save.cfg"

var bpm = 120.0
var random_bpm = false
var inverted = false
var final_score = 0
var high_score = 0
var volume = .5
var health_enabled = false

func _ready() -> void:
	load_data()

func _setvolume(value) -> void:
	var bus_index := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func load_data() -> void:
	var cfg = ConfigFile.new()
	if cfg.load(save_path) != OK:
		return 
	high_score = cfg.get_value("scores", "high", 0)
	inverted = cfg.get_value("settings", "inverted", false)
	random_bpm = cfg.get_value("settings", "random_bpm", false)

func save_data() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("scores", "high", high_score)
	cfg.set_value("settings", "inverted", inverted)
	cfg.set_value("settings", "random_bpm", random_bpm)
	cfg.save(save_path)
