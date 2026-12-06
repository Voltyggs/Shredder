extends Node2D

var notes = [
	[2, 8, 10, 14, 18, 22, 24, 26, 27, 29, 31, 32],
	[3, 7, 9, 12, 15, 17, 19, 22, 25, 26, 28, 30, 31],
	[4, 6, 12, 16, 17, 20, 23, 25, 26, 28, 30.5, 31],
	[5, 10, 14, 21, 23, 24, 26, 27.5, 29, 31, 32]
]

var score = 0

func _ready() -> void:
	pass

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
	
	draw_string(ThemeDB.fallback_font, Vector2(720, 360), "Score : " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 48)

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane - 1]
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	var diff = abs($Conductor.beat - note)
	if diff < .25:
		score += 10
		lane_notes.pop_front()
	elif diff < .5:
			score += 5
			lane_notes.pop_front()
	elif diff < 1:
		score += 1
		lane_notes.pop_front()
	queue_redraw()
	print(score)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		_handle_lane_press(1)
	if event.is_action_pressed("2"):
		_handle_lane_press(2)
	if event.is_action_pressed("3"):
		_handle_lane_press(3)
	if event.is_action_pressed("4"):
		_handle_lane_press(4)
