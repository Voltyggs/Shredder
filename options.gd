extends Control

const padding := 36
const content_width := 400
var panel: PanelContainer
var content: VBoxContainer
var volume_label: Label
var volume_slider: HSlider
var background_option: OptionButton
var labels: Array[Label] = []

func _ready() -> void:
	_build_panel()
	_refresh_theme()

func _build_panel() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(56, 56)
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", padding)
	margin.add_theme_constant_override("margin_right", padding)
	margin.add_theme_constant_override("margin_top", padding)
	margin.add_theme_constant_override("margin_bottom", padding)
	panel.add_child(margin)

	content = VBoxContainer.new()
	content.custom_minimum_size = Vector2(content_width, 0)
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	volume_label = _make_label("")
	content.add_child(volume_label)

	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.value = Globals.volume
	volume_slider.custom_minimum_size = Vector2(content_width, 24)
	volume_slider.value_changed.connect(_on_volume_changed)
	content.add_child(volume_slider)
	_on_volume_changed(Globals.volume)

	content.add_child(_make_label("Background"))

	background_option = OptionButton.new()
	background_option.custom_minimum_size = Vector2(content_width, 52)
	background_option.add_theme_font_size_override("font_size", 24)
	for i in backgrounds.count():
		background_option.add_item(backgrounds.name_for(i), i)
	background_option.select(Globals.background_index)
	background_option.item_selected.connect(_on_background_selected)
	content.add_child(background_option)

func _make_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 32)
	labels.append(label)
	return label

func _current_preset() -> Dictionary:
	return backgrounds.presets[clampi(Globals.background_index, 0, backgrounds.count() - 1)]

func _refresh_theme() -> void:
	var preset := _current_preset()
	var top: Color = preset["top"]
	var bottom: Color = preset["bottom"]
	var text_color := top.lerp(Color.WHITE, 0.85)
	var control_color := bottom.lightened(0.15)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(top.lightened(0.06), 0.9)
	panel_style.set_corner_radius_all(18)
	panel_style.set_border_width_all(2)
	panel_style.border_color = bottom.lightened(0.35)
	panel.add_theme_stylebox_override("panel", panel_style)

	for label in labels:
		label.add_theme_color_override("font_color", text_color)

	background_option.add_theme_color_override("font_color", text_color)
	background_option.add_theme_color_override("font_hover_color", text_color)
	background_option.add_theme_color_override("font_pressed_color", text_color)
	background_option.add_theme_color_override("font_focus_color", text_color)
	background_option.add_theme_stylebox_override("normal", _dropdown_box(control_color))
	background_option.add_theme_stylebox_override("hover", _dropdown_box(control_color))
	background_option.add_theme_stylebox_override("pressed", _dropdown_box(control_color))
	background_option.add_theme_stylebox_override("focus", _dropdown_box(control_color))

func _dropdown_box(color: Color) -> StyleBoxFlat:
	var style := _box(color, 12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	return style

func _box(color: Color, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	return style

func _draw() -> void:
	backgrounds.draw(self, size, Globals.background_index)

func _on_volume_changed(value: float) -> void:
	Globals.volume = value
	Globals._setvolume(value)
	volume_label.text = "Volume: %d%%" % round(value * 100)

func _on_background_selected(index: int) -> void:
	Globals.background_index = index
	Globals.save_data()
	_refresh_theme()
	queue_redraw()

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Main menu.tscn")
