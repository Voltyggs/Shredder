extends Node2D

var notes = [
	[2, 4, 6, 8, 14, 16, 18, 24, 26, 28, 32, 34, 36, 38, 40, 42, 44, 46, 48, 53, 54, 56, 58, 62, 68, 70, 72, 74, 76, 78, 80],
	[3, 5, 7, 9, 13, 17, 19, 21, 25, 29, 31, 33, 35, 39, 41, 43, 45, 47, 49, 52, 54, 60, 61, 63, 65, 69, 71, 73, 77, 79],
	[4, 6, 11, 12, 16, 22, 24, 28, 30.5, 36.5, 38, 42, 48, 50, 52, 55, 58, 60, 62, 68, 70, 72, 76, 78, 80],
	[5, 7, 11, 15, 17, 21, 25, 27, 29.5, 31, 33, 37.5, 39, 41, 43, 49, 51, 53, 55, 63, 65, 67, 76, 78, 80]
]

var longnotes = [
	[[10, 2], [20, 2], [50, 2], [64, 3]],
	[[14, 1.5], [26, 2], [36, 1.5], [56, 2], [74, 1.5]],
	[[8, 2], [18, 3], [32, 2], [44, 2], [64, 2]],
	[[12, 2], [22, 2], [34, 2], [46, 2], [58, 2], [70, 4]]
]
	
var holding_state = [false, false, false, false]
var press_offset = [null, null, null, null]
var lane_flash = [0.0,0.0,0.0,0.0]
var pause_menu = preload("res://pausemenu.tscn").instantiate()
var pause_layer = CanvasLayer.new()
var score = 0
var timer := 0.0
var delta := 0.0
var bpm_tween: Tween
var ended := false
var hud_layer = CanvasLayer.new()
var score_label = Label.new()
var high_label = Label.new()
var bpm_label = Label.new()
var hud_labels = []
var hud_home = []
var hud_stack = []
var hud_tween: Tween
var health := 100
var health_enabled = Globals.health_enabled

func _ready() -> void:
	pause_layer.layer = 10
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)	
	pause_layer.add_child(pause_menu)
	
	hud_layer.layer = 20
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)
	
	hud_labels = [score_label, high_label, bpm_label]
	hud_home = [Vector2(710, 312), Vector2(720, 276), Vector2(18, 76)]
	hud_stack = [Vector2(550, 180), Vector2(525, 242), Vector2(550, 286)]
	var sizes = [48, 32, 24]
	for i in 3:
		var label = hud_labels[i]
		label.position = hud_home[i]
		label.custom_minimum_size = Vector2(180, 0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", sizes[i])
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(label)
		
	pause_menu.visibility_changed.connect(_on_pause_visibility_changed)
	
func toggle_hud(paused: bool) -> void:
	if hud_tween:
		hud_tween.kill()
	hud_tween = hud_layer.create_tween()
	hud_tween.set_parallel(true)
	for i in 3:
		var target = hud_stack[i] if paused else hud_home[i]
		hud_tween.tween_property(hud_labels[i], "position", target, 0.3)
	
func _on_pause_visibility_changed() -> void:
	toggle_hud(pause_menu.visible)
	
func _process(delta: float) -> void:
	if Globals.random_bpm == true:
		timer += delta
	if timer >= 0.5:
		timer -= 0.5
		set_bpm_gradual(biased_value())
	queue_redraw()
	for i in 4:
		lane_flash[i] = max(0, lane_flash[i] - delta)
	bpm_label.text = "BPM: " + str(Globals.bpm)
	high_label.text = "High score: " + str(Globals.high_score)
	score_label.text = "Score: " + str(score)
	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 0.5:
				lane.pop_front()
				if health_enabled:
					health = max(0.0, health - 5.0)
			else:
				break
	for lane in 4:
		while not longnotes[lane].is_empty() and longnotes[lane][0][0] + longnotes[lane][0][1] < $Conductor.beat - 1.0:
			longnotes[lane].pop_front()
	if not ended and _all_done():
		ended = true
		_end_game()
	if health_enabled and health <= 0.0 and not ended:
		ended = true
		_end_game()
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().paused = not get_tree().paused
		pause_menu.visible = get_tree().paused
	if event.is_action_pressed("restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()

func biased_value() -> float:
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
	Globals.health_enabled = false
	Globals.inverted = false
	Globals.bpm = 120
	Globals.final_score = score
	if score > Globals.high_score:
		Globals.high_score = score
	Globals.save_data()
	get_tree().change_scene_to_file("res://end_screen.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.159, 0.385, 0.307, 1.0))
	for i in 4:
		
		var base = Color(0.173, 0.299, 0.423, 1.0)
		var glow = Color(0.4, 0.7, 0.9, 1.0)
		var lit = holding_state[i] or lane_flash[i] > 0
		draw_rect(Rect2(100 * i + 200, 0, 100, 720), glow if lit else base)
	for i in 4:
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
				var hold_colour = Color(0.0, 0.882, 0.576, 1.0) if holding_state[lane] and in_hold else Color(0.869, 0.869, 0.869, 1.0)
				draw_rect(Rect2(100 * lane + 200, long_note_top, 100, long_note_bottom - long_note_top), hold_colour)
	for i in 5:
			draw_rect(Rect2(100 * i + 198, 0, 4, 720), Color.BLACK)
	var judge_start = Vector2(197, 620)
	var judge_end = Vector2(100 * 4 + 201, 620)
	draw_line(judge_start, judge_end, Color.ALICE_BLUE, 5)

	for i in 4:
		for note in notes[i]:
			var y = 620 + 100 * ($Conductor.beat - note)
			draw_rect(Rect2(100 * i + 200, y - 5, 100, 10), Color.WHITE)
	
	if health_enabled:
		var bar_pos = Vector2(score_label.position.x, score_label.position.y + 100)
		draw_rect(Rect2(bar_pos, Vector2(200, 16)), Color(0.2, 0.2, 0.2, 1.0))
		draw_rect(Rect2(bar_pos, Vector2(200 * health / 100.0, 16)), Color(0.9, 0.2, 0.2, 1.0))

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane - 1]
	lane_flash[lane-1] = .15
	if lane_notes.is_empty():
		return
	var note = lane_notes[0]
	var diff = abs($Conductor.beat - note)
	if diff < .25:
		score += 10
		if health_enabled:
			min(100.0, health + 2.00)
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
