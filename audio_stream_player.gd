extends AudioStreamPlayer

@export var bpm = Globals.bpm

var beat := 0.0
var running := false
var pending := 0.0
var start_seconds := 0.0

func begin(from_seconds: float, countdown_seconds: float) -> void:
	start_seconds = from_seconds
	pending = countdown_seconds
	running = false
	if pending <= 0.0:
		_start_now()
		
func _start_now() -> void:
	running = true
	pending = 0.0
	play(start_seconds)
	
func _process(delta: float) -> void:
	var song_seconds := start_seconds
	var offset := Globals.lead_in_ms / 1000.0
	if running:
		song_seconds = get_playback_position()
	else:
		pending = maxf (0.0, pending - delta)
		if pending <= 0.0:
			_start_now()
	beat = (song_seconds + offset) * Globals.bpm / 60.0
