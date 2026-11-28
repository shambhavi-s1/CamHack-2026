class_name Echo
extends Node2D
## Your echo (the ghost): always exactly where you were `delay` seconds ago,
## showing the same animation frame you showed then. It's a ghost, so it passes
## through walls and can't die, but its Hitbox (group "echo") still presses plates.
##
## Two reflections can be applied to the replayed position:
##   Mirror (Level.start_mirrored): reflected left/right across `mirror_axis_x`.
##   Gravity flip (GravityPickup): reflected top/bottom across `flip_axis_y`,
##   so while you run on the ceiling the echo runs along the floor.
## The gravity pickup only triggers when you're exactly on its axis, so the
## echo's path never jumps when the flip switches on or off.

## The ghost is a little see-through; it takes a purple tint while mirrored.
const TINT := Color(1, 1, 1, 0.7)
const MIRRORED_TINT := Color(0.8, 0.65, 1.0, 0.7)

@export var player: Player
## Seconds behind the player. Set per level by Level.echo_delay.
@export var delay := 2.0:
	set(v):
		delay = clampf(v, 0.0, GameState.MAX_ECHO_DELAY)
## Set by Level: the vertical centre line of the level.
@export var mirror_axis_x := 640.0
## Set by Level: the horizontal line the gravity flip reflects across.
@export var flip_axis_y := 360.0

## Whether the snapshot currently being replayed is mirrored.
var is_mirrored := false

var _sprite: AnimatedSprite2D

## Pivot at the body centre; its scale flips the sprite.
@onready var visual: Node2D = $Visual


func _ready() -> void:
	_sprite = CharacterSprites.make_sprite(visual, CharacterSprites.GHOST_ROW)
	_sprite.pause()  # frames come from the player's history, not a timer
	_physics_process(0.0)  # start on the player straight away, not at (0, 0)


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var frames := roundi(delay * Engine.physics_ticks_per_second)
	# Until `delay` seconds have passed, the echo waits at the start position.
	var idx := maxi(player.history.size() - 1 - frames, 0)
	var snap: Dictionary = player.history[idx]
	var pos: Vector2 = snap["pos"]
	var facing: int = snap["facing"]
	is_mirrored = snap["mirrored"]
	if is_mirrored:
		pos.x = 2.0 * mirror_axis_x - pos.x
		facing = -facing
	# Reflecting a flipped (upside-down) player top-to-bottom gives an upright echo.
	global_position = pos
	if snap["flipped"]:
		global_position.y = 2.0 * flip_axis_y - pos.y
	visual.scale = Vector2(facing, 1.0)

	CharacterSprites.set_anim(_sprite, snap.get("anim", "idle"), snap.get("frame", 0))
	_sprite.pause()
	visual.modulate = MIRRORED_TINT if is_mirrored else TINT
