extends Control

const preview_seconds := 10.0
const speeds := ["0.75x", "1x", "1.25x"]
const speed_labels = [0.75, 1.0, 1.25]
const bpm_min := 40.0
const bpm_max := 300.0
var palette : Dictionary = {}
var preview_id := 0
var inverted := false
var preview_player  : AudioStreamPlayer
var cover_rect : TextureRect
var title_label : Label
var author_label : Label
var info_label : Label
var bpm_label : Label
var bpm_slider : HSlider
var invert_button : Button
var random_check : CheckBox
var health_check : CheckBox
var practice_check : CheckBox
var practice_start_spin : SpinBox
var practice_end_spin : SpinBox
var speed_option : OptionButton
var offset_spin : SpinBox
var mirror_check : CheckBox
var preview_check : CheckBox
var summary_label : Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if Globals.selected_track.is_empty():
		get_tree().change_scene_to_file("res://track_browser.tscn")
		return
	palette = _make_palette()
	_build_ui()
	_on_settings_changed()
	play_preview()
	
func _make_palette() -> Dictionary:
	var preset : Dictionary = backgrounds.presets[clampi(Globals.background_index, 0, backgrounds.count() - 1)]
	var top : Color = preset["top"]
	var bottom : Color = preset["bottom"]
	var text : Color = top.lerp(Color.WHITE, .85)
	return {
		"panel" : Color(top.lightened(.06), .92),
		"border" : bottom.lightened(.35),
		"button" : bottom.lightened(.15),
		"button_hover" : bottom.lightened(.3),
		"button_off" : bottom.lightened(.08),
		"text" : text,
		"text_off" : text.lerp(top, .55)
	}
	
func _draw() -> void:
	backgrounds.draw(self, size, Globals.background_index)
	
func _build_ui() -> void:
	preview_player = AudioStreamPlayer.new()
	add_child(preview_player)
	
	var info := _panel(Vector2(40, 40), Vector2(560, 580))
	cover_rect = TextureRect.new()
	cover_rect.position = Vector2(24, 24)
	cover_rect.size = Vector2(240, 240)
	cover_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cover_rect.texture = _cover_texture()
	info.add_child(cover_rect)
	title_label = _label(info, Vector2(288, 24), Vector2(248, 96), 30)
	title_label.text = str(Globals.selected_track.get("name", ""))
	author_label = _label(info, Vector2(24, 284), Vector2(512, 36), 22)
	author_label.text = _author_text()
	info_label = _label(info, Vector2(24, 330), Vector2(512, 200), 20)
	info_label.text = _info_text()
	
	var settings := _panel(Vector2(634, 40), Vector2(616, 580))
	var scroll := ScrollContainer.new()
	var column := VBoxContainer.new()
	scroll.size = Vector2(576, 540)
	scroll.position = Vector2(20, 20)
	settings.add_child(scroll)
	column.custom_minimum_size = Vector2 (540, 24)
	column.add_theme_constant_override("separation", 10)
	scroll.add_child(column)
	
	bpm_label = _text("", 26)
	column.add_child(bpm_label)
	bpm_slider = HSlider.new()
	bpm_slider.min_value = bpm_min
	bpm_slider.max_value = bpm_max
	bpm_slider.step = 1.0
	bpm_slider.value = _track_bpm()
	bpm_slider.custom_minimum_size = Vector2(540, 24)
	bpm_slider.value_changed.connect(_on_settings_changed)
	column.add_child(bpm_slider)
	
	invert_button = _plain_button("Invert BPM: off", 22)
	invert_button.pressed.connect(_on_invert_pressed)
	column.add_child(invert_button)
	
	random_check = _check("Random BPM", false, _on_settings_changed)
	column.add_child(random_check)
	health_check = _check("Health mode", false, _on_settings_changed)
	column.add_child(health_check)
	mirror_check = _check("Mirror lanes", false, _on_settings_changed)
	column.add_child(mirror_check)
	
	practice_check = _check("Practice range", false, _on_settings_changed)
	column.add_child(practice_check)
	var practice_row = _row(column)
	practice_row.add_child(_text("From beat", 22))
	practice_start_spin = _spin(0.0, 9999.0, 0.25, 0.0)
	practice_row.add_child(practice_start_spin)
	practice_row.add_child(_text("to", 22))
	practice_end_spin = _spin(0.0, 9999.0, 0.25, maxf(_last_beat(), 4.0))
	practice_row.add_child(practice_end_spin)
	
	var speed_row := _row(column)
	speed_row.add_child(_text("Speed", 22))
	speed_option = OptionButton.new()
	speed_option.custom_minimum_size = Vector2(160, 40)
	speed_option.add_theme_font_size_override("font_size", 22)
	speed_option.add_theme_color_override("font_color", palette["text"])
	for label_text in speeds:
		speed_option.add_item(label_text)
	speed_option.select(1)
	speed_option.item_selected.connect(_on_settings_changed)
	speed_row.add_child(speed_option)
	
	var offset_row := _row(column)
	offset_row.add_child(_text("Lead-in (ms)", 22))
	offset_spin = _spin (-500.0, 500.0, 5.0, 0.0)
	offset_row.add_child(offset_spin)
	
	preview_check = _check("Play 10s preview", true, _on_preview_toggled)
	column.add_child(preview_check)
	
	summary_label = _text("", 20)
	summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary_label.custom_minimum_size = Vector2(540, 0)
	column.add_child(summary_label)
	
	_button(self, Vector2(40, 640), Vector2(200, 56), "Back", 22, _on_back_pressed)
	_button(self, Vector2(1040, 640), Vector2(200, 56), "Start", 22, _on_start_pressed)
	
