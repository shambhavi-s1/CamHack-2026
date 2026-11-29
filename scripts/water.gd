class_name Water
extends Node2D
## Animated water filling a pit between two pieces of ground. Purely visual:
## nothing collides with it, so the player falls in and through it (it's drawn
## in front of the player, so they appear to sink). Level adds these
## automatically in every gap in the floor.
##
## All tiles come from the top half of res://art/water-tiles.png, 32x32 with
## 20 animation frames across each row: row 0 is the sloped bank with ground on
## the left, row 1 with ground on the right, row 2 open water. All three use
## the same frame, so the banks and the middle ripple together.

const TILES := preload("res://art/water-tiles.png")
const TILE := 32.0
const FRAMES := 20
const FRAME_TIME := 0.1
const ROW_BANK_LEFT := 0
const ROW_BANK_RIGHT := 1
const ROW_WATER := 2

## Top-left corner is the node's position; the top is the ground's top edge.
var size := Vector2(100, 40)
## Draw a sloped bank where the water meets the ground on each side.
var bank_left := true
var bank_right := true

var _t := 0.0


func _ready() -> void:
	z_index = 2  # in front of the player (z 1)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var f := int(_t / FRAME_TIME) % FRAMES
	var left := TILE if bank_left else 0.0
	var right := TILE if bank_right else 0.0
	var x := left
	while x < size.x - right:
		_column(x, minf(TILE, size.x - right - x), ROW_WATER, f)
		x += TILE
	if bank_left:
		_column(0.0, TILE, ROW_BANK_LEFT, f)
	if bank_right:
		_column(size.x - TILE, TILE, ROW_BANK_RIGHT, f)


## One tile-wide column: the tile, then its bottom row carried on down.
func _column(x: float, w: float, row: int, frame: int) -> void:
	var src := Rect2(frame * TILE, row * TILE, w, TILE)
	draw_texture_rect_region(TILES, Rect2(x, 0, w, TILE), src)
	if size.y > TILE:
		draw_texture_rect_region(TILES, Rect2(x, TILE, w, size.y - TILE),
			Rect2(src.position.x, src.end.y - 1, w, 1))
