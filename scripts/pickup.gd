class_name Pickup
extends Trigger
## One-shot collectible: changes the echo, or is a memory piece for the story.

enum Effect { ADD_DELAY, SET_DELAY, TOGGLE_MIRROR, SET_OFFSET, MEMORY_PIECE }

@export var effect: Effect = Effect.ADD_DELAY
## Seconds for ADD_DELAY / SET_DELAY.
@export var value := 1.0
## Used by SET_OFFSET.
@export var offset := Vector2.ZERO
## Key into GameState.PIECES, used by MEMORY_PIECE.
@export var piece_id := ""

@onready var visual: ColorRect = $Visual
@onready var label: Label = $Label


func _ready() -> void:
	if effect == Effect.MEMORY_PIECE and GameState.pieces.has(piece_id):
		queue_free()  # already found on an earlier attempt
		return
	body_entered.connect(_on_touched)
	area_entered.connect(_on_touched)
	match effect:
		Effect.ADD_DELAY:
			label.text = "%+.1fs" % value
			visual.color = Color("5fd4f5")
		Effect.SET_DELAY:
			label.text = "%.1fs" % value
			visual.color = Color("5fd4f5")
		Effect.TOGGLE_MIRROR:
			label.text = "MIRROR"
			visual.color = Color("b98cf2")
		Effect.SET_OFFSET:
			label.text = "OFFSET"
			visual.color = Color("8cf2a0")
		Effect.MEMORY_PIECE:
			label.text = "?"
			visual.color = Color("f28cb9")
	# The outline shows who can collect it.
	label.add_theme_color_override("font_outline_color", who_colour().darkened(0.6))


func _on_touched(node: Node) -> void:
	if not accepts(node):
		return
	var echo := get_tree().get_first_node_in_group("echo_root") as Echo
	match effect:
		Effect.ADD_DELAY:
			echo.delay += value
		Effect.SET_DELAY:
			echo.delay = value
		Effect.TOGGLE_MIRROR:
			echo.mirror = not echo.mirror
		Effect.SET_OFFSET:
			echo.offset = offset
		Effect.MEMORY_PIECE:
			GameState.collect_piece(piece_id)
	set_deferred("monitoring", false)
	queue_free()
