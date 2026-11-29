@tool
class_name Spikes
extends Area2D
## A block of spikes: kills the player on touch (the echo is a ghost and is
## unaffected). The node's position is the middle of the spikes' base, so put it
## on the surface they sit on. Rotate 180 degrees to hang them from a ceiling
## (they then use the sheet's own downward spike, not a flipped upward one).
## The hitbox is a little smaller than the art, to be fair.
##
## Art: res://art/spike2.png, four 16x16 spikes (up, right, down, left),
## repeated across the patch and stretched to twice as tall.

const TEXTURE := preload("res://art/spike2.png")
const TILE := 16.0
const UP_TILE := Rect2(0, 0, 16, 16)
const DOWN_TILE := Rect2(32, 0, 16, 16)
const STRETCH := Vector2(1.0, 2.0)
const PATCH_UNIT := 20.0  # patch widths round to this (as with the old spikes)
const HEIGHT := TILE * STRETCH.y

## Width in pixels; rounded to whole spikes. 80 = 4 spikes (a bit wider than a pad).
@export var width := 80.0:
	set(v):
		width = maxf(PATCH_UNIT, roundf(v / PATCH_UNIT) * PATCH_UNIT)
		_refresh()

var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0b10  # player only
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_refresh()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _refresh() -> void:
	if _shape:
		# Lower two-thirds of the spikes, slightly narrower than the art.
		var h := HEIGHT * 0.65
		(_shape.shape as RectangleShape2D).size = Vector2(width - 8.0, h)
		_shape.position = Vector2(0, -h / 2.0)
	queue_redraw()


func _draw() -> void:
	# Hanging (rotated ~180): undo the rotation and draw the downward spike, so
	# its shading is the right way round. Either way the spikes start at the
	# node and point away from the surface.
	var hanging := absf(wrapf(rotation, -PI, PI)) > PI / 2.0
	var tile := DOWN_TILE if hanging else UP_TILE
	if hanging:
		draw_set_transform(Vector2.ZERO, PI)
	var step := TILE * STRETCH.x
	var count := maxi(int(roundf(width / step)), 1)
	var x := -count * step / 2.0
	var y := 0.0 if hanging else -HEIGHT
	for i in count:
		draw_texture_rect_region(TEXTURE, Rect2(x + i * step, y, step, HEIGHT), tile)
	draw_set_transform(Vector2.ZERO)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		var level := owner as Level
		if level:
			level.restart()
		else:
			get_tree().reload_current_scene.call_deferred()
