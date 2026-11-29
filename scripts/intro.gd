extends Control
## Opening story: one line per screen over the stormy sky, then the credit and
## the title (with a lightning strike), then level 1. With `ending` on it plays
## the ending instead (ENDING_SCREENS), finishing on the title.
## Any key, click or jump moves on (after the line has faded in). Esc skips.

const GLOW := Color(0.6, 0.35, 0.95)  # purple glow around all text
## Glow layers behind the text: outline width (px) and opacity, widest and faintest last.
const GLOW_LAYERS := [[6, 0.06], [14, 0.045], [24, 0.035], [36, 0.025]]
const TEXT_COLOUR := Color("a3a3a3")
const FONT := preload("res://fonts/Cinzel.ttf")
## Brotheric (demo, free for personal use - see fonts/Brotheric-LICENSE.txt).
const TITLE_FONT := preload("res://fonts/Brotheric.otf")

## Each screen is a line of text with a style, or a fade to black.
## "auto": seconds before moving on by itself (a key still skips it).
const SCREENS := [
	{"style": "story", "text": "Out for a night-time stroll along the Backs, you encounter a shivering, miserable-looking ghost."},
	{"style": "story", "text": "She explains that she used to live in the King's College bathrooms, until they were flooded and she was washed into the river Cam."},
	{"style": "story", "text": "The ghost is terrified - she hasn't been outside in centuries - so vows to stick with you as long you lead her back home to her favourite sink."},
	{"style": "story", "text": "Feeling a sudden sense of responsibility for this poor soul, you accept."},
	{"fade": true},
	{"style": "credit", "text": "The Magpies present...", "auto": 2.5},
	{"style": "title", "text": "Out of Sink", "lightning": true},
]

## The ending (scenes/ui/ending.tscn, `ending` on): after level 7, on a silent
## black screen, then the storm comes back with the lightning and the title,
## which stays up as the final screen.
const ENDING_SCREENS := [
	{"style": "story", "text": "You usher the ghost back into her toilet, and she thanks you for all you have done. With a huge grin, she climbs back into her sink and descends, giggling, back down the drain…"},
	{"style": "title", "text": "Out of Sink", "lightning": true, "storm_returns": true, "final": true, "wait": 1.5,
		"subtitle": "Thank You for Playing"},
]

## Darkens the sky behind the ending's title slide.
const END_SHADE := Color(0, 0, 0, 0.45)

const STYLES := {
	"story": {"size": 30, "colour": TEXT_COLOUR, "font": FONT, "fade_in": 1.0},
	"credit": {"size": 28, "colour": TEXT_COLOUR, "font": FONT, "fade_in": 1.0},
	"title": {"size": 140, "colour": TEXT_COLOUR, "font": TITLE_FONT, "fade_in": 0.15},
}

## Play the ending instead of the opening.
@export var ending := false

var _index := -1
var _screens: Array = SCREENS
var _busy := false  # true while fading, so key presses don't skip half a fade
var _bg: ColorRect  # covers the sky: clear, briefly black between story and credits
var _label: Label
var _hint: Label
var _sub: Label  # a line under the title (the ending's "Thank You for Playing")


func _ready() -> void:
	Weather.indoors = false
	if ending:
		_screens = ENDING_SCREENS
		Weather.silent = true  # black and silent until the title
	add_child(StormSky.new())
	_bg = ColorRect.new()
	_bg.color = Color.BLACK if ending else Color(0, 0, 0, 0)
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.offset_left = 160
	_label.offset_right = -160
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_constant_override("line_spacing", 10)
	_label.add_theme_font_override("font", FONT)
	_add_glow(_label, 1.0)
	_label.modulate.a = 0.0
	add_child(_label)

	_sub = Label.new()
	_sub.set_anchors_preset(Control.PRESET_FULL_RECT)
	_sub.offset_top = 300  # centred, well below the title
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sub.add_theme_font_override("font", FONT)
	_sub.add_theme_color_override("font_color", TEXT_COLOUR)
	_add_glow(_sub, 1.0)
	_sub.modulate.a = 0.0
	add_child(_sub)

	_hint = Label.new()
	_hint.text = "press any key"
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.offset_bottom = -40
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 24)
	_hint.add_theme_font_override("font", FONT)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	_add_glow(_hint, 0.5)
	_hint.modulate.a = 0.0
	add_child(_hint)

	# Coming from the menu or the last level: drop the black cover. The
	# opening fades in from black; the ending's first screen is black anyway.
	GameState.uncover_screen(0.0 if ending else 0.8)
	_next()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_start_game()
		return
	var key := event as InputEventKey
	var mouse := event as InputEventMouseButton
	var pressed := (key != null and key.pressed and not key.echo) or (mouse != null and mouse.pressed)
	if pressed:
		get_viewport().set_input_as_handled()
		if not _busy:
			_next()


