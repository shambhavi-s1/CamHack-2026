class_name Level
extends Node2D
## Root script for every level. Needs child nodes named "Player" and "Echo".
## Adds the sky, delay bar and camera limits, colours every pad to match the
## blocks it controls, and finishes the level when every ExitDoor is occupied.

## How many seconds the echo lags behind the player in this level.
@export var echo_delay := 2.0
## Width of the level in pixels. The camera scrolls if it's wider than 1280.
@export var level_width := 1280
## Height of the level in pixels (y runs 0 at the top to this at the bottom).
## The camera scrolls vertically if it's taller than 720.
@export var level_height := 720
## The line the gravity flip reflects your echo across. -1 = middle of the level.
@export var flip_axis_y := -1.0
## Start with the echo mirrored left/right across the level's centre line
## (the player and echo start on opposite sides of it).
@export var start_mirrored := false
## Optional background image, drawn over the default stormy sky (but still
## under the rain).
@export var background_texture: Texture2D

var _done := false
var _fade: ColorRect  # black; fades in at the start, out at the end

const FADE_IN := 0.7
const FADE_OUT := 0.7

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
	if start_mirrored:
		player.mirrored = true
		for snap in player.history:  # the first snapshot was taken before this
			snap["mirrored"] = true
		echo._physics_process(0.0)
	_colour_pads()

	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = level_width
	cam.limit_bottom = level_height
	cam.reset_smoothing()

	_build_background()
	_build_hud()
	create_tween().tween_property(_fade, "color:a", 0.0, FADE_IN)


## Restart the level (falling out, spikes).
func restart() -> void:
	get_tree().reload_current_scene.call_deferred()


func get_flip_axis_y() -> float:
	return flip_axis_y if flip_axis_y >= 0.0 else level_height / 2.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		get_tree().reload_current_scene()


func _physics_process(_delta: float) -> void:
	# Restart if you fall out the bottom, or up off the top while flipped.
	var py := player.global_position.y
	if py > level_height + 80 or py < -80:
		restart()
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
	tween.tween_property(_fade, "color:a", 1.0, FADE_OUT)
	await tween.finished
	GameState.next_level()


## Every pad takes the colour of the wall/platform/lift it controls.
func _colour_pads() -> void:
	for node in find_children("*", "", true, false):
		var plate = node.get("plate")
		if plate is PressurePlate and node is Block:
			plate.colour = (node as Block).color


func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	layer.add_child(StormSky.new())
	if background_texture:
		var rect := TextureRect.new()
		rect.texture = background_texture
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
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
	_fade.color = Color.BLACK  # starts opaque, then fades in
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
