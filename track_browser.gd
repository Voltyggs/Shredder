extends Control

var preview_seconds := 15.0
var palette : Dictionary = {}
var entries : Array = []
var row_nodes : Array = []
var selected := -1
var preview_id := 0

var list_box : VBoxContainer
var preview_player : AudioStreamPlayer
var cover_rect : TextureRect
var title_label : Label
var meta_label : Label
var stats_label : Label
var play_button : Button
var edit_button : Button
var copy_button : Button
var delete_button : Button

func _ready() -> void:
	palette = _make_palette()
	_build_ui()
	_refresh_list("")

func _make_palette() -> Dictionary:
	var preset : Dictionary = backgrounds.presets[clampi(Globals.background_index, 0, backgrounds.count() - 1)]
	var top : Color = preset["top"]
	var bottom : Color = preset["bottom"]
	var text : Color = top.lerp(Color.WHITE, .85)
	return {
		"panel" : Color(top.lightened(.06), .92),
		"border" : bottom.lightened(.35),
		"row" : top.lightened(.14),
		"row_selected" : bottom.lightened(.25),
		"button" : bottom.lightened(.15),
		"button_hover" : bottom.lightened(.3),
		"button_off" : top.lightened(.08),
		"text" : text,
		"text_off" : text.lerp(top, .55)
	}

func _draw() -> void:
	backgrounds.draw(self, size, Globals.background_index)

func _build_ui() -> void:
	preview_player = AudioStreamPlayer.new()
	add_child(preview_player)

	var left := _panel(Vector2(40, 40), Vector2(560, 580))
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 16)
	scroll.size = Vector2(528, 548)
	left.add_child(scroll)
	list_box = VBoxContainer.new()
	list_box.custom_minimum_size = Vector2(504, 0)
	list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(list_box)

	var right := _panel(Vector2(634, 40), Vector2(616, 580))
	cover_rect = TextureRect.new()
	cover_rect.position = Vector2(24, 24)
	cover_rect.size = Vector2(240, 240)
	cover_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	right.add_child(cover_rect)
	title_label = _label(right, Vector2(288, 24), Vector2(304, 80), 34)
	meta_label = _label(right, Vector2(288, 110), Vector2(302, 40), 20)
	stats_label = _label(right, Vector2(288, 160), Vector2(304, 120), 20)
	play_button = _button(right, Vector2(24, 290), Vector2(568, 64), "Play", 28, _on_play_pressed)
	edit_button = _button(right, Vector2(24, 370), Vector2(276, 56), "Edit", 22, _on_edit_pressed)
	copy_button = _button(right, Vector2(316, 370), Vector2(276, 56), "Make an editable copy", 22, _on_copy_pressed)
	delete_button = _button(right, Vector2(24, 446), Vector2(568, 56), "Delete", 22, _on_delete_pressed)

	_button(self, Vector2(40, 640), Vector2(200, 56), "New track", 22, _on_new_pressed)
	_button(self, Vector2(1040, 640), Vector2(200, 56), "Back", 22, _on_back_pressed)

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
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", palette["text"])
	parent.add_child(label)
	return label

func _button(parent: Node, pos: Vector2, button_size: Vector2, text: String, font_size: int, callback: Callable) -> Button:
	var button := Button.new()
	button.position = pos
	button.size = button_size
	button.custom_minimum_size = button_size
	button.text = text
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", palette["text"])
	button.add_theme_color_override("font_hover_color", palette["text"])
	button.add_theme_color_override("font_pressed_color", palette["text"])
	button.add_theme_color_override("font_disabled_color", palette["text_off"])
	button.add_theme_stylebox_override("normal", _box(palette["button"], 12))
	button.add_theme_stylebox_override("hover", _box(palette["button_hover"], 12))
	button.add_theme_stylebox_override("pressed", _box(palette["button_hover"], 12))
	button.add_theme_stylebox_override("disabled", _box(palette["button_off"], 12))
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _panel_box(color: Color, radius: int) -> StyleBoxFlat:
	var style := _box(color, radius)
	style.set_border_width_all(2)
	style.border_color = palette["border"]
	return style

