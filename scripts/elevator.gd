@tool
class_name Elevator
extends Block
## A platform that rises `travel` pixels while its plate is pressed, and sinks
## back when released. Use on an AnimatableBody2D node so it carries the player.
## A faint dashed line shows where it goes.

@export var plate: PressurePlate
## Pixels to move up while pressed. Negative moves down (a lift for a flipped player).
@export var travel := 400.0:
	set(v):
		travel = v
		queue_redraw()
@export var speed := 200.0
## Speed when sinking back. 0 = same as `speed`.
@export var return_speed := 0.0
## If off, the elevator stays where it is when the plate is released.
@export var returns_when_released := true
## Follower mode: copies this elevator's height `echo delay` seconds late, so
## the echo has something to ride on its side. Set `echo_only` too.
@export var mirror_of: Elevator
## Follower mode only: move the opposite way (for the echo's side of a gravity flip).
@export var follow_inverted := false

var _start_y := 0.0
var _pressed := false
var _followed: Array[float] = []  # mirror_of's height offset per tick


func _ready() -> void:
	super()
	_start_y = position.y
	if Engine.is_editor_hint():
		return
	if plate:
		plate.changed.connect(func(p: bool) -> void: _pressed = p)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if mirror_of:
		_follow()
	else:
		var target := position.y
		var rate := speed
		if _pressed:
			target = _start_y - travel
		elif returns_when_released:
			target = _start_y
			if return_speed > 0.0:
				rate = return_speed
		position.y = move_toward(position.y, target, rate * delta)
	queue_redraw()


func _follow() -> void:
	_followed.push_back(mirror_of.position.y - mirror_of._start_y)
	var echo := get_tree().get_first_node_in_group("echo_root") as Echo
	var frames := roundi(echo.delay * Engine.physics_ticks_per_second) if echo else 0
	while _followed.size() > frames + 1:
		_followed.pop_front()
	# Until there's `delay` of history, the followed elevator hadn't moved yet.
	var offset := _followed[0] if _followed.size() > frames else 0.0
	position.y = _start_y + (-offset if follow_inverted else offset)


func _draw() -> void:
	var start := _start_y - position.y if not Engine.is_editor_hint() else 0.0
	draw_dashed_line(Vector2(0, start), Vector2(0, start - travel), Color(1, 1, 1, 0.25), 2.0, 10.0)
