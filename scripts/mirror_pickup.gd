class_name MirrorPickup
extends Area2D
## Mirror power-up. From the moment you collect it, your echo moves the
## opposite way to you (it replays your path reflected across the centre).
## Set `mirrored` off for the anti-mirror that switches it back.
##
## Always sits exactly on the level's centre line, and only triggers when the
## player is centred on it (within TOLERANCE px). The trigger is a tall column
## so you can't jump over it by accident.

const TOLERANCE := 4.0

@export var mirrored := true
## Height of the trigger column, centred on this node.
@export var height := 200.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0b10  # player only
	# Snap to the exact centre of the level, whatever the editor position is.
	var level := owner as Level
	if level:
		global_position.x = level.level_width / 2.0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(32, height)
	shape.shape = rect
	add_child(shape)


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player and absf(body.global_position.x - global_position.x) <= TOLERANCE:
			body.global_position.x = global_position.x
			(body as Player).mirrored = mirrored
			queue_free()
			return


func _draw() -> void:
	var c := Color(0.73, 0.55, 0.95)
	# Centre line.
	draw_dashed_line(Vector2(0, -height / 2.0), Vector2(0, height / 2.0), Color(c, 0.3), 2.0, 8.0)
	# Two arrows: pointing apart = mirror, pointing together = un-mirror.
	var d := 1.0 if mirrored else -1.0
	for side: float in [-1.0, 1.0]:
		var base: float = side * 4.0 if mirrored else side * 16.0
		var tip: float = base + side * 12.0 * d
		draw_colored_polygon(PackedVector2Array([
			Vector2(tip, 0), Vector2(base, -10), Vector2(base, 10)]), c)
