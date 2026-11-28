@tool
class_name Spikes
extends Area2D
## A block of spikes: kills the player on touch (the echo is a ghost and is
## unaffected). The node's position is the middle of the spikes' base, so put it
## on the surface they sit on. Rotate 180 degrees to hang them from a ceiling.
## The hitbox is a little smaller than the art, to be fair.

const TEXTURE := preload("res://art/spikes.png")  # one 10x17 spike; tiles seamlessly
const ART_SCALE := 2.0
const SPIKE := 10.0 * ART_SCALE  # width of one spike on screen
const HEIGHT := 17.0 * ART_SCALE

## Width in pixels; rounded to whole spikes. 80 = 4 spikes (a bit wider than a pad).
@export var width := 80.0:
	set(v):
		width = maxf(SPIKE, roundf(v / SPIKE) * SPIKE)
		_refresh()

var _shape: CollisionShape2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0b10  # player only
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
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
	# Tile in art pixels, then scale up, so each spike is drawn whole at 2x.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(ART_SCALE, ART_SCALE))
	var w := width / ART_SCALE
	draw_texture_rect(TEXTURE, Rect2(-w / 2.0, -17.0, w, 17.0), true)
	draw_set_transform(Vector2.ZERO)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		var level := owner as Level
		if level:
			level.restart()
		else:
			get_tree().reload_current_scene.call_deferred()
