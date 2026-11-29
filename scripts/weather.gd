extends CanvasLayer
## Game-wide storm, autoloaded as `Weather` so it carries across every scene:
## rain, a wind + rain ambience, occasional crow caws, and lightning flashes
## with thunder after them.
##
## Layering: level backgrounds/sky are on canvas layer -10 and the game world
## on 0, so the rain and flashes on layer 5 always show OVER whatever background
## a level uses, but under the HUD and fades (layer 10) and the dev level select
## (100). Drops are in screen space, so the camera doesn't move them.
##
## Sounds live in res://audio/ and can be swapped for real recordings (.wav or
## .ogg) at the same paths. M mutes / unmutes all sound.

## Emitted on every lightning strike. StormSky listens to draw a bolt.
signal lightning_struck(strong: bool)

const DROP_COUNT := 260
const WIND := 0.22  # sideways drift per unit of fall (slant to the right)
const COLOUR := Color(0.75, 0.8, 0.95)

const STORM := "res://audio/storm.wav"
const STORM_DB := -6.0
## How much quieter everything is indoors.
const MUFFLE_DB := -16.0
const CROWS := ["res://audio/crow_1.wav", "res://audio/crow_2.wav"]
## Used for both the random storm thunder and the title strike.
const THUNDER := "res://audio/good_thunder.mp3"

## Seconds between random lightning strikes / crow calls.
const LIGHTNING_GAP := Vector2(14.0, 32.0)
const CROW_GAP := Vector2(9.0, 26.0)

var _drops: Array[Dictionary] = []
var _canvas: Control
var _flash: ColorRect
var _storm: AudioStreamPlayer
var _thunder: AudioStreamPlayer
var _crow: AudioStreamPlayer
var _next_lightning := 0.0

## Total silence: no rain, no sound, no lightning (the ending's black screen).
var silent := false:
	set(v):
		silent = v
		if _canvas:
			_canvas.visible = not v and not indoors
			_storm.stream_paused = v
			if v:
				_thunder.stop()
				_crow.stop()

## Set by each level. Indoors: no rain or flashes, and everything is muffled.
var indoors := false:
	set(v):
		indoors = v
		if _canvas:
			_canvas.visible = not v and not silent
			_storm.volume_db = STORM_DB + (MUFFLE_DB if v else 0.0)
var _next_crow := 0.0


func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS

	_canvas = Control.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.draw.connect(_draw_rain)
	add_child(_canvas)

	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(0.85, 0.88, 1.0, 0.0)
	add_child(_flash)

	var size := _screen_size()
	for i in DROP_COUNT:
		var d := _new_drop(size)
		d["pos"].y = randf() * size.y  # spread the first drops over the screen
		_drops.append(d)

	_storm = _player(STORM, STORM_DB)
	_loop(_storm.stream)
	_storm.play()
	_thunder = _player(THUNDER, 0.0)
	_crow = _player(CROWS[0], -9.0)

	_next_lightning = randf_range(5.0, 12.0)
	_next_crow = randf_range(4.0, 10.0)


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_M:
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))


## Flash the screen and play thunder. `strong` is a very bright flash with an
## immediate crack (used for the title); otherwise thunder follows a moment later.
func lightning(strong := false) -> void:
	if indoors:
		# No flash through stone walls; just a distant, muffled rumble.
		_play_thunder(randf_range(0.6, 2.2), randf_range(-8.0, -2.0) + MUFFLE_DB, randf_range(0.8, 0.95))
		return
	lightning_struck.emit(strong)
	var t := create_tween()
	if strong:
		t.tween_property(_flash, "color:a", 1.0, 0.03)
		t.tween_interval(0.08)
		t.tween_property(_flash, "color:a", 0.25, 0.08)
		t.tween_property(_flash, "color:a", 0.9, 0.04)
		t.tween_property(_flash, "color:a", 0.0, 0.9)
		_play_thunder(0.03, 3.0, 1.0)  # right on top of you
	else:
		t.tween_property(_flash, "color:a", 0.45, 0.04)
		t.tween_property(_flash, "color:a", 0.05, 0.07)
		t.tween_property(_flash, "color:a", 0.3, 0.04)
		t.tween_property(_flash, "color:a", 0.0, 0.35)
		# Light travels faster than sound: a short pause before the rumble.
		# Further away: quieter and a touch lower.
		_play_thunder(randf_range(0.6, 2.2), randf_range(-8.0, -2.0), randf_range(0.85, 1.0))


func _process(delta: float) -> void:
	if silent:
		return
	_next_lightning -= delta
	if _next_lightning <= 0.0:
		_next_lightning = randf_range(LIGHTNING_GAP.x, LIGHTNING_GAP.y)
		lightning(false)
	_next_crow -= delta
	if _next_crow <= 0.0:
		_next_crow = randf_range(CROW_GAP.x, CROW_GAP.y)
		_crow.stream = load(CROWS[randi() % CROWS.size()])
		_crow.pitch_scale = randf_range(0.9, 1.1)
		_crow.volume_db = randf_range(-14.0, -8.0) + (MUFFLE_DB if indoors else 0.0)  # some are further away
		_crow.play()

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


func _play_thunder(after: float, volume_db: float, pitch: float) -> void:
	await get_tree().create_timer(after, true).timeout
	_thunder.volume_db = volume_db
	_thunder.pitch_scale = pitch
	_thunder.play()


func _player(path: String, volume_db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.volume_db = volume_db
	add_child(p)
	return p


func _loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	elif "loop" in stream:
		stream.set("loop", true)  # OGG / MP3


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
		"speed": lerpf(750.0, 1500.0, depth),
		"length": lerpf(10.0, 28.0, depth),
		"alpha": lerpf(0.12, 0.35, depth),
	}


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size
