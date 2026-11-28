extends Control
## Start screen: choose a college, which sets every level's background.


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("14141c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)

	var title := Label.new()
	title.text = "OUT OF SYNC"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Choose your college"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.modulate.a = 0.7
	box.add_child(sub)

	var first: Button
	for id: String in GameState.COLLEGES:
		var b := Button.new()
		b.text = GameState.COLLEGES[id]["name"]
		b.custom_minimum_size = Vector2(320, 48)
		b.pressed.connect(GameState.start_game.bind(id))
		box.add_child(b)
		if first == null:
			first = b
	first.grab_focus()

	var controls := Label.new()
	controls.text = "A/D or arrows to move · W/Space to jump · R to restart"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.modulate.a = 0.5
	box.add_child(controls)
