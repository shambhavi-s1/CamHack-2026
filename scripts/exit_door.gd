class_name ExitDoor
extends Trigger
## The level is complete when EVERY ExitDoor is occupied at the same moment.
## Gold doors need the player, cyan doors need the echo.

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	add_to_group("exit")


func _physics_process(_delta: float) -> void:
	visual.color = who_colour().darkened(0.0 if is_occupied() else 0.5)
