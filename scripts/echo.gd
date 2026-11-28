class_name Echo
extends Node2D
## Your echo: replays the player's recorded positions `delay` seconds late.
## It's a ghost, so it passes through walls, but its Hitbox (group "echo")
## still presses plates.
##
## Mirroring: snapshots recorded while the player was `mirrored` are reflected
## across `mirror_axis_x`. Mirror pickups only work when the player is exactly
## on that axis, so the echo's path never jumps when mirroring switches.
## In a symmetric level this is the same as swapping left/right inputs.

const COLOUR := Color(0.37, 0.83, 0.96, 0.5)
const MIRRORED_COLOUR := Color(0.73, 0.55, 0.95, 0.55)

@export var player: Player
## Seconds behind the player. Set per level by Level.echo_delay.
@export var delay := 2.0:
	set(v):
		delay = clampf(v, 0.0, GameState.MAX_ECHO_DELAY)
## Set by Level to the centre of the level.
@export var mirror_axis_x := 640.0

## Whether the snapshot currently being replayed is mirrored.
var is_mirrored := false

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	_physics_process(0.0)  # start on the player straight away, not at (0, 0)


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var frames := roundi(delay * Engine.physics_ticks_per_second)
	# Until `delay` seconds have passed, the echo waits at the start position.
	var idx := maxi(player.history.size() - 1 - frames, 0)
	var snap: Dictionary = player.history[idx]
	var pos: Vector2 = snap["pos"]
	is_mirrored = snap["mirrored"]
	if is_mirrored:
		pos.x = 2.0 * mirror_axis_x - pos.x
	global_position = pos
	visual.color = MIRRORED_COLOUR if is_mirrored else COLOUR
