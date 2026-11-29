extends Control
## Main menu, the first screen: the title over the stormy sky, with Play
## (starts the opening story) and Settings (a volume slider, saved).
## Keyboard works too: up/down to choose, Enter/Space to press.

const FONT := preload("res://fonts/Cinzel.ttf")
const TITLE_FONT := preload("res://fonts/Brotheric.otf")
const TEXT_COLOUR := Color("a3a3a3")
const HIGHLIGHT := Color.WHITE
const GLOW := Color(0.6, 0.35, 0.95)
const OPENING := "res://scenes/ui/intro.tscn"

var _main: VBoxContainer
var _settings: VBoxContainer
var _fade: ColorRect
var _volume_value: Label


func _ready() -> void:
	Weather.indoors = false
	Weather.silent = false
	add_child(StormSky.new())

	var title := Label.new()
	title.text = "Out of Sink"
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 110
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", TITLE_FONT)
	title.add_theme_font_size_override("font_size", 130)
	title.add_theme_color_override("font_color", TEXT_COLOUR)
	title.add_theme_constant_override("outline_size", 18)
	title.add_theme_color_override("font_outline_color", Color(GLOW, 0.08))
	add_child(title)

	_main = _column()
	var play := _button("Play", _play)
	_main.add_child(play)
	_main.add_child(_button("Settings", _open_settings))

	_settings = _column()
	_settings.visible = false
	_settings.add_child(_text("Volume", 34))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(360, 32)
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = roundf(GameState.volume * 100.0)
	slider.add_theme_stylebox_override("slider", _bar(Color(1, 1, 1, 0.25)))
	slider.add_theme_stylebox_override("grabber_area", _bar(Color(0.37, 0.83, 0.96, 0.8)))
	slider.add_theme_stylebox_override("grabber_area_highlight", _bar(Color(0.37, 0.83, 0.96, 1.0)))
	slider.value_changed.connect(_on_volume)
	row.add_child(slider)
	_volume_value = _text("%d" % slider.value, 26)
	_volume_value.custom_minimum_size.x = 56
	row.add_child(_volume_value)
	_settings.add_child(row)
	_settings.add_child(_button("Back", _close_settings))

	GameState.uncover_screen()
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)



func _column() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_top = 200
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 22)
	add_child(box)
	return box


func _text(text: String, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", TEXT_COLOUR)
	return label


## A text button: grey, turning white with a rounded white outline while the
## mouse is over it. Chosen with the keyboard it turns white, without the box.
func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 64)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 38)
	b.add_theme_color_override("font_color", TEXT_COLOUR)
	for state in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(state, HIGHLIGHT)
	var plain := StyleBoxEmpty.new()
	var lit := StyleBoxFlat.new()
	lit.bg_color = Color(GLOW, 0.12)
	lit.border_color = Color(1, 1, 1, 0.8)
	lit.set_border_width_all(2)
	lit.set_corner_radius_all(14)
	b.add_theme_stylebox_override("normal", plain)
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_stylebox_override("focus", plain)
	b.add_theme_stylebox_override("pressed", lit)
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(action)
	return b


func _bar(colour: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = colour
	s.set_corner_radius_all(4)
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


func _play() -> void:
	_main.visible = false
	var t := create_tween()
	t.tween_property(_fade, "color:a", 1.0, 0.7)
	await t.finished
	GameState.cover_screen()  # no flash of the empty frame between scenes
	get_tree().change_scene_to_file(OPENING)


func _open_settings() -> void:
	_main.visible = false
	_settings.visible = true
	get_viewport().gui_release_focus()


func _close_settings() -> void:
	GameState.save_settings()
	_settings.visible = false
	_main.visible = true
	get_viewport().gui_release_focus()


func _on_volume(value: float) -> void:
	GameState.volume = value / 100.0
	_volume_value.text = "%d" % value


func _unhandled_input(event: InputEvent) -> void:
	if _settings.visible and event.is_action_pressed("ui_cancel"):
		_close_settings()
		return
	# Nothing is selected until you use the keyboard; then start at the top.
	if get_viewport().gui_get_focus_owner() == null and (event.is_action_pressed("ui_down")
			or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_accept")):
		var column := _settings if _settings.visible else _main
		for child in column.get_children():
			if child is Button or child is HBoxContainer:
				(child if child is Button else child.get_child(0)).grab_focus()
				break
		get_viewport().set_input_as_handled()
