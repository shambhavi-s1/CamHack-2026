class_name PressurePlate
extends Trigger
## Pressed while the player or echo stands on it. Gates listen to `changed`.
## Give a plate and the blocks it controls the same `colour` so players can
## tell which pad does what. Drawn as a wooden plank (last row of
## Other Tiles2.png) tinted with that colour.

const PLANKS := preload("res://art/Other Tiles2.png")
const PLANK_REGION := Rect2(32, 214, 32, 6)
const PLANK_SCALE := 2.0
const TINT_SHADER := preload("res://scripts/tint.gdshader")

signal changed(pressed: bool)

## Colour of the pad. Leave transparent to colour by who can press it.
## Level sets this to match the blocks the pad controls.
@export var colour := Color(0, 0, 0, 0):
	set(v):
		colour = v
		if is_node_ready():
			_update_visual()

var pressed := false
var _plank: Sprite2D

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	# The plank sits on the bottom edge of the (now invisible) Visual rect,
	# which squashes down when pressed.
	_plank = Sprite2D.new()
	_plank.texture = PLANKS
	_plank.region_enabled = true
	_plank.region_rect = PLANK_REGION
	_plank.centered = false
	_plank.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_plank.scale = Vector2(visual.size.x / PLANK_REGION.size.x, PLANK_SCALE)
	_plank.position = Vector2(0, visual.size.y - PLANK_REGION.size.y * PLANK_SCALE)
	_plank.material = ShaderMaterial.new()
	(_plank.material as ShaderMaterial).shader = TINT_SHADER
	visual.add_child(_plank)
	_update_visual()


func _physics_process(_delta: float) -> void:
	var now := is_occupied()
	if now != pressed:
		pressed = now
		changed.emit(pressed)
		_update_visual()


func _update_visual() -> void:
	var base := colour if colour.a > 0.0 else who_colour()
	visual.color = Color(0, 0, 0, 0)
	var mat := _plank.material as ShaderMaterial
	mat.set_shader_parameter("tint", base.lightened(0.15) if pressed else base)
	mat.set_shader_parameter("amount", 0.85)
	mat.set_shader_parameter("brightness", 1.0)
	visual.scale.y = 0.6 if pressed else 1.0