func _on_settings_changed(_value = null) -> void:
	bpm_label.text = "BPM : %d" % int(_bpm_value())
	invert_button.text = "Invert BPM: " + ("on" if inverted else "off")
	practice_start_spin.editable = practice_check.button_pressed
	practice_end_spin.editable = practice_check.button_pressed
	_update_summary()
	
func _update_summary() -> void:
	var modes: Array[String] = []
	if inverted:
		modes.append("Inverted")
	if random_check.button_pressed:
		modes.append("Random BPM")
	if health_check.button_pressed:
		modes.append("Health")
	if mirror_check.button_pressed:
		modes.append("Mirrored")
	if practice_check.button_pressed:
		modes.append("Practice %s to %s" % [practice_start_spin.value, practice_end_spin.value])
	var speed: float = speed_labels[speed_option.selected]
	if speed != 1.0:
		modes.append("Speed " + speeds[speed_option.selected])
	var offset := int(offset_spin.value)
	if offset != 0:
		modes.append("Lead-in %+d ms" % offset)
	var text := "Standard"
	if modes.size() > 0:
		text = " | ".join(PackedStringArray(modes))
	summary_label.text = "Active: " + text

func _on_invert_pressed() -> void:
	inverted = not inverted
	_on_settings_changed()

func _on_preview_toggled(on: bool) -> void:
	if on:
		play_preview()
	else:
		preview_id += 1
		preview_player.stop()

func play_preview() -> void:
	preview_id += 1
	var my_id := preview_id
	preview_player.stop()
	if not preview_check.button_pressed:
		return
	var path := str(Globals.selected_track.get("stream", ""))
	if path == "":
		return
	preview_player.stream = Globals.stream_for(path)
	if preview_player.stream == null:
		return
	preview_player.play(0.0)
	await get_tree().create_timer(preview_seconds).timeout
	if is_instance_valid(preview_player) and my_id == preview_id:
		preview_player.stop()
	
func _on_start_pressed() -> void:
	var start_beat := practice_start_spin.value
	var end_beat := practice_end_spin.value
	if end_beat <= start_beat:
		end_beat = start_beat + 4.00
	Globals.bpm = _bpm_value()
	Globals.random_bpm = random_check.button_pressed
	Globals.health_enabled = health_check.button_pressed
	Globals.speed = speed_labels[speed_option.selected]
	Globals.lead_in_ms = offset_spin.value
	Globals.mirror_lanes = mirror_check.button_pressed
	Globals.practice_enabled = practice_check.button_pressed
	Globals.practice_start = start_beat
	Globals.practice_end = end_beat
	preview_player.stop()
	get_tree().change_scene_to_file("res://main.tscn")
	
