@tool
class_name Block
extends StaticBody2D
## A solid rectangle. Set `size` in the inspector; the collision shape and
## art are built to match (and update live in the editor).
##
## How it's drawn depends on `look`:
##   AUTO   wide blocks are grassy ground (the green block from Floor Tiles1.png,
##          nine-sliced with rounded ends); tall blocks (walls) are pine trees
##          from Pine Trees.png, all one size (TREE_SIZE, base on the block's
##          bottom), and only the trunk is solid.
##   STONE  square stone bricks coloured `color` (the original look;
##          Level.stone_blocks uses it everywhere).
##   ROCKS  a pile of rocks from Decor.png (sits on the block's bottom edge),
##          with a hitbox the shape of the pile.
##   PUNT   a punt from punt2.png that floats on water (top = the block's top).
## A block with a `color` other than the default (button-controlled ones) is
## tinted that colour so it matches its pad; coloured walls also pick the pine
## tree variant nearest that colour.

enum Look { AUTO, STONE, ROCKS, PUNT }

const GROUND := preload("res://art/Floor Tiles1.png")
const GROUND_REGION := Rect2(1, 0, 94, 94)  # the green block, first row
const GROUND_MARGIN := [6, 10, 6, 6]  # left, top, right, bottom: corners/grass
const BRICK := preload("res://art/brick.png")
const BRICK_SCALE := 2.0
const ROCKS := preload("res://art/Decor.png")
const ROCKS_REGION := Rect2(4, 280, 88, 40)  # the big rock pile
## Outline of the pile, from the middle of its bottom edge.
const ROCKS_HULL := [Vector2(-44, 0), Vector2(-42, -9), Vector2(-21, -26), Vector2(0, -40),
	Vector2(14, -39), Vector2(32, -22), Vector2(43, -7), Vector2(43, 0)]
const PUNT := preload("res://art/punt2.png")
const PUNT_REGION := Rect2(7, 42, 44, 6)
const TREES := {
	"green": preload("res://art/pine_green.png"),
	"red": preload("res://art/pine_red.png"),
	"orange": preload("res://art/pine_orange.png"),
	"snow": preload("res://art/pine_snow.png"),
}
const TREE_HEIGHT := 192.0
## On-screen height of every tree. A wall taller than this is only solid up
## to the top of its tree; a shorter one has its tree carry on above it.
const TREE_SIZE := 476.0
const TREE_TRUNK := 11.0  # trunk width in the art; only this part is solid
const TREE_TRUNK_X := 46.5  # trunk centre in the art
const TINT_SHADER := preload("res://scripts/tint.gdshader")
## The untinted colour. Blocks left at this are drawn in their natural colours.
const DEFAULT_COLOR := Color("6c6c7a")

@export var size := Vector2(128, 32):
	set(v):
		size = v
		_refresh()
@export var color := DEFAULT_COLOR:
	set(v):
		color = v
		_refresh()
@export var look := Look.AUTO:
	set(v):
		look = v
		_refresh()

## Echo-only: drawn translucent and not solid. Use these on the echo's side so
## it has something to stand on without giving the player a new route.
@export var echo_only := false:
	set(v):
		echo_only = v
		_refresh()
## Opacity while a gate is open (not solid). Raise it to keep a block easy to see.
@export_range(0.0, 1.0) var hidden_alpha := 0.15:
	set(v):
		hidden_alpha = v
		_refresh()

# Set by Level from the layout around the block (not saved).
## Square end instead of a rounded one (where the ground meets water).
var square_left := false:
	set(v):
		square_left = v
		_refresh()
var square_right := false:
	set(v):
		square_right = v
		_refresh()
## Extra ground drawn below the block / past its ends, so nothing shows
## under the bottom of the level or past its sides.
var extend_down := 0.0:
	set(v):
		extend_down = v
		_refresh()
var extend_left := 0.0:
	set(v):
		extend_left = v
		_refresh()
var extend_right := 0.0:
	set(v):
		extend_right = v
		_refresh()
## Draw a wall's tree upside down, hanging from the ceiling.
var hang := false:
	set(v):
		hang = v
		_refresh()
## No art at all (walls just outside the level).
var hide_art := false:
	set(v):
		hide_art = v
		_refresh()

var _shape: CollisionShape2D
var _art: Node2D
var _solid := true  # false while a gate is open: drawn see-through


## Walls (much taller than wide) are drawn as trees.
func is_tall() -> bool:
	return size.y > size.x * 1.5


## Grassy ground: wide AUTO blocks.
func is_ground() -> bool:
	return look == Look.AUTO and not is_tall()


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0
	# Built in code, with no owner, so they're never saved into level files.
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_art = Node2D.new()
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_art.material = ShaderMaterial.new()
	(_art.material as ShaderMaterial).shader = TINT_SHADER
	_art.draw.connect(_draw_art)
	add_child(_art)
	if echo_only:
		collision_layer = 0
		_shape.disabled = true
	_refresh()


