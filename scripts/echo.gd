class_name Echo
extends Node2D
## Your echo: replays the player's recorded positions `delay` seconds late.
## It's a ghost, so it passes through walls, but its Hitbox (group "echo")
## still presses plates, fills echo doors and collects pickups.

@export var player: Player
## Seconds behind the player. Pickups can change it during a level.
@export var delay := 2.0:
	set(v):
		delay = clampf(v, 0.0, GameState.MAX_ECHO_DELAY)
## Mirror power-up: reflects the echo across a vertical line at `mirror_axis_x`.
@export var mirror := false
@export var mirror_axis_x := 640.0
## Constant offset from the replayed position.
@export var offset := Vector2.ZERO

@onready var hitbox: Area2D = $Hitbox


func _physics_process(_delta: float) -> void:
	if player == null or player.history.is_empty():
		return
	var frames := roundi(delay * Engine.physics_ticks_per_second)
	# Until there's enough history the echo waits at the oldest snapshot (the start).
	var idx := maxi(player.history.size() - 1 - frames, 0)
	var snap: Dictionary = player.history[idx]

	var pos: Vector2 = snap["pos"]
	if mirror:
		pos.x = 2.0 * mirror_axis_x - pos.x
	global_position = pos + offset
	_set_present(snap["visible"])


func _set_present(present: bool) -> void:
	if visible == present:
		return
	visible = present
	hitbox.set_deferred("monitorable", present)
