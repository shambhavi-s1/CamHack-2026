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
## Draw every block as square stone bricks (the old look) instead of grass and trees.
@export var stone_blocks := false
## With stone_blocks: how much to darken the bricks (0 = as coloured, 1 = black).
@export_range(0.0, 1.0) var stone_darken := 0.0
## Inside: a stone brick wall behind the level instead of the sky, no rain or
## lightning flashes, and the storm muffled.
@export var indoors := false
## The last level: on finishing, the echo jumps for joy, then the screen fades
## to black and this scene (the ending) plays instead of the next level.
@export_file("*.tscn") var ending_scene := ""

var _done := false
var _fade: ColorRect  # black; fades in at the start, out at the end

const FADE_IN := 0.7
const FADE_OUT := 0.7
## How far ground and water carry on below the bottom of the level.
const BELOW_SCREEN := 48.0
const BRICK := preload("res://art/brick.png")
const INDOOR_BRICK_SCALE := 3.0
const INDOOR_WALL := Color(0.2, 0.19, 0.24)  # the back wall, darker than the blocks

@onready var player: Player = $Player
@onready var echo: Echo = $Echo


func _ready() -> void:
	# Keeps the order right when a level is launched directly with F6.
	var idx := GameState.LEVELS.find(scene_file_path)
	if idx >= 0:
		GameState.level_index = idx
	Weather.indoors = indoors
	echo.delay = echo_delay
	echo.mirror_axis_x = level_width / 2.0
	echo.flip_axis_y = get_flip_axis_y()
	if start_mirrored:
		player.mirrored = true
		for snap in player.history:  # the first snapshot was taken before this
			snap["mirrored"] = true
		echo._physics_process(0.0)
	_dress_blocks()
	_colour_pads()  # after, so pads match any colour change made above

	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = level_width
	cam.limit_bottom = level_height
	cam.reset_smoothing()

	_build_background()
	_build_hud()
	GameState.uncover_screen()  # our own black fade is in place now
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
	if ending_scene != "":
		await _echo_celebrates()
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, FADE_OUT)
	await tween.finished
	if ending_scene != "":
		# Stay black and silent through the scene change.
		Weather.silent = true
		GameState.cover_screen()
		get_tree().change_scene_to_file(ending_scene)
	else:
		GameState.next_level()


## The echo (now standing in her door) jumps up and down for joy a few times,
## in her idle pose, before the screen fades to black.
func _echo_celebrates() -> void:
	echo.set_physics_process(false)
	var sprite: AnimatedSprite2D = echo._sprite
	CharacterSprites.set_anim(sprite, "idle", 0)
	sprite.pause()
	var ground := echo.position.y
	await get_tree().create_timer(0.3).timeout
	for i in 3:
		var t := create_tween()
		t.tween_property(echo, "position:y", ground - 56.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		t.tween_property(echo, "position:y", ground, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		t.tween_interval(0.12)
		await t.finished
	await get_tree().create_timer(0.3).timeout


## Every pad takes the colour of the wall/platform/lift it controls.
func _colour_pads() -> void:
	for node in find_children("*", "", true, false):
		var plate = node.get("plate")
		if plate is PressurePlate and node is Block:
			plate.colour = (node as Block).color


## Fits the blocks' art to the layout: water (with sloped banks) in every gap
## in the floor, square ground ends where they meet it, ground carried on
## below the bottom of the screen, hidden walls outside the level, and trees
## hung upside down from ceilings.
func _dress_blocks() -> void:
	var blocks: Array[Block] = []
	for node in find_children("*", "Block", true, false):
		if not node is Shimmer:
			blocks.append(node as Block)
	if stone_blocks:
		for b in blocks:
			if b.look == Block.Look.AUTO:
				b.look = Block.Look.STONE
			if stone_darken > 0.0:
				b.color = b.color.darkened(stone_darken)
		return

	for b in blocks:
		var r := _rect_of(b)
		if b.look == Block.Look.AUTO and b.is_tall():
			b.hide_art = r.end.x <= 0.0 or r.position.x >= level_width
			b.hang = _touches(blocks, b, r, false) and not _touches(blocks, b, r, true)
		elif b.is_ground() and not b.echo_only:
			# Carry ground on past the bottom and sides of the level.
			if r.end.y >= level_height - 1.0:
				b.extend_down = BELOW_SCREEN
			if r.end.x >= level_width - 1.0:
				b.extend_right = BELOW_SCREEN
			if r.position.x <= 1.0:
				b.extend_left = BELOW_SCREEN

	# Floor pieces, left to right. Lifts and vanishing platforms don't fill a
	# pit: they float on its water.
	var floor: Array[Block] = []
	for b in blocks:
		if b.is_ground() and not b.echo_only and not b is Gate and not b is Elevator \
				and _rect_of(b).end.y >= level_height - 1.0:
			floor.append(b)
	floor.sort_custom(func(a: Block, b: Block) -> bool: return _rect_of(a).position.x < _rect_of(b).position.x)
	var last: Block = null  # the piece reaching furthest right so far
	for b in floor:
		var r := _rect_of(b)
		if last != null:
			var lr := _rect_of(last)
			if r.position.x > lr.end.x + 2.0:
				_add_water(last, b, lr, r)
		if last == null or r.end.x > _rect_of(last).end.x:
			last = b


func _add_water(left: Block, right: Block, lr: Rect2, rr: Rect2) -> void:
	var water := Water.new()
	var top := maxf(lr.position.y, rr.position.y)
	water.position = Vector2(lr.end.x, top)
	water.size = Vector2(rr.position.x - lr.end.x, level_height + BELOW_SCREEN - top)
	# Sloped banks, with the ground squared off to meet them.
	var banks := water.size.x >= Water.TILE * 2.0
	water.bank_left = banks
	water.bank_right = banks
	left.square_right = banks
	right.square_left = banks
	add_child(water)


func _rect_of(b: Block) -> Rect2:
	return Rect2(b.global_position - b.size / 2.0, b.size)


## Whether something solid touches the wall `b` from below (or above).
func _touches(blocks: Array[Block], b: Block, r: Rect2, below: bool) -> bool:
	var edge := r.end.y if below else r.position.y
	if (below and edge >= level_height - 1.0) or (not below and edge <= 1.0):
		return true
	for o in blocks:
		if o == b or o.is_tall():
			continue
		var orect := _rect_of(o)
		var other_edge := orect.position.y if below else orect.end.y
		if absf(other_edge - edge) < 2.0 and orect.position.x < r.end.x and orect.end.x > r.position.x:
			return true
	return false


func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -10
	add_child(layer)
	if indoors:
		# A brick wall fixed to the level (it scrolls with the camera).
		layer.follow_viewport_enabled = true
		var wall := TextureRect.new()
		wall.texture = BRICK
		wall.stretch_mode = TextureRect.STRETCH_TILE
		wall.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		wall.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wall.scale = Vector2(INDOOR_BRICK_SCALE, INDOOR_BRICK_SCALE)
		wall.position = Vector2(-200, -200)
		wall.size = (Vector2(level_width, level_height) + Vector2(400, 400)) / INDOOR_BRICK_SCALE
		wall.self_modulate = INDOOR_WALL
		layer.add_child(wall)
		return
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
