extends RefCounted

const FRAME_SIZE := Vector2i(16, 32)
const FRAMES_PER_DIRECTION := 6
const DIRECTION_ORDER := ["down", "up", "left", "right"]
const ANIMATION_FPS := 8.0

static func configure(sprite: AnimatedSprite2D, character_key: String) -> void:
	var frames := SpriteFrames.new()
	_add_directional_sheet(frames, character_key, "idle")
	_add_directional_sheet(frames, character_key, "walk")
	sprite.sprite_frames = frames
	sprite.position = Vector2(0.0, -14.0)
	play(sprite, "down", false)

static func play(sprite: AnimatedSprite2D, direction: String, moving: bool) -> void:
	var animation_name := ("walk_" if moving else "idle_") + direction
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(animation_name):
		if sprite.animation != animation_name or not sprite.is_playing():
			sprite.play(animation_name)

static func direction_from_vector(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"

static func _add_directional_sheet(frames: SpriteFrames, character_key: String, movement: String) -> void:
	var texture_path := "res://assets/characters/%s_%s.png" % [character_key, movement]
	var sheet := load(texture_path) as Texture2D
	if sheet == null:
		push_warning("Character animation sheet not found: %s" % texture_path)
		return
	for direction_index in DIRECTION_ORDER.size():
		var direction: String = DIRECTION_ORDER[direction_index]
		var animation_name := movement + "_" + direction
		frames.add_animation(animation_name)
		frames.set_animation_speed(animation_name, ANIMATION_FPS)
		frames.set_animation_loop(animation_name, true)
		for frame_index in FRAMES_PER_DIRECTION:
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			var sheet_frame := direction_index * FRAMES_PER_DIRECTION + frame_index
			atlas_frame.region = Rect2(
				Vector2(FRAME_SIZE.x * sheet_frame, 0),
				Vector2(FRAME_SIZE)
			)
			frames.add_frame(animation_name, atlas_frame)
