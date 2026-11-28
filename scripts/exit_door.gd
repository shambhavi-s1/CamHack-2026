class_name ExitDoor
extends Trigger
## The level is complete when EVERY ExitDoor is occupied at the same moment.
## Cyan doors need the player, grey doors need the echo (matching their hair).

const PLAYER_DOOR := Color("5fd4f5")
const ECHO_DOOR := Color("a6a6ae")

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	add_to_group("exit")


func _physics_process(_delta: float) -> void:
	var base := ECHO_DOOR if activated_by == Who.ECHO_ONLY else PLAYER_DOOR
	visual.color = base.darkened(0.0 if is_occupied() else 0.5)
