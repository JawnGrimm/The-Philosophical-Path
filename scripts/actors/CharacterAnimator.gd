extends RefCounted

const DIRECTIONS: Array[String] = ["right", "up", "left", "down"]
const FRAMES_PER_DIR: int = 6
const TOTAL_FRAMES: int = 24
const ANIMATION_FPS: float = 8.0


static func configure(sprite: AnimatedSprite2D, character_key: String, initial_dir: Vector2 = Vector2.DOWN) -> void:
	var frames := SpriteFrames.new()
	_add_directional_sheet(frames, "idle", "res://assets/characters/%s_idle.png" % character_key)
	_add_directional_sheet(frames, "walk", "res://assets/characters/%s_walk.png" % character_key)
	sprite.sprite_frames = frames
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(0.0, -14.0)
	play_directional(sprite, "idle", initial_dir)


static func play_directional(sprite: AnimatedSprite2D, action: String, dir: Vector2) -> void:
	if sprite.sprite_frames == null:
		return
	var dir_name := _dir_to_name(dir)
	var anim_name := "%s_%s" % [action, dir_name]
	if sprite.sprite_frames.has_animation(anim_name) and sprite.animation != anim_name:
		sprite.play(anim_name)
	elif not sprite.is_playing() and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)


static func _dir_to_name(dir: Vector2) -> String:
	if absf(dir.x) > absf(dir.y):
		return "right" if dir.x >= 0.0 else "left"
	return "down" if dir.y >= 0.0 else "up"


static func _add_directional_sheet(frames: SpriteFrames, action_name: String, texture_path: String) -> void:
	var sheet := load(texture_path) as Texture2D
	if sheet == null:
		push_warning("Character animation sheet not found: %s" % texture_path)
		return

	var frame_width: int = maxi(1, int(floor(float(sheet.get_width()) / float(TOTAL_FRAMES))))
	var frame_height: int = sheet.get_height()

	for dir_idx in DIRECTIONS.size():
		var anim_name := "%s_%s" % [action_name, DIRECTIONS[dir_idx]]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, ANIMATION_FPS)
		frames.set_animation_loop(anim_name, true)

		var start_frame := dir_idx * FRAMES_PER_DIR
		for offset in FRAMES_PER_DIR:
			var frame_index := start_frame + offset
			var atlas_frame := AtlasTexture.new()
			atlas_frame.atlas = sheet
			atlas_frame.region = Rect2(
				Vector2(frame_width * frame_index, 0),
				Vector2(frame_width, frame_height)
			)
			frames.add_frame(anim_name, atlas_frame)
