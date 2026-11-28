class_name Mover
extends RefCounted
## Platformer movement (gravity, coyote time, jump buffer, variable jump),
## handling flipped gravity. Settings are copied from the Player's exports.

const NO_INPUT := {"dir": 0.0, "jump_just": false, "jump_held": false, "jump_released": false}

var speed: float
var jump_velocity: float
var gravity: float
var coyote_time: float
var jump_buffer_time: float

var _coyote := 0.0
var _jump_buffer := 0.0


func _init(settings: Player) -> void:
	speed = settings.speed
	jump_velocity = settings.jump_velocity
	gravity = settings.gravity
	coyote_time = settings.coyote_time
	jump_buffer_time = settings.jump_buffer_time


## `inputs` looks like NO_INPUT. `gravity_sign` is 1 for normal, -1 for flipped.
## The body's up_direction must match the gravity sign.
func step(body: CharacterBody2D, inputs: Dictionary, gravity_sign: float, delta: float) -> void:
	if body.is_on_floor():
		_coyote = coyote_time
	else:
		body.velocity.y += gravity * gravity_sign * delta
		_coyote -= delta

	_jump_buffer -= delta
	if inputs["jump_just"]:
		_jump_buffer = jump_buffer_time
	# Holding jump re-jumps as soon as you land.
	if (_jump_buffer > 0.0 or inputs["jump_held"]) and _coyote > 0.0:
		body.velocity.y = jump_velocity * gravity_sign
		_jump_buffer = 0.0
		_coyote = 0.0
	if inputs["jump_released"] and body.velocity.y * gravity_sign < 0.0:
		body.velocity.y *= 0.5  # let go early for a shorter hop

	body.velocity.x = inputs["dir"] * speed
	body.move_and_slide()