func _refresh() -> void:
	if _shape == null:
		return
	_shape.position = Vector2.ZERO
	if look == Look.ROCKS:
		var hull := ConvexPolygonShape2D.new()
		var pts := PackedVector2Array()
		for p: Vector2 in ROCKS_HULL:
			pts.append(p + Vector2(0, size.y / 2.0))
		hull.points = pts
		_shape.shape = hull
	else:
		var rect := _shape.shape as RectangleShape2D
		if rect == null:
			rect = RectangleShape2D.new()
			_shape.shape = rect
		if look == Look.AUTO and is_tall():
			# Only the trunk is solid (up to the tree's top); the branches are just art.
			var h := minf(size.y, TREE_SIZE)
			rect.size = Vector2(TREE_TRUNK * _tree_scale(), h)
			_shape.position.y = (size.y - h) / 2.0 * (-1.0 if hang else 1.0)
		else:
			rect.size = size
	var tinted := not color.is_equal_approx(DEFAULT_COLOR)
	var mat := _art.material as ShaderMaterial
	mat.set_shader_parameter("tint", color)
	var amount := 0.6
	if look == Look.AUTO and is_tall():
		amount = 0.35 if _tree_name() == "snow" else 0.15  # already the right colour
	elif look == Look.STONE:
		amount = 0.0  # the near-white bricks are simply multiplied by the colour
	mat.set_shader_parameter("amount", amount if tinted else 0.0)
	_art.self_modulate = color if look == Look.STONE else Color.WHITE
	# Punts and lifts float over pit water (z 2).
	_art.z_index = 3 if look == Look.PUNT or self is Elevator else 0
	_art.modulate.a = _alpha()
	_art.queue_redraw()


func set_solid(solid: bool) -> void:
	_solid = solid
	_shape.set_deferred("disabled", not solid)
	_art.modulate.a = _alpha()


func _alpha() -> float:
	if not _solid:
		return hidden_alpha
	return 0.35 if echo_only else 1.0


func _tree_scale() -> float:
	return TREE_SIZE / TREE_HEIGHT


## The pine tree variant closest to this block's colour.
func _tree_name() -> String:
	if color.is_equal_approx(DEFAULT_COLOR) or color.s < 0.2:
		return "green"
	var h := color.h
	if h < 0.06 or h > 0.9:
		return "red"
	if h < 0.17:
		return "orange"
	if h < 0.47:
		return "green"
	return "snow"  # cyan and blue: frosty trees, tinted


func _draw_art() -> void:
	if hide_art:
		return
	var half := size / 2.0
	match look:
		Look.STONE:
			_art.draw_set_transform(Vector2.ZERO, 0.0, Vector2(BRICK_SCALE, BRICK_SCALE))
			_art.draw_texture_rect(BRICK, Rect2(-half / BRICK_SCALE, size / BRICK_SCALE), true)
			_art.draw_set_transform(Vector2.ZERO)
		Look.ROCKS:
			var r := ROCKS_REGION.size
			_art.draw_texture_rect_region(ROCKS, Rect2(-r.x / 2.0, half.y - r.y, r.x, r.y), ROCKS_REGION)
		Look.PUNT:
			var s := size.x / PUNT_REGION.size.x
			var h := PUNT_REGION.size.y * s
			_art.draw_texture_rect_region(PUNT, Rect2(-half.x, -half.y, size.x, h), PUNT_REGION)
		_:
			if is_tall():
				_draw_tree()
			else:
				_draw_ground()


func _draw_tree() -> void:
	var tex: Texture2D = TREES[_tree_name()]
	var s := _tree_scale()
	# Base on the block's bottom edge (top edge when hanging).
	var r := Rect2(-TREE_TRUNK_X * s, size.y / 2.0 - TREE_SIZE, tex.get_width() * s, TREE_SIZE)
	if hang:
		# Flip top to bottom: the base is at the top of the block.
		_art.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, -1))
	_art.draw_texture_rect(tex, r, false)
	_art.draw_set_transform(Vector2.ZERO)


## Nine-slice of the green ground block. Square ends (next to water) and an
## extended bottom use the middle of the tile instead of its rounded edges.
func _draw_ground() -> void:
	var g := GROUND_REGION
	var ml: float = GROUND_MARGIN[0]
	var mt: float = GROUND_MARGIN[1]
	var mr: float = GROUND_MARGIN[2]
	var mb: float = GROUND_MARGIN[3]
	var total := Vector2(size.x + extend_left + extend_right, size.y + extend_down)
	var bottom := 0.0 if extend_down > 0.0 else minf(mb, maxf(size.y - mt, 0.0))
	var o := -size / 2.0 - Vector2(extend_left, 0)
	var sq_left := square_left or extend_left > 0.0
	var sq_right := square_right or extend_right > 0.0
	# [dest x, dest width, source x, source width]; square ends borrow from the middle.
	var cols := [
		[0.0, ml, g.position.x + (ml if sq_left else 0.0), ml],
		[ml, total.x - ml - mr, g.position.x + ml, g.size.x - ml - mr],
		[total.x - mr, mr, g.end.x - mr - (mr if sq_right else 0.0), mr],
	]
	# [dest y, dest height, source y, source height]
	var rows := [
		[0.0, mt, g.position.y, mt],
		[mt, total.y - mt - bottom, g.position.y + mt, g.size.y - mt - mb],
		[total.y - bottom, bottom, g.end.y - mb, mb],
	]
	for c in cols:
		for r in rows:
			if c[1] > 0.0 and r[1] > 0.0:
				_tile(Rect2(o.x + c[0], o.y + r[0], c[1], r[1]), Rect2(c[2], r[2], c[3], r[3]))


## Fill `dst` with copies of the `src` region, cutting the last ones short.
func _tile(dst: Rect2, src: Rect2) -> void:
	var y := 0.0
	while y < dst.size.y:
		var h := minf(src.size.y, dst.size.y - y)
		var x := 0.0
		while x < dst.size.x:
			var w := minf(src.size.x, dst.size.x - x)
			_art.draw_texture_rect_region(GROUND,
				Rect2(dst.position + Vector2(x, y), Vector2(w, h)),
				Rect2(src.position, Vector2(w, h)))
			x += w
		y += h
