extends Node2D

var notes = []
var longnotes = []
var holding_state = [false, false, false, false]
var press_offset = [null, null, null, null]
var lane_flash = [0.0,0.0,0.0,0.0]
var pause_menu = preload("res://pausemenu.tscn").instantiate()
var pause_layer = CanvasLayer.new()
var score = 0
var timer := 0.0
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
var health := 100.0
var health_enabled = Globals.health_enabled
var combo := 0
var combo_label = Label.new()
var hit_sounds = []
var notes_hit := 0
var screen_flash := 0.0
var total_notes := 0
var final_accuracy := 0.00
var countdown_layer := CanvasLayer.new()
var countdown_label := Label.new()
var countdown_beat_seconds := 0.5
var countdown_value := -1
var countdown_done := false
var count_tween := Tween.new()
var countdown_dim := ColorRect.new()
var dim_layer := CanvasLayer.new()

func _ready() -> void:
	var song = Globals.selected_track
	notes = song["notes"].duplicate(true)
	longnotes = song["longnotes"].duplicate(true)
	if Globals.mirror_lanes:
		notes.reverse()
		longnotes.reverse()
	if Globals.practice_enabled:
		_apply_practice_range()
	$Conductor.stream = Globals.stream_for(song["stream"])
	$Conductor.pitch_scale = Globals.speed
	countdown_beat_seconds = 60.0 / maxf(absf(Globals.bpm), 1.0)
	_setup_countdown()
	$Conductor.begin(_practice_start_seconds(), 3.0 * countdown_beat_seconds)
	
	pause_layer.layer = 10
	pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_layer)	
	pause_layer.add_child(pause_menu)
	
	hud_layer.layer = 20
	hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(hud_layer)
	
	hud_labels = [score_label, high_label, bpm_label, combo_label]
	hud_home = [Vector2(620, 312), Vector2(648, 276), Vector2(-72, 76), Vector2(620, 370)]
	hud_stack = [Vector2(460, 180), Vector2(453, 242), Vector2(460, 286), Vector2(1280, 370)]
	var sizes = [48, 32, 24, 24]
	for i in hud_labels.size():
		var label = hud_labels[i]
		label.position = hud_home[i]
		label.custom_minimum_size = Vector2(360, 0)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", sizes[i])
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud_layer.add_child(label)
		
	pause_menu.visibility_changed.connect(_on_pause_visibility_changed)
	
	for i in 4:
		var player = AudioStreamPlayer.new()
		player.stream = load(Globals.hit_sound_paths[i])
		add_child(player)
		hit_sounds.append(player)
		
	for lane in notes:
		total_notes += lane.size()
	for lane in longnotes:
		total_notes += lane.size()

func _setup_countdown() -> void:
	countdown_layer.layer = 30
	countdown_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(countdown_layer)
	
	countdown_label.size = Vector2(1280, 320)
	countdown_label.position = Vector2(0, 200)
	countdown_label.pivot_offset = Vector2(640, 140)
	countdown_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	countdown_label.add_theme_font_size_override("font_size", 220)
	countdown_label.add_theme_color_override("font_outline_color", Color.BLACK)
	countdown_label.add_theme_constant_override("outline_size", 14)
	countdown_label.visible = false
	countdown_layer.add_child(countdown_label)
	
	dim_layer.layer = 25
	dim_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dim_layer)
	countdown_dim.color = Color(0, 0, 0, 0.55)
	countdown_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	countdown_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	countdown_dim.modulate.a = 0.0
	dim_layer.add_child(countdown_dim)
	
func _update_countdown() -> void:
	if countdown_done:
		return
	if $Conductor.running:
		countdown_done = true
		_show_popup("GO", Color(0.4, 1.0, 0.6), 0.4)
		_fade_dim(0.0, 0.4)
		return
	var value := int(ceil($Conductor.pending / countdown_beat_seconds))
	if value > 0 and value != countdown_value:
		countdown_value = value
		_show_popup(str(value), Color.WHITE, 0.0)
		if countdown_dim.modulate.a < 0.5:
			_fade_dim(1.0, 0.3)
		