func _on_back_pressed() -> void:
	preview_player.stop()
	get_tree().change_scene_to_file("res://track_browser.tscn")
	
func _track_bpm() -> float:
	var bpm := float(Globals.selected_track.get("bpm", 120))
	return bpm
	
func _bpm_value() -> float:
	return -bpm_slider.value if inverted else bpm_slider.value
	
func _author_text() -> String:
	var author := str(Globals.selected_track.get("author", ""))
	if author == "":
		return "Built-in track"
	return "by " + author

func _info_text() -> String:
	var best := "not recorded"
	if Globals.selected_index >= 0:
		best = str(Globals.best_for(Globals.selected_index))
	return "Notes: %d\nBest: %s\nTrack BPM: %d" % [_note_count(), best, int(_track_bpm())]

func _note_count()  -> int:
	var total := 0
	for lane in Globals.selected_track.get("notes", []):
		total += lane.size()
	for lane in Globals.selected_track.get("longnotes", []):
		total += lane.size()
	return total

func _last_beat() -> float:
	var last := 0.0
	for lane in Globals.selected_track.get("notes", []):
		for beat in lane:
			last = maxf(last, float(beat))
	for lane in Globals.selected_track.get("longnotes", []):
		for hold in lane:
			last = maxf(last, float(hold[0]) + float(hold[1]))
	return last

func _cover_texture() -> Texture2D:
	var path := str(Globals.selected_track.get("cover_path", ""))
	if path == "":
		return null
	return customtracks.load_cover_texture(path)

func _panel(pos: Vector2, panel_size: Vector2) -> Panel:
	var panel := Panel.new()
	panel.position = pos
	panel.size = panel_size
	panel.add_theme_stylebox_override("panel", _panel_box(palette["panel"], 18))
	add_child(panel)
	return panel
	
func _label(parent: Node, pos: Vector2, label_size: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.position = pos
	label.size = label_size
	label.custom_minimum_size = label_size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", palette["text"])
	parent.add_child(label)
	return label
	
func _text(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", palette["text"])
	return label

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(540, 44)
	parent.add_child(row)
	return row

func _check(text: String, on: bool, callback: Callable) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.button_pressed = on
	check.add_theme_font_size_override("font_size", 22)
	check.add_theme_color_override("font_color", palette["text"])
	check.add_theme_color_override("font_hover_color", palette["text"])
	check.add_theme_color_override("font_pressed_color", palette["text"])
	check.toggled.connect(callback)
	return check
	
func _spin(min_value: float, max_value: float, step: float, value: float) -> SpinBox:
	var spin = SpinBox.new()
	spin.min_value = min_value
	spin.max_value = max_value
	spin.step = step
	spin.value = value
	spin.custom_minimum_size = Vector2(160, 40)
	spin.get_line_edit().add_theme_color_override("font_color", palette["text"])
	spin.value_changed.connect(_on_settings_changed)
	return spin
	
func _button(parent: Node, pos: Vector2, button_size: Vector2, text: String, font_size: int, callback: Callable) -> Button:
	var button = Button.new()
	button.position = pos
	button.size = button_size
	button.custom_minimum_size = button_size
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	_style_button(button)
	button.pressed.connect(callback)
	parent.add_child(button)
	return button
	
func _plain_button(text: String, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(540, 44)
	button.add_theme_font_size_override("font_size", font_size)
	_style_button(button)
	return button
	
func _style_button(button: Button) -> void:
	button.add_theme_color_override("font_color", palette["text"])
	button.add_theme_color_override("font_hover_color", palette["text"])
	button.add_theme_color_override("font_pressed_color", palette["text"])
	button.add_theme_color_override("font_disabled_color", palette["text_off"])
	button.add_theme_stylebox_override("normal", _box(palette["button"], 12))
	button.add_theme_stylebox_override("hover", _box(palette["button_hover"], 12))
	button.add_theme_stylebox_override("pressed", _box(palette["button_hover"], 12))
	button.add_theme_stylebox_override("disabled", _box(palette["button_off"], 12))
	
func _panel_box(color: Color, radius: int) -> StyleBox:
	var style = _box(color, radius)
	style.set_border_width_all(2)
	style.border_color = palette["border"]
	return style

func _box(color: Color, radius: int) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	return style
