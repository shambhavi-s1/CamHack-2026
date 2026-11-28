@tool
class_name Gate
extends Block
## A block linked to a pressure plate.
## Default: a wall that disappears while the plate is pressed.
## With `solid_when_pressed` on: a platform that only exists while pressed.

@export var plate: PressurePlate
@export var solid_when_pressed := false


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if plate:
		plate.changed.connect(_on_plate_changed)
	_on_plate_changed(false)


func _on_plate_changed(pressed: bool) -> void:
	set_solid(pressed == solid_when_pressed)