func _box(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	return style

func _row_box(color: Color) -> StyleBoxFlat:
	var style := _box(color, 10)
	style.content_margin_left = 18
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _refresh_list(select_id: String) -> void:
	entries.clear()
	for i in Globals.tracks.size():
		var data : Dictionary = Globals.tracks[i]
		entries.append({
			"source" : "builtin",
			"index" : i,
			"data" : data,
			"id" : "",
			"name" : str(data["name"]),
			"author" : "",
			"stream" : str(data["stream"]),
			"cover_path" : "",
			"best" : Globals.best_for(i)
		})
	for c in customtracks.load_all():
		entries.append({
			"source" : "custom",
			"index" : -1,
			"data" : c,
			"id" : str(c["id"]),
			"name" : str(c["name"]),
			"author" : str(c.get("author", "")),
			"stream" : str(c.get("stream", "")),
			"cover_path" : str(c.get("cover_path", "")),
			"best" : -1
		})
	for child in list_box.get_children():
		list_box.remove_child(child)
		child.queue_free()
	row_nodes.clear()
	for i in entries.size():
		var row := _make_row(i)
		list_box.add_child(row)
		row_nodes.append(row)
	selected = _index_of_id(select_id)
	_update_rows()
	_update_detail()

func _index_of_id(id: String) -> int:
	if id == "":
		return -1
	for i in entries.size():
		if entries[i]["id"] == id:
			return i
	return -1

func _make_row(i: int) -> Button:
	var entry : Dictionary = entries[i]
	var row := Button.new()
	row.custom_minimum_size = Vector2(504, 56)
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.text = str(entry["name"])
	if entry["author"] != "":
		row.text += "   by " + str(entry["author"])
	row.add_theme_font_size_override("font_size", 22)
	row.add_theme_color_override("font_color", palette["text"])
	row.add_theme_color_override("font_hover_color", palette["text"])
	row.add_theme_color_override("font_pressed_color", palette["text"])
	row.add_theme_stylebox_override("hover", _row_box(palette["row_selected"]))
	row.add_theme_stylebox_override("pressed", _row_box(palette["row_selected"]))
	row.pressed.connect(_select.bind(i))
	return row

func _update_rows() -> void:
	for i in row_nodes.size():
		var color : Color = palette["row_selected"] if i == selected else palette["row"]
		row_nodes[i].add_theme_stylebox_override("normal", _row_box(color))

func _update_detail() -> void:
	if selected < 0:
		title_label.text = "Select a track"
		meta_label.text = ""
		stats_label.text = ""
		cover_rect.texture = null
		play_button.disabled = true
		edit_button.disabled = true
		delete_button.disabled = true
		copy_button.disabled = true
		return
	var entry : Dictionary = entries[selected]
	var data : Dictionary = entry["data"]
	var is_custom : bool = entry["source"] == "custom"
	title_label.text = str(entry["name"])
	var best_text := "not recorded"
	var bpm := int(data.get("bpm", 120))
	var texture : Texture2D = null
	if is_custom:
		var author_name := str(entry["author"]) if entry["author"] != "" else "unknown"
		meta_label.text = "by " + author_name
	else:
		meta_label.text = "built in track"
		best_text = str(entry["best"])
	stats_label.text = "BPM: %d\nNotes: %d\nBest: %s" % [bpm, _note_count(data), best_text]
	if entry["cover_path"] != "":
		texture = customtracks.load_cover_texture(entry["cover_path"])
	cover_rect.texture = texture
	play_button.disabled = entry["stream"] == ""
	edit_button.disabled = not is_custom
	copy_button.disabled = is_custom
	delete_button.disabled = not is_custom

func _note_count(data: Dictionary) -> int:
	var total := 0
	for lane in data.get("notes", []):
		total += lane.size()
	for lane in data.get("longnotes", []):
		total += lane.size()
	return total

func _select(i: int) -> void:
	selected = i
	_update_rows()
	_update_detail()
	_play_preview()

func _play_preview() -> void:
	preview_id += 1
	var my_id := preview_id
	preview_player.stop()
	if selected < 0:
		return
	var path := str(entries[selected]["stream"])
	if path == "":
		return
	preview_player.stream = Globals.stream_for(path)
	if preview_player.stream == null:
		return
	preview_player.play(0.0)
	await get_tree().create_timer(preview_seconds).timeout
	if is_instance_valid(preview_player) and my_id == preview_id:
		preview_player.stop()

func _on_play_pressed() -> void:
	if selected < 0:
		return
	var entry : Dictionary = entries[selected]
	preview_player.stop()
	if entry["source"] == "builtin":
		Globals.selected_index = int(entry["index"])
		Globals.selected_track = entry["data"]
	else:
		Globals.selected_index = -1
		Globals.selected_track = customtracks.load_track(entry["id"])
	get_tree().change_scene_to_file("res://Pre start.tscn")

func _on_copy_pressed() -> void:
	if selected < 0 or entries[selected]["source"] != "builtin":
		return
	var data : Dictionary = entries[selected]["data"]
	var track := customtracks.create_track(str(data["name"]) + " (copy)", "")
	track["notes"] = data["notes"].duplicate(true)
	track["longnotes"] = data["longnotes"].duplicate(true)
	customtracks.import_audio_file(track, str(data["stream"]))
	customtracks.save_track(track)
	_refresh_list(str(track["id"]))

func _on_edit_pressed() -> void:
	if selected < 0 or entries[selected]["source"] != "custom":
		return
	preview_player.stop()
	Globals.editing_track_id = entries[selected]["id"]
	get_tree().change_scene_to_file("res://level_editor.tscn")

func _on_delete_pressed() -> void:
	if selected < 0 or entries[selected]["source"] != "custom":
		return
	preview_player.stop()
	customtracks.delete_track(entries[selected]["id"])
	_refresh_list("")

func _on_new_pressed() -> void:
	var track := customtracks.create_track("New track", "")
	Globals.editing_track_id = track["id"]
	get_tree().change_scene_to_file("res://level_editor.tscn")

func _on_back_pressed() -> void:
	preview_player.stop()
	get_tree().change_scene_to_file("res://Main menu.tscn")
