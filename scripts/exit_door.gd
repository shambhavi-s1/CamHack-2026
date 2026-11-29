class_name ExitDoor
extends Trigger
## The level is complete when EVERY ExitDoor is occupied at the same moment.
## Gothic wooden doors: cyan trim needs the player, grey trim needs the echo
## (matching their hair). Pixel art in res://art/, drawn at 2x (48x80).

const PLAYER_DOOR := preload("res://art/door_player.png")
const ECHO_DOOR := preload("res://art/door_echo.png")

## For a door hanging from a ceiling (for a gravity-flipped player).
@export var upside_down := false
## Optional art in place of the wooden door, fitted to the door's 80px height.
@export var door_texture: Texture2D

@onready var visual: Sprite2D = $Visual


func _ready() -> void:
	add_to_group("exit")
	visual.texture = ECHO_DOOR if activated_by == Who.ECHO_ONLY else PLAYER_DOOR
	if door_texture:
		var used := door_texture.get_image().get_used_rect()  # trim empty edges
		visual.texture = door_texture
		visual.region_enabled = true
		visual.region_rect = Rect2(used)
		var s := 80.0 / used.size.y
		visual.scale = Vector2(s, s)
	visual.flip_v = upside_down


func _physics_process(_delta: float) -> void:
	# Dim until someone's in it, then lit.
	visual.modulate = Color.WHITE if is_occupied() else Color(0.62, 0.62, 0.7)
