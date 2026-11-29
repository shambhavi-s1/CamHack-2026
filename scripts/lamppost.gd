@tool
class_name Lamppost
extends Node2D
## A decorative double lamppost (res://art/lamppost.png) with a soft, slightly
## flickering glow around each lamp. No collision: the player walks in front
## of it. The node's position is the base of the post, so put it on the ground.

const TEXTURE := preload("res://art/lamppost.png")
const ART_SCALE := 3.0
const BASE := Vector2(31, 50)  # bottom-centre of the post in the art
const LAMPS := [Vector2(18, 23), Vector2(45, 23)]  # lamp glass centres in the art
const GLOW_COLOUR := Color(1.0, 0.78, 0.4)

var _t := 0.0
var _glow: Texture2D


func _ready() -> void:
	z_index = 0  # behind the player (z 1)
	var sprite := Sprite2D.new()
	sprite.texture = TEXTURE
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2(ART_SCALE, ART_SCALE)
	sprite.position = -BASE * ART_SCALE
	add_child(sprite)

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


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	# Drawn just behind the post sprite (a child, so it draws after this).
	# A slow, gentle breathing rather than a flicker.
	var flicker := 0.95 + 0.03 * sin(_t * 1.3) + 0.02 * sin(_t * 0.7 + 1.0)
	for i in LAMPS.size():
		var at: Vector2 = (LAMPS[i] - BASE) * ART_SCALE
		var f := flicker + 0.01 * sin(_t * 1.1 + i * 2.0)
		_draw_glow(at, 150.0 * f, Color(GLOW_COLOUR, 0.35 * f))
		_draw_glow(at, 46.0 * f, Color(GLOW_COLOUR, 0.6 * f))
	# A faint pool of light on the ground.
	_draw_glow(Vector2(0, -6), 120.0, Color(GLOW_COLOUR, 0.12 * flicker), Vector2(1.0, 0.25))


func _draw_glow(at: Vector2, radius: float, colour: Color, squash := Vector2.ONE) -> void:
	var s := Vector2(radius, radius) * 2.0 * squash
	draw_texture_rect(_glow, Rect2(at - s / 2.0, s), false, colour)
