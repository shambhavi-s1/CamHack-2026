@tool
class_name Block
extends StaticBody2D
## A solid rectangle of brick. Set `size` in the inspector; the collision shape
## and visual are built to match (and update live in the editor).
## The brick tile (res://art/brick.png) is near-white, so `color` tints it:
## plain blocks are stone grey, button-controlled ones take their colour.

const BRICK := preload("res://art/brick.png")
const BRICK_SCALE := 2.0  # 16px tile drawn at 2x, like the other pixel art

@export var size := Vector2(128, 32):
	set(v):
		size = v
		_refresh()
@export var color := Color("6c6c7a"):  # stone grey
	set(v):
		color = v
		_refresh()

## Echo-only: drawn translucent and not solid. Use these on the echo's side so
## it has something to stand on without giving the player a new route.
@export var echo_only := false:
	set(v):
		echo_only = v
		_refresh()

var _shape: CollisionShape2D
var _rect: TextureRect


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	# Built in code, with no owner, so they're never saved into level files.
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_rect = TextureRect.new()
	_rect.texture = BRICK
	_rect.stretch_mode = TextureRect.STRETCH_TILE
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rect.scale = Vector2(BRICK_SCALE, BRICK_SCALE)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	if echo_only:
		collision_layer = 0
		_shape.disabled = true
	_refresh()


func _refresh() -> void:
	if _shape == null:
		return
	(_shape.shape as RectangleShape2D).size = size
	# Tiled in art pixels, then scaled up, so bricks are whole and crisp.
	_rect.size = size / BRICK_SCALE
	_rect.position = -size / 2.0
	_rect.self_modulate = color
	_rect.modulate.a = 0.35 if echo_only else 1.0


func set_solid(solid: bool) -> void:
	_shape.set_deferred("disabled", not solid)
	_rect.modulate.a = 1.0 if solid else 0.15
