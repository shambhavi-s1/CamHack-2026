class_name StormSky
extends Control
## Stormy night sky drawn behind levels and the intro: the title slide's navy
## (solid), a pixelated full moon, sparse drifting storm clouds,
## and a lightning bolt whenever Weather strikes. Screen space, full-rect.
##
## A level's own background image (Level.background_texture) is drawn on top
## of this, so uploaded backgrounds replace it.

## Navy at the top of the sky gradient.
const BACKGROUND := Color("1b1c4a")
## Sky gradient stops, top (0) to bottom (1): navy, purple, then pink.
const GRADIENT := [
	[0.0, BACKGROUND],
	[0.45, Color("3d2a6b")],
	[0.75, Color("7a3f86")],
	[1.0, Color("c46a9a")],
]
const MOON_POS := Vector2(1010, 120)
const MOON_RADIUS := 34.0
const PIXEL := 3.0  # moon and cloud pixel size
const CLOUD_COUNT := 6

var _clouds: Array[Dictionary] = []
var _bolt: PackedVector2Array
var _bolt_time := 0.0
var _flash := 0.0  # 0..1, brightens the clouds just after a strike


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in CLOUD_COUNT:
		_clouds.append(_make_cloud(rng, rng.randf_range(0, 1400)))
	if not Engine.is_editor_hint():
		Weather.lightning_struck.connect(_on_lightning)


## The screen size. (Not `size`: as a child of a CanvasLayer this Control's own
## size can stay 0, which left the background undrawn and the grey clear colour showing.)
func _screen() -> Vector2:
	return get_viewport_rect().size


func _process(delta: float) -> void:
	for c in _clouds:
		c["x"] -= c["speed"] * delta
		if c["x"] < -c["width"] - 40.0:
			c["x"] = _screen().x + 40.0
	_bolt_time = maxf(_bolt_time - delta, 0.0)
	_flash = maxf(_flash - delta * 2.5, 0.0)
	queue_redraw()


func _draw() -> void:
	_draw_gradient()
	_draw_moon()
	for c in _clouds:
		_draw_cloud(c)
	if _bolt_time > 0.0:
		var a := clampf(_bolt_time / 0.18, 0.0, 1.0)
		draw_polyline(_bolt, Color(0.7, 0.75, 1.0, 0.35 * a), 7.0)
		draw_polyline(_bolt, Color(1, 1, 1, a), 2.5)


## Navy at the top, through purple, to a dusky pink at the horizon.
func _draw_gradient() -> void:
	var s := _screen()
	for i in GRADIENT.size() - 1:
		var y0: float = GRADIENT[i][0] * s.y
		var y1: float = GRADIENT[i + 1][0] * s.y
		var c0: Color = GRADIENT[i][1]
		var c1: Color = GRADIENT[i + 1][1]
		draw_polygon(
			PackedVector2Array([Vector2(0, y0), Vector2(s.x, y0), Vector2(s.x, y1), Vector2(0, y1)]),
			PackedColorArray([c0, c0, c1, c1]))


func _draw_moon() -> void:
	# Soft glow, then a pixelated disc with a few darker "seas".
	for i in 4:
		draw_circle(MOON_POS, MOON_RADIUS * (1.6 + i * 0.55), Color(0.85, 0.85, 1.0, 0.035))
	var seas := [Vector2(-10, -6), Vector2(8, 10), Vector2(12, -12), Vector2(-4, 14)]
	var r := MOON_RADIUS
	var y := -r
	while y <= r:
		var x := -r
		while x <= r:
			var p := Vector2(x, y) + Vector2(PIXEL, PIXEL) * 0.5
			if p.length() <= r:
				var c := Color("f2efe0")
				for s: Vector2 in seas:
					if p.distance_to(s) < 7.0:
						c = Color("d9d4c2")
				if p.length() > r - PIXEL:
					c = c.darkened(0.12)  # rim
				draw_rect(Rect2(MOON_POS + Vector2(x, y), Vector2(PIXEL, PIXEL)), c)
			x += PIXEL
		y += PIXEL


func _make_cloud(rng: RandomNumberGenerator, x: float) -> Dictionary:
	var puffs: Array[Rect2] = []
	var width := rng.randf_range(140, 300)
	var height := rng.randf_range(26, 48)
	for i in rng.randi_range(4, 7):
		var w := rng.randf_range(width * 0.25, width * 0.5)
		var h := rng.randf_range(height * 0.5, height)
		puffs.append(Rect2(rng.randf_range(0, width - w), height - h, w, h))
	return {
		"x": x, "y": rng.randf_range(20, 300), "width": width, "puffs": puffs,
		"speed": rng.randf_range(6, 16), "alpha": rng.randf_range(0.45, 0.75),
	}


func _draw_cloud(c: Dictionary) -> void:
	var base := Color(0.1, 0.1, 0.2, c["alpha"]).lerp(Color(0.6, 0.6, 0.8, c["alpha"]), _flash * 0.6)
	var top := Color(0.22, 0.2, 0.36, c["alpha"]).lerp(Color(0.85, 0.85, 1.0, c["alpha"]), _flash * 0.6)
	for p: Rect2 in c["puffs"]:
		var r := Rect2(Vector2(c["x"], c["y"]) + p.position, p.size)
		r.position = (r.position / PIXEL).floor() * PIXEL  # keep it on the pixel grid
		r.size = (r.size / PIXEL).floor() * PIXEL
		draw_rect(r, base)
		draw_rect(Rect2(r.position, Vector2(r.size.x, PIXEL)), top)  # moonlit top edge


func _on_lightning(strong: bool) -> void:
	_flash = 1.0
	_bolt_time = 0.22 if strong else 0.18
	# A jagged bolt from the top of the sky with one side fork.
	var x := randf_range(_screen().x * 0.15, _screen().x * 0.85)
	var y := 0.0
	_bolt = PackedVector2Array([Vector2(x, y)])
	var end := randf_range(_screen().y * 0.35, _screen().y * 0.6)
	while y < end:
		y += randf_range(18, 40)
		x += randf_range(-28, 28)
		_bolt.append(Vector2(x, y))
