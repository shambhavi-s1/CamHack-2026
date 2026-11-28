extends CanvasLayer
## Game-wide rain, autoloaded as `Rain` so it carries across every scene.
##
## Layering: level backgrounds are on canvas layer -10 and the game world on 0,
## so rain on layer 5 always shows OVER whatever background a level uses (and
## over the world), but under the HUD and fades (layer 10) and the dev level
## select (100). Drops are drawn in screen space, so the camera doesn't move them.
##
## Sound: loops res://audio/rain.wav. Swap in a real recording (.wav or .ogg)
## at the same path any time. M toggles the sound on and off.

const DROP_COUNT := 220
const WIND := 0.18  # sideways drift per unit of fall (slant to the right)
const COLOUR := Color(0.75, 0.8, 0.95)
const SOUND := "res://audio/rain.wav"
const VOLUME_DB := -10.0

var _drops: Array[Dictionary] = []
var _canvas: Control
var _sound: AudioStreamPlayer


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS

	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_rain)
	add_child(_canvas)

	var size := _screen_size()
	for i in DROP_COUNT:
		var d := _new_drop(size)
		d["pos"].y = randf() * size.y  # spread the first drops over the screen
		_drops.append(d)

	_sound = AudioStreamPlayer.new()
	_sound.stream = load(SOUND)
	_sound.volume_db = VOLUME_DB
	if _sound.stream is AudioStreamWAV:
		var wav := _sound.stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	elif "loop" in _sound.stream:
		_sound.stream.set("loop", true)  # OGG / MP3
	add_child(_sound)
	_sound.play()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_M:
		_sound.stream_paused = not _sound.stream_paused


func _process(delta: float) -> void:
	var size := _screen_size()
	for d in _drops:
		var fall: float = d["speed"] * delta
		d["pos"] += Vector2(fall * WIND, fall)
		if d["pos"].y > size.y + 40.0 or d["pos"].x > size.x + 40.0:
			var fresh := _new_drop(size)
			d["pos"] = fresh["pos"]
			d["speed"] = fresh["speed"]
			d["length"] = fresh["length"]
			d["alpha"] = fresh["alpha"]
	_canvas.queue_redraw()


func _draw_rain() -> void:
	for d in _drops:
		var head: Vector2 = d["pos"]
		var tail: Vector2 = head - Vector2(WIND, 1.0) * d["length"]
		_canvas.draw_line(tail, head, Color(COLOUR, d["alpha"]), 1.5)


func _new_drop(size: Vector2) -> Dictionary:
	# Start above the screen, and further left to allow for the slant.
	var depth := randf()  # 0 = far (slow, faint, short), 1 = near
	return {
		"pos": Vector2(randf_range(-size.y * WIND, size.x), randf_range(-60.0, -10.0)),
		"speed": lerpf(700.0, 1400.0, depth),
		"length": lerpf(10.0, 26.0, depth),
		"alpha": lerpf(0.12, 0.35, depth),
	}


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size
