extends Node

const save_path = "user://save.cfg"

var bpm = 120.0
var random_bpm = false
var inverted = false
var final_score = 0
var high_score = 0
var volume = .5
var health_enabled = false
var track_index = 0
var final_accuracy = 0.00
var track_best = {}
var editing_track_id: String = ""
var selected_track: Dictionary = {}
var selected_index := -1
var background_index := 0
var mirror_lanes := false
var speed := 1.0
var lead_in_ms := 0.0
var practice_enabled = false
var practice_start := 0.0
var practice_end := 0.0

var hit_sound_paths = [
	"res://shredder track e3.wav",
	"res://shredder track e4.wav",
	"res://shredder track e5.wav",
	"res://shredder track e6.wav"
	
]

var tracks = [
	{
		"name": "16 bit thingy",
		"stream": "res://16-Bit Beat Em All _Clement Panchout.wav",
				"notes": [
			[2, 4, 6, 8, 14, 16, 18, 24, 26, 28, 32, 34, 36, 38, 40, 42, 44, 46, 48, 53, 54, 56, 58, 62, 68, 70, 72, 74, 76, 78, 80],
			[3, 5, 7, 9, 13, 17, 19, 21, 25, 29, 31, 33, 35, 39, 41, 43, 45, 47, 49, 52, 54, 60, 61, 63, 65, 69, 71, 73, 77, 79],
			[4, 6, 11, 12, 16, 22, 24, 28, 30.5, 36.5, 38, 42, 48, 50, 52, 55, 58, 60, 62, 68, 70, 72, 76, 78, 80],
			[5, 7, 11, 15, 17, 21, 25, 27, 29.5, 31, 33, 37.5, 39, 41, 43, 49, 51, 53, 55, 63, 65, 67, 76, 78, 80]
		],
		"longnotes": [
			[[10, 2], [20, 2], [50, 2], [64, 3]],
			[[14, 1.5], [26, 2], [36, 1.5], [56, 2], [74, 1.5]],
			[[8, 2], [18, 3], [32, 2], [44, 2], [64, 2]],
			[[12, 2], [22, 2], [34, 2], [46, 2], [58, 2], [70, 4]]
		]
	},
	{
		"name": "confusion and despair",
		"stream": "res://shredder custom track 1.wav",
		"notes": [
			[0, 1.5, 3.5, 4, 5.5, 7.5, 8, 9.5, 11.5, 12, 13.5, 15.5, 20, 21.5, 23.5, 24, 25.5, 27.5, 28, 29.5, 31.5, 32, 33, 34, 35, 36, 37.5, 39.5, 40, 41.5, 43.5, 44, 45.5, 47.5, 48, 49.5, 51.5],
			[2, 6, 10, 14, 16, 17, 18, 19, 22, 26, 30, 32, 33, 34, 35, 38, 42, 46, 50],
			[],
			[17, 19, 19.5, 21, 23, 23.5, 25, 27, 27.5, 29, 31, 31.5, 37, 39, 39.5, 41, 43, 43.5]
		],
		"longnotes": [
			[],
			[],
			[[0, 3.5], [4, 3.5], [8, 3.5], [12, 3.5], [16, 3.5], [20, 3.5], [24, 3.5], [28, 3.5], [32, 3.5], [36, 3.5], [40, 3.5], [44, 3.5]],
			[]
		]
	},
	{
		"name" : "lard",
		"stream" : "res://lard.wav",
		"notes": [
			[4, 5.5, 8, 9.5, 12, 13.5, 16, 17.5, 20, 21.5, 24, 25.5, 28, 29.5, 31.5],
			[6, 10, 14, 18, 22, 26, 30],
			[],
			[4.5, 6.5, 8.5, 10.5, 12.5, 14.5, 16.5, 18.5, 20.5, 22.5, 24.5, 26.5, 28.5, 30.5]
		],
		"longnotes": [
			[],
			[],
			[[6, 2], [14, 2], [22, 2], [30, 2]],
			[]
		]
	}
]

func stream_for(path: String) -> AudioStream:
	if path.begins_with("res://"):
		return load(path)
	return customtracks.load_audio_stream(path)

func best_for(index: int) -> int:
	return track_best.get(index, 0)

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
	for i in tracks.size():
		track_best[i] = cfg.get_value("best", str(i), 0)
	background_index = clampi(cfg.get_value("settings", "background", 0), 0, backgrounds.count() - 1)

func save_data() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("scores", "high", high_score)
	cfg.set_value("settings", "inverted", inverted)
	cfg.set_value("settings", "random_bpm", random_bpm)
	for i in track_best:
		cfg.set_value("best", str(i), track_best[i])
	cfg.set_value("settings", "background", background_index)
	cfg.save(save_path)
	
	
func streams_for(path: String) -> AudioStream:
	if path.begins_with("res://"):
		return load(path)
	return customtracks.load_audio_stream(path)
