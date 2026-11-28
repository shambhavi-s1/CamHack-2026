class_name Player
extends CharacterBody2D
## The character you control. Every physics tick it saves a snapshot into
## `history`, which the Echo replays with a delay.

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
var in_transit := false  # true while travelling through a portal

var _coyote := 0.0
var _jump_buffer := 0.0

@onready var shape: CollisionShape2D = $Shape


func _ready() -> void:
	_record()  # the echo always has at least one frame to show


func _physics_process(delta: float) -> void:
	if not in_transit:
		_move(delta)
	_record()


func _move(delta: float) -> void:
	if is_on_floor():
		_coyote = coyote_time
	else:
		velocity.y += gravity * delta
		_coyote -= delta

	_jump_buffer -= delta
	if Input.is_action_just_pressed("jump"):
		_jump_buffer = jump_buffer_time
	if _jump_buffer > 0.0 and _coyote > 0.0:
		velocity.y = jump_velocity
		_jump_buffer = 0.0
		_coyote = 0.0
	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= 0.5  # let go early for a shorter hop

	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = dir * speed
	if dir != 0.0:
		facing = signi(int(sign(dir)))
	move_and_slide()


func _record() -> void:
	# Add fields here (animation name, frame, etc.) and read them in echo.gd.
	history.push_back({"pos": global_position, "facing": facing, "visible": not in_transit})
	var max_frames := int(GameState.MAX_ECHO_DELAY * Engine.physics_ticks_per_second) + 1
	while history.size() > max_frames:
		history.pop_front()


## Called by a Portal. The player vanishes and reappears at `exit_pos`
## after `transit_time` seconds. The echo replays the gap too.
func enter_portal(exit_pos: Vector2, transit_time: float) -> void:
	if in_transit:
		return
	in_transit = true
	velocity = Vector2.ZERO
	visible = false
	shape.set_deferred("disabled", true)
	await get_tree().create_timer(transit_time, false, true).timeout
	global_position = exit_pos
	visible = true
	shape.set_deferred("disabled", false)
	in_transit = false