func _countdown_away() -> void:
	if not countdown_label.visible:
		return
	if count_tween:
		count_tween.kill()
	var away := countdown_label.create_tween()
	away.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	away.tween_property(countdown_label, "scale", Vector2(0.5, 0.5), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	away.parallel().tween_property(countdown_label, "modulate:a", 0.0, 0.25)
	away.tween_callback(countdown_label.hide)
	
func _fade_dim(target_alpha: float, seconds: float) -> void:
	var dim_tween := create_tween()
	dim_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	dim_tween.tween_property(countdown_dim, "modulate:a", target_alpha, seconds)
	
func _show_popup(text: String, color: Color, hold_seconds: float) -> void:
	if count_tween:
		count_tween.kill()
	countdown_label.text = text
	countdown_label.visible = true
	countdown_label.modulate = Color(color.r, color.g, 0.0)
	countdown_label.scale = Vector2(2.2, 2.2)
	count_tween = create_tween()
	count_tween.set_parallel(true)
	count_tween.tween_property(countdown_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	count_tween.tween_property(countdown_label, "modulate:a", 1.0, 0.1)
	if hold_seconds > 0:
		count_tween.chain().tween_interval(hold_seconds)
		count_tween.chain().tween_property(countdown_label, "modulate:a", 0.0, 0.3)
		count_tween.chain().tween_callback(countdown_label.hide)

func _apply_practice_range() -> void:
	var start_beat : float = Globals.practice_start
	var end_beat : float = Globals.practice_end
	for i in 4:
		notes[i] = notes[i].filter(func(b): return b >= start_beat and b <= end_beat)
		longnotes[i] = longnotes[i].filter(func(h): return h[0] >= start_beat and h[0] <= end_beat)
		
func _practice_start_seconds() -> float:
	if not Globals.practice_enabled:
		return 0.0
	var bpm_abs := maxf(absf(Globals.bpm), 1.0)
	var seconds := Globals.practice_start * 60.0 / bpm_abs - Globals.lead_in_ms / 1000.0
	return maxf(0.0, seconds)
		
func toggle_hud(paused: bool) -> void:
	if hud_tween:
		hud_tween.kill()
	hud_tween = hud_layer.create_tween()
	hud_tween.set_parallel(true)
	for i in hud_labels.size():
		var target = hud_stack[i] if paused else hud_home[i]
		hud_tween.tween_property(hud_labels[i], "position", target, 0.3)
	
func _on_pause_visibility_changed() -> void:
	toggle_hud(pause_menu.visible)
	if pause_menu.visible:
		_countdown_away()
		_fade_dim(0.0, 0.25)

func multiplier() -> int:
	return min(1 + combo / 10, 4)

func add_points(base: int) -> void:
	score += base * multiplier()

func show_judgement(lane_index : int, text : String, color : Color) -> void:
	var popup = Label.new()
	popup.text = text
	popup.custom_minimum_size = Vector2(100, 0)
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.position = Vector2(100 * lane_index + 200, 580)
	popup.modulate = color
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(popup)
	
	var tween = popup.create_tween()
	tween.set_parallel(true)
	tween.tween_property(popup, "position:y", 530.0, 0.4)
	tween.tween_property(popup, "modulate:a", 0.0, 0.4)
	tween.chain().tween_callback(popup.queue_free)

func flash_screen() -> void:
	if screen_flash <= 0.0:
		screen_flash = 0.4

func _process(delta: float) -> void:
	_update_countdown()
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
	combo_label.text = "Combo: " + str(combo) + " x" + str(multiplier())
	screen_flash = max(0.0, screen_flash - delta * 2.5)
	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 1:
				lane.pop_front()
				combo = 0
				flash_screen()
				show_judgement(i, "MISS", Color(1, 0.3, 0.3))
				if health_enabled:
					health = max(0.0, health - 5.0)
			else:
				break
	for lane in 4:
		while not longnotes[lane].is_empty() and longnotes[lane][0][0] + longnotes[lane][0][1] < $Conductor.beat - 1.0:
			if press_offset[lane] == null:
				show_judgement(lane, "MISS", Color(1, 0.3, 0.3))
			longnotes[lane].pop_front()
			combo = 0
			screen_flash = max(0.0, screen_flash - delta * 2.5)
			press_offset[lane] = null
	if not ended and _all_done():
		ended = true
		_end_game()
	if Globals.practice_enabled and not ended and $Conductor.beat >= Globals.practice_end:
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
	Globals.final_accuracy = 0.0 if total_notes == 0 else float(notes_hit) / total_notes * 100.0
	if Globals.selected_index >= 0:
		if score > Globals.best_for(Globals.selected_index):
			Globals.track_best[Globals.selected_index] = score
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
	
	if screen_flash > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 0, 0, min(screen_flash * 2.5, .3)))

