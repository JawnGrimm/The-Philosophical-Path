extends CharacterBody2D
@export var flee_speed := 130.0
@export var wander_speed := 28.0
var is_penned := false
var _wander_dir := Vector2.ZERO
var _wander_timer := 0.0
@onready var nudge_area: Area2D = $NudgeArea
func _ready() -> void:
	add_to_group("goats")
	_wander_timer = randf_range(0.5, 2.0)
func _physics_process(delta: float) -> void:
	var player := _find_nearby_player()
	if not is_penned and player != null:
		var away := (global_position - player.global_position).normalized()
		if away == Vector2.ZERO:
			away = Vector2.UP
		velocity = away * flee_speed
		move_and_slide()
		if is_on_wall():
			velocity = Vector2(-away.y, away.x) * flee_speed * 0.75
			move_and_slide()
		return
	_wander_timer -= delta
	if _wander_timer <= 0.0:
		_wander_timer = randf_range(1.2, 3.0)
		_wander_dir = Vector2.ZERO if randf() < 0.5 else Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
	velocity = _wander_dir * wander_speed * (0.35 if is_penned else 1.0)
	move_and_slide()
func set_penned(value: bool) -> void:
	is_penned = value
	_wander_dir = Vector2.ZERO
func _find_nearby_player() -> Node2D:
	for body in nudge_area.get_overlapping_bodies():
		if body.is_in_group("player") and body is Node2D:
			return body
	return null
