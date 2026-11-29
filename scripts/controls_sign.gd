class_name ControlsSign
extends Node2D
## A small sign floating in the air that shows the controls as keyboard keys:
## W A S D, "or", and the arrow keys, inside a white rounded outline. It bobs
## gently. Purely decorative: no collision, drawn behind the player.

const FONT := preload("res://fonts/Cinzel.ttf")
const KEY := 40.0  # keycap size
const GAP := 6.0
const PAD := Vector2(26, 22)
const OR_WIDTH := 56.0
const LINE := Color(1, 1, 1, 0.9)
const KEY_FILL := Color(1, 1, 1, 0.08)

var _t := 0.0


func _ready() -> void:
	z_index = -1


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var cluster := Vector2(KEY * 3.0 + GAP * 2.0, KEY * 2.0 + GAP)
	var size := Vector2(cluster.x * 2.0 + OR_WIDTH, cluster.y) + PAD * 2.0
	var origin := -size / 2.0 + Vector2(0, sin(_t * 1.6) * 4.0)

	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0)
	box.draw_center = false
	box.border_color = LINE
	box.set_border_width_all(2)
	box.set_corner_radius_all(14)
	draw_style_box(box, Rect2(origin, size))

	var left := origin + PAD
	_cluster(left, ["W", "A", "S", "D"])
	var or_pos := left + Vector2(cluster.x, cluster.y / 2.0)
	var or_w := FONT.get_string_size("or", HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string(FONT, or_pos + Vector2((OR_WIDTH - or_w) / 2.0, 7), "or",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LINE)
	_cluster(left + Vector2(cluster.x + OR_WIDTH, 0), [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT])


## One up key on top, three keys below (the WASD / arrow-key shape).
func _cluster(at: Vector2, labels: Array) -> void:
	var spots := [
		Vector2(KEY + GAP, 0), Vector2(0, KEY + GAP),
		Vector2(KEY + GAP, KEY + GAP), Vector2((KEY + GAP) * 2.0, KEY + GAP),
	]
	for i in 4:
		_key(Rect2(at + spots[i], Vector2(KEY, KEY)), labels[i])


func _key(r: Rect2, label: Variant) -> void:
	var cap := StyleBoxFlat.new()
	cap.bg_color = KEY_FILL
	cap.border_color = LINE
	cap.set_border_width_all(2)
	cap.set_corner_radius_all(7)
	cap.border_width_bottom = 4  # a little depth, like a real key
	draw_style_box(cap, r)
	var c := r.get_center() - Vector2(0, 1)
	if label is String:
		var w := FONT.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string(FONT, c + Vector2(-w / 2.0, 7), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LINE)
	else:
		# Arrow: a small filled triangle pointing `label`'s way.
		var d: Vector2 = label
		var side := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([c + d * 8.0, c - d * 6.0 + side * 8.0, c - d * 6.0 - side * 8.0]), LINE)
