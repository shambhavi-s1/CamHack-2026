class_name ExitDoor
extends Trigger
## The level is complete when EVERY ExitDoor is occupied at the same moment.
## Gothic wooden doors: cyan trim needs the player, grey trim needs the echo
## (matching their hair). Pixel art in res://art/, drawn at 2x (48x80).

const PLAYER_DOOR := preload("res://art/door_player.png")
const ECHO_DOOR := preload("res://art/door_echo.png")

## For a door hanging from a ceiling (for a gravity-flipped player).
@export var upside_down := false

@onready var visual: Sprite2D = $Visual


func _ready() -> void:
	add_to_group("exit")
	visual.texture = ECHO_DOOR if activated_by == Who.ECHO_ONLY else PLAYER_DOOR
	visual.flip_v = upside_down


func _physics_process(_delta: float) -> void:
	# Dim until someone's in it, then lit.
	visual.modulate = Color.WHITE if is_occupied() else Color(0.62, 0.62, 0.7)
