extends Node2D

var notes = [
	[1, 6, 11],
	[2, 7, 12],
	[3, 8, 13],
	[4, 9, 14],
	[5, 10, 16]
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	queue_redraw()
	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 0.5:
				lane.pop_front()
			else:
				break
	
func _draw() -> void:
	for i in 5:
		var start = Vector2(100 * i + 200, 0)
		var end = Vector2(100* i + 200, 720)
		draw_line(start, end, Color.MAGENTA, 3)
		if i < 4:
			var label_pos = Vector2(100 * (i+0.5) + 200, 620 + 30)
			draw_string(ThemeDB.fallback_font, label_pos, str(i+1), HORIZONTAL_ALIGNMENT_CENTER)
		
	var judge_start = Vector2(197,620) # not 200 to compensate for the magenta width
	var judge_end = Vector2(100 * 4 + 201 , 620) # same here
	draw_line(judge_start, judge_end, Color.ALICE_BLUE, 5)

	for i in 4:
		for note in notes[i]:
			var y = 620 + 100 * ($Conductor.beat - note)
			var start = Vector2(100 * i + 200, y)
			var end = Vector2(100 * (i+1) + 200, y)
			draw_line(start, end, Color.WHITE, 5)

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane - 1]
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	if abs($Conductor.beat - note) < 1:
		lane_notes.pop_front()
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		_handle_lane_press(1)
	if event.is_action_pressed("2"):
		_handle_lane_press(2)
	if event.is_action_pressed("3"):
		_handle_lane_press(3)
	if event.is_action_pressed("4"):
		_handle_lane_press(4)
