class_name EchoSign
extends Node2D
## A sign floating in the air, in the same style as ControlsSign (a white
## rounded outline), with a little looping animation: the player walks and
## jumps back and forth, and the ghost copies every move a moment later.
## Purely decorative: no collision, drawn behind the player.

const SIZE := Vector2(380, 150)
const LINE := Color(1, 1, 1, 0.9)
const ART := 2.0  # sprite scale inside the sign
const GROUND_Y := 48.0  # from the sign's centre
const RANGE := 120.0  # how far left/right of centre the player walks
const DELAY := 0.9  # the ghost's lag, in seconds
const GHOST_TINT := Color(1, 1, 1, 0.65)
## One loop: rest, walk right (jumping halfway), rest, walk left (jumping halfway).
const REST := 0.5
const WALK := 1.6
const JUMP_TIME := 0.55
const JUMP_HEIGHT := 34.0
const PERIOD := (REST + WALK) * 2.0

var _t := 0.0


func _ready() -> void:
	z_index = -1


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var origin := Vector2(0, sin(_t * 1.6) * 4.0)
	var box := StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = LINE
	box.set_border_width_all(2)
	box.set_corner_radius_all(14)
	draw_style_box(box, Rect2(origin - SIZE / 2.0, SIZE))
	# A faint floor line for them to walk on.
	var floor_y := origin.y + GROUND_Y
	draw_line(Vector2(-SIZE.x / 2.0 + 24, floor_y), Vector2(SIZE.x / 2.0 - 24, floor_y), Color(LINE, 0.35), 2.0)
	# Ghost first (behind), following the player's path DELAY seconds late.
	_draw_character(_state(_t - DELAY), CharacterSprites.GHOST_ROW, GHOST_TINT, origin)
	_draw_character(_state(_t), CharacterSprites.PLAYER_ROW, Color.WHITE, origin)


## Where the character is at time t: x offset, height off the floor, facing, anim, frame.
func _state(t: float) -> Dictionary:
	t = fposmod(t, PERIOD)
	var s := {"x": -RANGE, "h": 0.0, "facing": 1, "anim": "idle", "frame": 0}
	var walk_t := -1.0
	if t < REST:
		s["x"] = -RANGE
	elif t < REST + WALK:
		walk_t = t - REST
		s["x"] = lerpf(-RANGE, RANGE, walk_t / WALK)
	elif t < REST * 2.0 + WALK:
		s["x"] = RANGE
		s["facing"] = -1
	else:
		walk_t = t - REST * 2.0 - WALK
		s["x"] = lerpf(RANGE, -RANGE, walk_t / WALK)
		s["facing"] = -1
	if walk_t >= 0.0:
		s["anim"] = "walk"
		s["frame"] = int(walk_t * 10.0) % 3
		var jump_start := (WALK - JUMP_TIME) / 2.0
		var j := (walk_t - jump_start) / JUMP_TIME
		if j >= 0.0 and j <= 1.0:
			s["h"] = sin(j * PI) * JUMP_HEIGHT
			s["anim"] = "jump"
			s["frame"] = mini(int(j * 4.0), 3)
	elif t >= REST + WALK:
		s["facing"] = -1
	return s


func _draw_character(s: Dictionary, row: int, tint: Color, origin: Vector2) -> void:
	var spec: Dictionary = CharacterSprites.ANIMS[s["anim"]]
	var cell: Vector2i = spec["cells"][s["frame"] % spec["cells"].size()]
	var anchor: Vector2 = spec["anchor"]
	var cs := float(CharacterSprites.CELL)
	var feet := origin + Vector2(s["x"], GROUND_Y - s["h"])
	draw_set_transform(feet, 0.0, Vector2(s["facing"] * ART, ART))
	draw_texture_rect_region(CharacterSprites.SHEET, Rect2(-anchor, Vector2(cs, cs)),
			Rect2(cell.x * cs, (row + cell.y) * cs, cs, cs), tint)
	draw_set_transform(Vector2.ZERO)
