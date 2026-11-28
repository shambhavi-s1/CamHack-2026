extends Node
## Global state that survives scene changes. Autoloaded as `GameState`.

const MENU_SCENE := "res://scenes/ui/menu.tscn"
const ENDING_SCENE := "res://scenes/ui/ending.tscn"

## How many seconds of movement history the player keeps (the max echo delay).
const MAX_ECHO_DELAY := 10.0

## Play order. Add new levels here.
const LEVELS: Array[String] = [
	"res://levels/level_01.tscn",
	"res://levels/level_02.tscn",
	"res://levels/level_03.tscn",
]

## Picked on the start screen. Each level's background and ground colour come
## from here. Drop a PNG at res://art/backgrounds/<id>.png to replace the gradient.
const COLLEGES := {
	"kings": {"name": "King's", "sky_top": Color("1b2440"), "sky_bottom": Color("8fa8d8"), "ground": Color("6b5b45")},
	"trinity": {"name": "Trinity", "sky_top": Color("2a1730"), "sky_bottom": Color("d88f7a"), "ground": Color("5c4a4a")},
	"johns": {"name": "St John's", "sky_top": Color("10262a"), "sky_bottom": Color("7fc4b8"), "ground": Color("4a5548")},
	"girton": {"name": "Girton", "sky_top": Color("301a12"), "sky_bottom": Color("e0b36a"), "ground": Color("6e4a3a")},
}

## Memory fragments of the "someone significant" — one or more per level.
## The id is what a Pickup's `piece_id` refers to.
const PIECES := {
	"l1_ticket": "A torn punt ticket. The date is the day you met.",
	"l2_scarf": "Half of a striped scarf. Theirs, not yours.",
	"l3_photo": "A photo of two people. One face is blurred, as if it moved too fast.",
}

## Keyboard controls, registered at startup so they're easy to read and change.
const INPUTS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_W, KEY_UP, KEY_SPACE],
	"reset": [KEY_R],
}

var college_id := "kings"
var level_index := 0
var pieces: Dictionary = {}  # piece_id -> true


func _ready() -> void:
	for action: String in INPUTS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key: Key in INPUTS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func college() -> Dictionary:
	return COLLEGES[college_id]


func start_game(id: String) -> void:
	college_id = id
	level_index = 0
	pieces.clear()
	_load_level()


func next_level() -> void:
	level_index += 1
	if level_index >= LEVELS.size():
		get_tree().change_scene_to_file(ENDING_SCENE)
	else:
		_load_level()


func collect_piece(id: String) -> void:
	pieces[id] = true


func _load_level() -> void:
	get_tree().change_scene_to_file(LEVELS[level_index])
