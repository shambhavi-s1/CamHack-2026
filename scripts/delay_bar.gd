class_name DelayBar
extends Control
## Shows how far behind the echo is, with no text needed:
##   [ghost] ====|====|====|==== [you]
## The bar is one segment per second of delay, so a longer delay draws a longer bar.
## At level start it fills up and the echo starts moving when it's full. Then dots
## travel from you to the ghost, each one taking exactly `delay` seconds.

const PX_PER_SECOND := 40.0
const HEIGHT := 14.0
const ICON := 18.0
const GAP := 8.0
const DOT_EVERY := 0.5  # seconds between dots

const GHOST_COLOUR := Color(0.37, 0.83, 0.96)
const PLAYER_COLOUR := Color(0.95, 0.69, 0.2)
const MIRRORED_COLOUR := Color(0.73, 0.55, 0.95)

var echo: Echo
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	if echo == null or echo.player == null:
		return
	var delay := echo.delay
	var bar_len := maxf(delay * PX_PER_SECOND, 4.0)
	var x0 := ICON + GAP
	var x1 := x0 + bar_len
	var mid := ICON / 2.0
	var bar := Rect2(x0, mid - HEIGHT / 2.0, bar_len, HEIGHT)

	# How much history the echo has to replay, 0..1. At 1 the echo starts moving.
	var frames := maxf(delay * Engine.physics_ticks_per_second, 1.0)
	var fill := clampf((echo.player.history.size() - 1) / frames, 0.0, 1.0)

	# Ghost icon turns purple while the echo is mirrored.
	var ghost := MIRRORED_COLOUR if echo.is_mirrored else GHOST_COLOUR
	draw_rect(Rect2(0, 0, ICON, ICON), ghost if fill >= 1.0 else ghost.darkened(0.6))
	draw_rect(Rect2(x1 + GAP, 0, ICON, ICON), PLAYER_COLOUR)

	draw_rect(bar, Color(0, 0, 0, 0.45))
	draw_rect(Rect2(bar.position, Vector2(bar_len * fill, HEIGHT)), Color(GHOST_COLOUR, 0.55))

	# One tick per second.
	for s in range(1, ceili(delay)):
		var x := x0 + s * PX_PER_SECOND
		draw_line(Vector2(x, bar.position.y), Vector2(x, bar.end.y), Color(1, 1, 1, 0.5), 2.0)

	# Dots flowing from you (right) to the ghost (left) once the echo is running.
	if fill >= 1.0:
		var t := fposmod(_t, DOT_EVERY)
		while t <= delay:
			draw_circle(Vector2(x1 - t * PX_PER_SECOND, mid), 3.0, Color.WHITE)
			t += DOT_EVERY

	draw_rect(bar, Color(1, 1, 1, 0.8), false, 2.0)
