class_name Level
extends Node2D
## Root script for every level. Needs child nodes named "Player" and "Echo".
## Adds the background, delay bar and camera limits, and finishes the level
## when every ExitDoor is occupied.

## How many seconds the echo lags behind the player in this level.
@export var echo_delay := 2.0
## Width of the level in pixels. The camera scrolls if it's wider than 1280.
@export var level_width := 1280
## Height of the level in pixels (y runs 0 at the top to this at the bottom).
## The camera scrolls vertically if it's taller than 720.
@export var level_height := 720
## The line the gravity flip reflects your echo across. -1 = middle of the level.
@export var flip_axis_y := -1.0
## Game-wide navy with a tiny hint of purple (same as the intro story screens).
@export var background := Color("15183c")

var _done := false
var _fade: ColorRect

@onready var player: Player = $Player
@onready var echo: Echo = $Echo


func _ready() -> void:
	# Keeps the order right when a level is launched directly with F6.
	var idx := GameState.LEVELS.find(scene_file_path)
	if idx >= 0:
		GameState.level_index = idx
	echo.delay = echo_delay
	echo.mirror_axis_x = level_width / 2.0
	echo.flip_axis_y = get_flip_axis_y()

	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = level_width
	cam.limit_bottom = level_height
	cam.reset_smoothing()

	_build_background()
	_build_hud()


func get_flip_axis_y() -> float:
	return flip_axis_y if flip_axis_y >= 0.0 else level_height / 2.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		get_tree().reload_current_scene()


func _physics_process(_delta: float) -> void:
	# Restart if you fall out the bottom, or up off the top while flipped.
	var py := player.global_position.y
	if py > level_height + 80 or py < -80:
		get_tree().reload_current_scene()
		return
	if not _done and _all_exits_filled():
		_complete()


func _all_exits_filled() -> bool:
	var exits := get_tree().get_nodes_in_group("exit")
	if exits.is_empty():
		return false
	for door: ExitDoor in exits:
		if not door.is_occupied():
			return false
	return true


func _complete() -> void:
	_done = true
	player.set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.6)
	await tween.finished
	GameState.next_level()


func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	var rect := ColorRect.new()
	rect.color = background
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	var bar := DelayBar.new()
	bar.echo = echo
	bar.position = Vector2(24, 24)
	layer.add_child(bar)

	_fade = ColorRect.new()
	_fade.color = Color(1, 1, 1, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
