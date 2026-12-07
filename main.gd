extends Node2D

var notes = [
	[2, 4, 6, 8, 14, 16, 18, 24, 26, 28, 32, 34, 36, 38],
	[3, 5, 7, 9, 13, 17, 19, 21, 25, 29, 31, 33, 35, 39],
	[4, 6, 11, 12, 16, 22, 24, 28, 30.5, 36.5, 38],
	[5, 7, 11, 15, 17, 21, 25, 27, 29.5, 31, 33, 37.5, 39]
]

var longnotes = [
	[[10, 2], [20, 2]],
	[[14, 1.5], [26, 2], [36, 1.5]],
	[[8, 2], [18, 3], [32, 2]],
	[[12, 2], [22, 2], [34, 2]]
]
var holding_state = [false, false, false, false]
var press_offset = [null, null, null, null]
var score = 0
var timer := 0.0
var delta := 0.0
var bpm_tween: Tween
var ended := false

func _process(delta: float) -> void:
	if Globals.random_bpm == true:
		timer += delta
	if timer >= 0.5:
		timer -= 0.5
		set_bpm_gradual(biased_value())
	queue_redraw()
	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 0.5:
				lane.pop_front()
			else:
				break
	for lane in 4:
		while not longnotes[lane].is_empty() and longnotes[lane][0][0] + longnotes[lane][0][1] < $Conductor.beat - 1.0:
			longnotes[lane].pop_front()
	if not ended and _all_done():
		ended = true
		_end_game()

func biased_value() -> float: #biased random value
	if randf() < 0.6:
		return round(clamp(randfn(150.0, 40.0), -10.0, 100.0))
	return round(randf_range(-20.0, -1.0))
	
func set_bpm_gradual(new_bpm: float) -> void:
	if bpm_tween:
		bpm_tween.kill()
	bpm_tween = create_tween()
	bpm_tween.tween_property(Globals, "bpm", new_bpm, 0.5)

func _all_done() -> bool:
	for lane in notes:
		if not lane.is_empty():
			return false
	for lane in longnotes:
		if not lane.is_empty():
			return false
	return true

func _end_game() -> void:
	$Conductor.stop()
	Globals.final_score = score
	if score > Globals.high_score:
		Globals.high_score = score
	Globals.save_data()
	get_tree().change_scene_to_file("res://end_screen.tscn")

func _draw() -> void:
	for i in 5:
		var start = Vector2(100 * i + 200, 0)
		var end = Vector2(100 * i + 200, 720)
		draw_line(start, end, Color.MAGENTA, 3)
		if i < 4:
			var label_pos = Vector2(100 * (i + 0.5) + 200, 620 + 30)
			draw_string(ThemeDB.fallback_font, label_pos, str(i + 1), HORIZONTAL_ALIGNMENT_CENTER)

	for lane in 4:
		for hold in longnotes[lane]:
			var long_note_start = hold[0]
			var long_note_end = long_note_start + hold[1]
			var long_note_top = 620 + 100 * ($Conductor.beat - long_note_end)
			var long_note_bottom = min(620 + 100 * ($Conductor.beat - long_note_start), 620)
			if long_note_top < 620:
				var in_hold = $Conductor.beat >= long_note_start and $Conductor.beat <= long_note_end
				var hold_colour = Color.GREEN if holding_state[lane] and in_hold else Color(1, 1, 1, 0.4)
				draw_rect(Rect2(100 * lane + 200, long_note_top, 100, long_note_bottom - long_note_top), hold_colour)

	var judge_start = Vector2(197, 620)
	var judge_end = Vector2(100 * 4 + 201, 620)
	draw_line(judge_start, judge_end, Color.ALICE_BLUE, 5)

	for i in 4:
		for note in notes[i]:
			var y = 620 + 100 * ($Conductor.beat - note)
			var start = Vector2(100 * i + 200, y)
			var end = Vector2(100 * (i + 1) + 200, y)
			draw_line(start, end, Color.WHITE, 5)

	draw_string(ThemeDB.fallback_font, Vector2(720, 360), "Score : " + str(score), HORIZONTAL_ALIGNMENT_LEFT, -1, 48)
	draw_string(ThemeDB.fallback_font, Vector2(720, 300), "High core : " + str(Globals.high_score), HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
	
	draw_string(ThemeDB.fallback_font, Vector2(30, 100), "BPM : " + str(Globals.bpm), HORIZONTAL_ALIGNMENT_LEFT, -1, 24)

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
	for lane in 4:
		if event.is_action_pressed(str(lane + 1)):
			holding_state[lane] = true
		if event.is_action_released(str(lane + 1)):
			holding_state[lane] = false
	for lane in 4:
			if event.is_action_pressed(str(lane + 1)) and not longnotes[lane].is_empty():
				var offset = $Conductor.beat - longnotes[lane][0][0]
				if abs(offset) < 1.0:
					press_offset[lane] = offset
			if event.is_action_released(str(lane + 1)) and press_offset[lane] != null:
				var hold = longnotes[lane][0]
				var end_offset = $Conductor.beat - (hold[0] + hold[1])
				var penalty = max(0.0, -press_offset[lane]) + max(0.0, end_offset)
				score += int(max(0.0, 50.0 - penalty * 25.0))
				longnotes[lane].pop_front()
				press_offset[lane] = null
