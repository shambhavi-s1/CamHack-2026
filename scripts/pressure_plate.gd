class_name PressurePlate
extends Trigger
## Pressed while the player or echo stands on it. Gates listen to `changed`.

signal changed(pressed: bool)

var pressed := false

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	_update_visual()


func _physics_process(_delta: float) -> void:
	var now := is_occupied()
	if now != pressed:
		pressed = now
		changed.emit(pressed)
		_update_visual()


func _update_visual() -> void:
	visual.color = who_colour().darkened(0.0 if pressed else 0.45)
	visual.scale.y = 0.5 if pressed else 1.0
