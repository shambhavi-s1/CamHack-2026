class_name Level
extends Node2D
## Root script for every level. Needs child nodes named "Player" and "Echo".
## Adds the college background and HUD, and checks whether the exits are filled.

@export var title := "Untitled level"
@export_multiline var hint := ""
## Echo delay (seconds) at the start of this level.
@export var start_delay := 2.0
@export var mirror_axis_x := 640.0
## Falling below this restarts the level.
@export var kill_y := 1000.0

var _done := false
var _status: Label
var _banner: Label

@onready var player: Player = $Player
@onready var echo: Echo = $Echo


func _ready() -> void:
	echo.delay = start_delay
	echo.mirror_axis_x = mirror_axis_x
	_build_background()
	_build_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		get_tree().reload_current_scene()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file(GameState.MENU_SCENE)


func _physics_process(_delta: float) -> void:
	if player.global_position.y > kill_y:
		get_tree().reload_current_scene()
		return
	_status.text = "%s     echo delay %.1fs%s     memories %d/%d     [R] restart  [Esc] menu" % [
		title, echo.delay, "  (mirrored)" if echo.mirror else "",
		GameState.pieces.size(), GameState.PIECES.size()]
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
	_banner.text = "In sync!"
	await get_tree().create_timer(1.2).timeout
	GameState.next_level()


func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	var c := GameState.college()
	var path := "res://art/backgrounds/%s.png" % GameState.college_id
	var tex: Texture2D
	if ResourceLoader.exists(path):
		tex = load(path)
	else:
		var g := Gradient.new()
		g.set_color(0, c["sky_top"])
		g.set_color(1, c["sky_bottom"])
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		tex = gt
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	_status = Label.new()
	_status.position = Vector2(16, 10)
	_status.add_theme_font_size_override("font_size", 18)
	layer.add_child(_status)

	var hint_label := Label.new()
	hint_label.text = hint
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.position = Vector2(16, 40)
	hint_label.size = Vector2(900, 60)
	hint_label.modulate.a = 0.8
	layer.add_child(hint_label)

	_banner = Label.new()
	_banner.set_anchors_preset(Control.PRESET_CENTER)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_font_size_override("font_size", 64)
	_banner.add_theme_constant_override("outline_size", 12)
	_banner.add_theme_color_override("font_outline_color", Color.BLACK)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_BOTH
	layer.add_child(_banner)
