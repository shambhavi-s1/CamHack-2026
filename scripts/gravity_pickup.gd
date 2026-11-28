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
const COLOUR := Color(0.8, 0.85, 0.95)  # the faint disc behind the arrows
const UP_COLOUR := Color("5fd4f5")
const DOWN_COLOUR := Color("a6a6ae")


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
	# Soft halo, then a cyan arrow up (you go to the ceiling) and a grey arrow
	# down (your echo stays below).
	draw_circle(Vector2.ZERO, 24.0, Color(COLOUR, 0.08))
	draw_arc(Vector2.ZERO, 23.0, 0.0, TAU, 40, Color(COLOUR, 0.25), 1.5)
	_ornate_arrow(Vector2(-10, 0), -1.0, UP_COLOUR)
	_ornate_arrow(Vector2(10, 0), 1.0, DOWN_COLOUR)


## An ornate arrow: notched head with curled barbs, a diamond knot on the
## shaft and a fletched tail. Drawn pointing up, flipped for dir = 1 (down).
func _ornate_arrow(at: Vector2, dir: float, colour: Color) -> void:
	var outline := colour.darkened(0.65)
	draw_set_transform(at, 0.0, Vector2(1.0, -dir))
	# fletching
	for y: float in [9.0, 12.5]:
		draw_line(Vector2(0, y), Vector2(-5, y + 5), outline, 3.5)
		draw_line(Vector2(0, y), Vector2(5, y + 5), outline, 3.5)
		draw_line(Vector2(0, y), Vector2(-5, y + 5), colour, 1.8)
		draw_line(Vector2(0, y), Vector2(5, y + 5), colour, 1.8)
	# shaft
	draw_line(Vector2(0, -8), Vector2(0, 14), outline, 4.0)
	draw_line(Vector2(0, -8), Vector2(0, 14), colour, 2.0)
	# diamond knot
	var knot := PackedVector2Array([Vector2(0, -1), Vector2(3.5, 2.5), Vector2(0, 6), Vector2(-3.5, 2.5)])
	draw_colored_polygon(knot, colour)
	draw_polyline(knot + PackedVector2Array([knot[0]]), outline, 1.2)
	# notched head
	var head := PackedVector2Array([
		Vector2(0, -19), Vector2(7.5, -6), Vector2(2.5, -8.5), Vector2(0, -6.5),
		Vector2(-2.5, -8.5), Vector2(-7.5, -6)])
	draw_colored_polygon(head, colour)
	draw_polyline(head + PackedVector2Array([head[0]]), outline, 1.2)
	# curled barbs
	for side: float in [-1.0, 1.0]:
		draw_arc(Vector2(side * 7.5, -3.5), 2.2, 0.0, TAU, 12, outline, 1.2)
		draw_circle(Vector2(side * 7.5, -3.5), 1.4, colour)
	# highlight on the head
	draw_line(Vector2(-1, -15), Vector2(-4, -9), colour.lightened(0.5), 1.0)
	draw_set_transform(Vector2.ZERO)
