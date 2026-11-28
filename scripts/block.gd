@tool
class_name Block
extends StaticBody2D
## A solid rectangle. Set `size` in the inspector; the collision shape and
## visual are built to match (and update live in the editor).

@export var size := Vector2(128, 32):
	set(v):
		size = v
		_refresh()
@export var color := Color("4a4a5a"):
	set(v):
		color = v
		_refresh()
## When on, the block takes the selected college's ground colour at runtime.
@export var use_college_colour := true

var _shape: CollisionShape2D
var _rect: ColorRect


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	# Built in code, with no owner, so they're never saved into level files.
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_rect = ColorRect.new()
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	if use_college_colour and not Engine.is_editor_hint():
		color = GameState.college()["ground"]
	_refresh()


func _refresh() -> void:
	if _shape == null:
		return
	(_shape.shape as RectangleShape2D).size = size
	_rect.size = size
	_rect.position = -size / 2.0
	_rect.color = color


func set_solid(solid: bool) -> void:
	_shape.set_deferred("disabled", not solid)
	_rect.modulate.a = 1.0 if solid else 0.15
