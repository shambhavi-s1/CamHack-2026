class_name PressurePlate
extends Trigger
## Pressed while the player or echo stands on it. Gates listen to `changed`.
## Give a plate and the blocks it controls the same `colour` so players can
## tell which pad does what.

signal changed(pressed: bool)

## Colour of the pad. Leave transparent to colour by who can press it.
## Level sets this to match the blocks the pad controls.
@export var colour := Color(0, 0, 0, 0):
	set(v):
		colour = v
		if is_node_ready():
			_update_visual()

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
	var base := colour if colour.a > 0.0 else who_colour()
	visual.color = base.darkened(0.0 if pressed else 0.45)
	visual.scale.y = 0.5 if pressed else 1.0