func _next() -> void:
	_busy = true
	_hint.modulate.a = 0.0
	if _label.modulate.a > 0.0:
		await _fade(_label, 0.0, 0.5)

	_index += 1
	if _index >= _screens.size():
		_start_game()
		return
	var screen: Dictionary = _screens[_index]

	if screen.has("fade"):
		var t := create_tween()
		t.tween_property(_bg, "color", Color.BLACK, 1.6)
		t.tween_interval(0.8)
		# Back to clear: the same sky as everywhere else behind the credits and title.
		t.tween_property(_bg, "color", Color(0, 0, 0, 0), 1.2)
		await t.finished
		_next()
		return

	if screen.has("wait"):
		await get_tree().create_timer(screen["wait"]).timeout  # hold on black a moment
	var style: Dictionary = STYLES[screen["style"]]
	_set_text(_label, screen["text"], style["size"], style["font"])
	_label.add_theme_color_override("font_color", style["colour"])
	if screen.get("storm_returns", false):
		# Under the flash: the black lifts to the sky, and the rain and sound return.
		Weather.silent = false
		_bg.color = END_SHADE
		RenderingServer.set_default_clear_color(
			ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color"))
	if screen.get("lightning", false):
		Weather.lightning(true)  # very bright flash and an immediate thunder crack
	await _fade(_label, 1.0, style["fade_in"])
	if screen.has("subtitle"):
		await get_tree().create_timer(1.5).timeout
		_set_text(_sub, screen["subtitle"], 34, FONT)
		_fade(_sub, 1.0, 2.0)
	if screen.get("final", false):
		return  # stays up for good: _busy stays true, so keys do nothing
	_busy = false

	var shown := _index
	if screen.has("auto"):
		await get_tree().create_timer(screen["auto"]).timeout
		if _index == shown and not _busy:
			_next()
	else:
		await get_tree().create_timer(1.2).timeout
		if _index == shown and not _busy:
			_fade(_hint, 0.9, 0.8)


## Soft, spread-out glow: transparent copies of the text drawn behind it, each
## with a wider and fainter purple outline, so they stack into a gentle falloff.
## Use _set_text() to change the text so the copies follow.
func _add_glow(label: Label, strength: float) -> void:
	for spec: Array in GLOW_LAYERS:
		var layer := Label.new()
		layer.set_anchors_preset(Control.PRESET_FULL_RECT)
		layer.show_behind_parent = true
		layer.horizontal_alignment = label.horizontal_alignment
		layer.vertical_alignment = label.vertical_alignment
		layer.autowrap_mode = label.autowrap_mode
		layer.add_theme_font_override("font", FONT)
		layer.add_theme_constant_override("line_spacing", label.get_theme_constant("line_spacing"))
		layer.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		layer.add_theme_constant_override("outline_size", int(spec[0] * strength))
		layer.add_theme_color_override("font_outline_color", Color(GLOW, spec[1]))
		label.add_child(layer)
	_set_text(label, label.text, label.get_theme_font_size("font_size"), FONT)


func _set_text(label: Label, text: String, font_size: int, font: Font) -> void:
	for node in [label] + label.get_children():
		var l := node as Label
		l.text = text
		l.add_theme_font_size_override("font_size", font_size)
		l.add_theme_font_override("font", font)


func _fade(node: CanvasItem, alpha: float, seconds: float) -> Signal:
	var t := create_tween()
	t.tween_property(node, "modulate:a", alpha, seconds)
	return t.finished


func _start_game() -> void:
	if ending:
		return  # nothing to skip to: the title is the final screen
	set_process_unhandled_input(false)
	_busy = true
	# Fade to black; the level then fades in from black.
	var t := create_tween().set_parallel()
	t.tween_property(_bg, "color", Color.BLACK, 0.7)
	t.tween_property(_label, "modulate:a", 0.0, 0.5)
	t.tween_property(_hint, "modulate:a", 0.0, 0.3)
	await t.finished
	GameState.load_level(0)  # covers the screen through the change
