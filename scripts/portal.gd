class_name Portal
extends Trigger
## One-way portal. The player disappears and comes out at `exit` after
## `transit_time` seconds. Use a Marker2D as the exit.

@export var exit: Node2D
@export var transit_time := 1.0


func _ready() -> void:
	activated_by = Who.PLAYER_ONLY  # echoes replay portal trips; they don't take them
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Player and exit:
		(body as Player).enter_portal(exit.global_position, transit_time)
