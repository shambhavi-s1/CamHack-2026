class_name CharacterSprites
extends RefCounted
## Builds the player/ghost animations from res://scenes/spritesheet.png and
## lines each animation up with the 32x48 hitbox.
##
## Sheet layout (32x32 cells): rows 0-1 ghost (echo), rows 2-3 player.
## For each character: first row = idle (cell 0) + walk (cells 1-3),
## second row = jump (cells 0-3).
##
## The art is 28px tall in walk/jump frames; 48/28 would make that exactly the
## 48px hitbox height, and SIZE_BOOST draws it bigger than that (the hitbox is
## unchanged, so level jumps still work). Feet stay on the hitbox bottom.
## Each animation has its own anchor (feet and body centre in cell pixels)
## because the idle pose is drawn smaller and further left.

const SHEET := preload("res://scenes/spritesheet.png")
const CELL := 32
const HITBOX_HEIGHT := 48.0
const SIZE_BOOST := 1.4
const SCALE := HITBOX_HEIGHT / 28.0 * SIZE_BOOST

const GHOST_ROW := 0
const PLAYER_ROW := 2
## Where the idle pose is drawn inside its cell (for HUD icons).
const IDLE_REGION := Rect2(6, 1, 16, 24)


## The idle pose of a character as a region of SHEET.
static func idle_region(row: int) -> Rect2:
	return Rect2(IDLE_REGION.position + Vector2(0, row * CELL), IDLE_REGION.size)

## anim -> [cells as Vector2i(column, row offset)], fps, loop, anchor (centre x, feet y)
const ANIMS := {
	"idle": {"cells": [Vector2i(0, 0)], "fps": 1.0, "loop": true, "anchor": Vector2(14, 25)},
	"walk": {"cells": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "fps": 10.0, "loop": true, "anchor": Vector2(20, 28)},
	"jump": {"cells": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1)], "fps": 10.0, "loop": false, "anchor": Vector2(20, 28)},
}


static func build(row: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for anim: String in ANIMS:
		var spec: Dictionary = ANIMS[anim]
		frames.add_animation(anim)
		frames.set_animation_speed(anim, spec["fps"])
		frames.set_animation_loop(anim, spec["loop"])
		for cell: Vector2i in spec["cells"]:
			var tex := AtlasTexture.new()
			tex.atlas = SHEET
			tex.region = Rect2(cell.x * CELL, (row + cell.y) * CELL, CELL, CELL)
			frames.add_frame(anim, tex)
	return frames


## Creates the sprite under `pivot` (a Node2D at the body centre; flip the
## pivot's scale to face left or turn upside down).
static func make_sprite(pivot: Node2D, row: int) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = build(row)
	sprite.centered = false
	sprite.scale = Vector2(SCALE, SCALE)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pivot.add_child(sprite)
	set_anim(sprite, "idle")
	return sprite


## Switches animation and moves the sprite so the art sits on the hitbox:
## feet on the hitbox bottom, body centred.
static func set_anim(sprite: AnimatedSprite2D, anim: String, frame := -1) -> void:
	if sprite.animation != anim:
		sprite.play(anim)
	var anchor: Vector2 = ANIMS[anim]["anchor"]
	sprite.position = Vector2(-anchor.x * SCALE, HITBOX_HEIGHT / 2.0 - anchor.y * SCALE)
	if frame >= 0:
		sprite.frame = frame
