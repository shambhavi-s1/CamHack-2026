@tool
class_name Torch
extends Node2D
## An animated, decorative torch (res://art/Torch.png) with a soft warm glow,
## for the stone levels. No collision; drawn behind the player.
##
## Upright (row 3 of the sheet): the node's position is the bottom of the
## handle, so put it where it's fixed to the wall. Wall-mounted (row 4): leans
## out from a wall; the node is the bottom of the handle, against the wall.
## `flip` makes it lean left instead of right (for a wall on its right).

const SHEET := preload("res://art/Torch.png")
const CELL := 32.0
const FRAMES := 6
const FRAME_TIME := 0.11
const ART_SCALE := 2.0
const ROW_UPRIGHT := 2
const ROW_WALL := 3
const GLOW_COLOUR := Color(1.0, 0.62, 0.25)

@export var wall_mounted := false:
	set(v):
		wall_mounted = v
		queue_redraw()
@export var flip := false:
	set(v):
		flip = v
		queue_redraw()

var _t := 0.0
var _glow: Texture2D
var _sprite: Sprite2D


func _ready() -> void:
	z_index = -1
	_t = randf() * 10.0  # so torches don't all flicker in step
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	grad.add_point(0.35, Color(1, 1, 1, 0.35))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	_glow = tex
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat  # the glow drawn in _draw is additive; the sprite isn't

	_sprite = Sprite2D.new()
	_sprite.texture = SHEET
	_sprite.region_enabled = true
	_sprite.centered = false
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)


func _process(delta: float) -> void:
	_t += delta
	var row := ROW_WALL if wall_mounted else ROW_UPRIGHT
	var frame := int(_t / FRAME_TIME) % FRAMES
	_sprite.region_rect = Rect2(frame * CELL, row * CELL, CELL, CELL)
	_sprite.flip_h = flip
	_sprite.scale = Vector2(ART_SCALE, ART_SCALE)
	# Wall torches have their handle at the cell's left edge; upright ones in the middle.
	var x := 0.0 if wall_mounted else -CELL / 2.0
	if wall_mounted and flip:
		x = -CELL
	_sprite.position = Vector2(x, -CELL) * ART_SCALE
	queue_redraw()


func _draw() -> void:
	var flame := Vector2(8, -24) if wall_mounted else Vector2(0, -24)
	if wall_mounted and flip:
		flame.x = -flame.x
	flame *= ART_SCALE
	var f := 0.93 + 0.04 * sin(_t * 2.1) + 0.03 * sin(_t * 5.3)
	_draw_glow(flame, 110.0 * f, Color(GLOW_COLOUR, 0.3 * f))
	_draw_glow(flame, 36.0 * f, Color(GLOW_COLOUR, 0.55 * f))


func _draw_glow(at: Vector2, radius: float, colour: Color) -> void:
	var s := Vector2(radius, radius) * 2.0
	draw_texture_rect(_glow, Rect2(at - s / 2.0, s), false, colour)
