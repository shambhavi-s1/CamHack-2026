class_name GravityPickup
extends Area2D
## Flips gravity for the player only: you fall up to the ceiling. Your echo
## stays a position replay, reflected top/bottom across the level's
## `flip_axis_y`, so it runs along the floor below you.
##
## Always sits exactly on the flip axis, and only triggers when the player's
## centre is on it (within TOLERANCE px). In practice: stand on a ledge whose
## top is 24px below the axis. Then the echo splits off from you smoothly.
## Touch another one to flip back.

const TOLERANCE := 4.0
const COLOUR := Color(0.95, 0.5, 0.3)


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0b10  # player only
	var level := owner as Level
	if level:
		global_position.y = level.get_flip_axis_y()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(28, 28)
	shape.shape = rect
	add_child(shape)


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player and absf(body.global_position.y - global_position.y) <= TOLERANCE:
			var p := body as Player
			p.global_position.y = global_position.y
			p.velocity.y = 0.0
			p.gravity_flipped = not p.gravity_flipped
			queue_free()
			return


func _draw() -> void:
	# The flip line.
	draw_dashed_line(Vector2(-60, 0), Vector2(60, 0), Color(COLOUR, 0.35), 2.0, 8.0)
	draw_circle(Vector2.ZERO, 14.0, Color(COLOUR, 0.25))
	# Up and down arrows.
	for d: float in [-1.0, 1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, d * 12.0), Vector2(-7, d * 3.0), Vector2(7, d * 3.0)]), COLOUR)