func _handle_lane_press(lane: int) -> void:
	var idx = lane - 1
	var lane_notes = notes[idx]
	lane_flash[idx] = .15
	hit_sounds[idx].play()
	if lane_notes.is_empty():
		show_judgement(idx, "MISS", Color(1, 0.3, 0.3))
		return
	var note = lane_notes[0]
	var diff = abs($Conductor.beat - note)
	if diff < .25:
		add_points(10)
		combo += 1
		notes_hit += 1
		if health_enabled:
			health = min(100.0, health + 2.0)
		lane_notes.pop_front()
		show_judgement(idx, "PERFECT", Color(0.4, 1.0, 1.0))
	elif diff < .5:
		add_points(5)
		combo += 1
		notes_hit += 1
		lane_notes.pop_front()
		show_judgement(idx, "GOOD", Color(0.4, 1.0, 0.4))
	elif diff < 1:
		add_points(1)
		combo = 0
		lane_notes.pop_front()
		show_judgement(idx, "MISS", Color(1, 0.3, 0.3))
		flash_screen()
	else:
		show_judgement(idx, "MISS", Color(1, 0.3, 0.3))
		flash_screen()
	queue_redraw()
	print(score)

func _unhandled_key_input(event: InputEvent) -> void:
	if not $Conductor.running:
		return
	for lane in 4:
		var key = str(lane + 1)
		if event.is_action_pressed(key):
			holding_state[lane] = true
			if press_offset[lane] == null and _is_hold_press(lane):
				press_offset[lane] = $Conductor.beat - longnotes[lane][0][0]
				lane_flash[lane] = .15
				hit_sounds[lane].play()
				show_judgement(lane, "HOLD", Color(0.4, 1.0, 0.8))
			elif press_offset[lane] == null:
				_handle_lane_press(lane +1)
		if event.is_action_released(key):
			holding_state[lane] = false
			if press_offset[lane] != null and not longnotes[lane].is_empty():
				var hold = longnotes[lane][0]
				var end_offset = $Conductor.beat - (hold[0] + hold[1])
				var penalty = max(0.0, -press_offset[lane] + max(0.0, end_offset))
				var earned = int(max(0.0, 50 - penalty *25))
				add_points(earned)
				var label = "PERFECT" if earned >= 45 else ("GOOD" if earned >= 25 else "MISS")
				show_judgement(lane, label, Color(0.4, 1.0, 1.0) if earned >= 45 else Color(0.4, 1.0, 0.4) if earned >= 25 else Color(1, 0.3, 0.3))
				combo += 1
				notes_hit += 1
				longnotes[lane].pop_front()
				press_offset[lane] = null

func _is_hold_press(lane: int) -> bool:
	if longnotes[lane].is_empty():
		return false
	var hold_diff = abs($Conductor.beat - longnotes[lane][0][0])
	if hold_diff >= 1.0:
		return false
	if notes[lane].is_empty():
		return true
	var tap_diff = abs($Conductor.beat - notes[lane][0])
	return hold_diff < tap_diff
