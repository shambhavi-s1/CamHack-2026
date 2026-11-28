class_name Trigger
extends Area2D
## Base for anything the player and/or echo can touch: plates, doors,
## pickups, portals. Detects the player (layer 2) and echo (layer 3).

enum Who { ANYONE, PLAYER_ONLY, ECHO_ONLY }

@export var activated_by: Who = Who.ANYONE


func _init() -> void:
	collision_layer = 0
	collision_mask = 0b110  # player + echo


func accepts(node: Node) -> bool:
	var is_player := node is Player
	var is_echo := node.is_in_group("echo")
	match activated_by:
		Who.PLAYER_ONLY:
			return is_player
		Who.ECHO_ONLY:
			return is_echo
		_:
			return is_player or is_echo


func is_occupied() -> bool:
	for b in get_overlapping_bodies():
		if accepts(b):
			return true
	for a in get_overlapping_areas():
		if accepts(a):
			return true
	return false


## Colour hint for who can use this trigger.
func who_colour() -> Color:
	match activated_by:
		Who.PLAYER_ONLY:
			return Color("f2b134")
		Who.ECHO_ONLY:
			return Color("5fd4f5")
		_:
			return Color("e8e8e8")
