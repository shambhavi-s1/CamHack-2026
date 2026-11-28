class_name Player
extends CharacterBody2D
## The character you control. Every physics tick it saves a snapshot (position
## and flags) into `history`, which the Echo replays with a delay.

@export var speed := 300.0
@export var jump_velocity := -620.0
@export var gravity := 1500.0
## Lets you still jump a moment after walking off a ledge.
@export var coyote_time := 0.08
## Remembers a jump press made just before landing.
@export var jump_buffer_time := 0.1

## One snapshot per physics tick, oldest first.
var history: Array[Dictionary] = []
var facing := 1
## Set by Level.start_mirrored. While true, the echo replays your moves reflected left/right.
var mirrored := false
## Set by GravityPickup. Flips gravity for the player only; you fall to the ceiling.
var gravity_flipped := false:
	set(v):
		gravity_flipped = v
		up_direction = Vector2.DOWN if v else Vector2.UP
		_update_pivot()

var _mover: Mover
var _inputs: Dictionary = Mover.NO_INPUT

var _sprite: AnimatedSprite2D

## Pivot at the body centre; its scale flips the sprite to face left / upside down.
@onready var visual: Node2D = $Visual


func _ready() -> void:
	_mover = Mover.new(self)
	z_index = 1  # draw on top of the echo
	_sprite = CharacterSprites.make_sprite(visual, CharacterSprites.PLAYER_ROW)
	_record()  # the echo always has at least one frame to show


func _physics_process(delta: float) -> void:
	_inputs = {
		"dir": Input.get_axis("move_left", "move_right"),
		"jump_just": Input.is_action_just_pressed("jump"),
		"jump_held": Input.is_action_pressed("jump"),
		"jump_released": Input.is_action_just_released("jump"),
	}
	_mover.step(self, _inputs, -1.0 if gravity_flipped else 1.0, delta)
	if _inputs["dir"] != 0.0:
		facing = 1 if _inputs["dir"] > 0.0 else -1
	_animate()
	_record()


func _animate() -> void:
	if not is_on_floor():
		CharacterSprites.set_anim(_sprite, "jump")
	elif absf(velocity.x) > 1.0:
		CharacterSprites.set_anim(_sprite, "walk")
	else:
		CharacterSprites.set_anim(_sprite, "idle")
	_update_pivot()


func _update_pivot() -> void:
	if visual:
		visual.scale = Vector2(facing, -1.0 if gravity_flipped else 1.0)


func _record() -> void:
	# Add fields here (animation name, frame, etc.) and read them in echo.gd.
	history.push_back({
		"pos": global_position,
		"facing": facing,
		"mirrored": mirrored,
		"flipped": gravity_flipped,
		"anim": _sprite.animation,
		"frame": _sprite.frame,
	})
	var max_frames := int(GameState.MAX_ECHO_DELAY * Engine.physics_ticks_per_second) + 1
	while history.size() > max_frames:
		history.pop_front()
