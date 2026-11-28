@tool
class_name Gate
extends Block
## A wall that opens while its pressure plate is pressed.

@export var plate: PressurePlate
## Turn on for a gate that's open by default and closes when the plate is pressed.
@export var inverted := false


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if plate:
		plate.changed.connect(_on_plate_changed)
	_on_plate_changed(false)


func _on_plate_changed(pressed: bool) -> void:
	set_solid(not (pressed != inverted))
