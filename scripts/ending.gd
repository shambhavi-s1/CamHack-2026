extends Control
## End screen: shows the memory pieces found. A good place for the story payoff.


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("14141c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	center.add_child(box)

	var title := Label.new()
	title.text = "You found %d of %d memories" % [GameState.pieces.size(), GameState.PIECES.size()]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	box.add_child(title)

	for id: String in GameState.PIECES:
		var l := Label.new()
		l.text = GameState.PIECES[id] if GameState.pieces.has(id) else "· · ·"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)

	var again := Button.new()
	again.text = "Back to menu"
	again.custom_minimum_size = Vector2(240, 44)
	again.pressed.connect(func() -> void: get_tree().change_scene_to_file(GameState.MENU_SCENE))
	box.add_child(again)
	again.grab_focus()
