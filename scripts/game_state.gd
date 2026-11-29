extends Node
## Global state that survives scene changes. Autoloaded as `GameState`.

## How many seconds of movement history the player keeps (the max echo delay).
const MAX_ECHO_DELAY := 10.0

## Play order. Add new levels here.
const LEVELS: Array[String] = [
	"res://levels/level_01.tscn",
	"res://levels/level_02.tscn",
	"res://levels/level_03.tscn",
	"res://levels/level_04.tscn",
	"res://levels/level_05.tscn",
	"res://levels/level_06.tscn",
	"res://levels/level_07.tscn",
]

## Keyboard controls, registered at startup so they're easy to read and change.
const INPUTS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_W, KEY_UP, KEY_SPACE],
	"reset": [KEY_R],
}

var level_index := 0

## Overall sound level, 0..1 (Settings). Saved between sessions.
var volume := 0.8:
	set(v):
		volume = clampf(v, 0.0, 1.0)
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))

const SETTINGS_PATH := "user://settings.cfg"

var _level_select: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so the level select works while paused
	for action: String in INPUTS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: Key in INPUTS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		volume = cfg.get_value("audio", "volume", volume)
	else:
		volume = volume  # apply the default


## A black screen over everything (even the rain) that outlives scene
## changes. Cover before changing scene so the empty frame in between (the
## clear colour and rain) never shows; the next scene calls uncover_screen().
func cover_screen() -> void:
	if get_tree().root.has_node("ScreenCover"):
		return
	var cover := CanvasLayer.new()
	cover.name = "ScreenCover"
	cover.layer = 120
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	cover.add_child(black)
	get_tree().root.add_child(cover)


## Takes the cover away once the new scene has drawn (optionally fading it).
func uncover_screen(fade := 0.0) -> void:
	var cover := get_tree().root.get_node_or_null("ScreenCover")
	if cover == null:
		return
	cover.name = "ScreenCoverLeaving"  # so a new cover can be made meanwhile
	await get_tree().process_frame
	await get_tree().process_frame
	if fade > 0.0:
		var t := cover.create_tween()
		t.tween_property(cover.get_child(0), "color:a", 0.0, fade)
		await t.finished
	cover.queue_free()


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume)
	cfg.save(SETTINGS_PATH)


func is_last_level() -> bool:
	return level_index >= LEVELS.size() - 1


func next_level() -> void:
	load_level((level_index + 1) % LEVELS.size())  # loops back after the last one


func load_level(index: int) -> void:
	level_index = index
	_close_level_select()
	cover_screen()
	get_tree().change_scene_to_file(LEVELS[level_index])


# --- Dev level select -------------------------------------------------------
# Debug builds only (running from the editor counts; release exports don't).
#   Tab      open/close the level list (pauses the game)
#   1-9      jump straight to that level


func _input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.physical_keycode == KEY_TAB:
		if _level_select:
			_close_level_select()
		else:
			_open_level_select()
		get_viewport().set_input_as_handled()
		return
	var n := key.physical_keycode - KEY_1
	if n >= 0 and n < mini(LEVELS.size(), 9):
		load_level(n)
		get_viewport().set_input_as_handled()


func _open_level_select() -> void:
	get_tree().paused = true
	_level_select = CanvasLayer.new()
	_level_select.layer = 100
	add_child(_level_select)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_level_select.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_level_select.add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	center.add_child(box)

	var title := Label.new()
	title.text = "Level select (dev)  ·  Tab to close"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	for i in LEVELS.size():
		var b := Button.new()
		b.text = "%d   %s%s" % [i + 1, LEVELS[i].get_file().get_basename(),
				"   (current)" if i == level_index else ""]
		b.custom_minimum_size = Vector2(320, 40)
		b.pressed.connect(load_level.bind(i))
		box.add_child(b)
		if i == level_index:
			b.call_deferred("grab_focus")


func _close_level_select() -> void:
	get_tree().paused = false
	if _level_select:
		_level_select.queue_free()
		_level_select = null
