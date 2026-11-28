@tool
class_name Shimmer
extends Block
## A shimmering barrier: solid to the player, but the echo (a ghost) passes
## through. Drawn as faint rippling light.

const LINE_COLOUR := Color(0.82, 0.78, 1.0)

var _t := 0.0


func _ready() -> void:
	super()
	_rect.visible = false  # all drawing is done in _draw


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var half := size / 2.0
	draw_rect(Rect2(-half, size), Color(LINE_COLOUR, 0.07 + 0.03 * sin(_t * 2.0)))
	# Rippling vertical strands.
	for i in 5:
		var base_x := -half.x + (i + 0.5) * size.x / 5.0
		var pts := PackedVector2Array()
		var y := -half.y
		while y <= half.y:
			pts.append(Vector2(base_x + sin(y * 0.06 + _t * 3.0 + i * 1.7) * 3.0, y))
			y += 6.0
		draw_polyline(pts, Color(LINE_COLOUR, 0.25 + 0.15 * sin(_t * 4.0 + i)), 1.5)
	# Twinkling sparkles.
	for i in 10:
		var phase := fposmod(_t * 0.7 + i * 0.37, 1.0)
		var p := Vector2(
			-half.x + fposmod(i * 37.0, size.x),
			half.y - phase * size.y)
		var a := sin(phase * PI) * 0.8
		draw_rect(Rect2(p - Vector2(1.5, 1.5), Vector2(3, 3)), Color(1, 1, 1, a))
