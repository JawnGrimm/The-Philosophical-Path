extends Node2D
signal push_finished(raw_score: int)
@export var bottom_offset := Vector2.ZERO
@export var false_crest_offset := Vector2(0.0, -240.0)
@export var push_direction := Vector2.UP
@export var rollback_speed := 290.0
var _counter := SisyphusCounter.new()
var _progress := 0.0
var _rolling_back := false
var _hint_shown := false
var _push_active := false
@onready var visual: Node2D = $Visual
@onready var interactable: Interactable = $Visual/Interactable
@onready var rock_collision: CollisionShape2D = $Visual/StaticBody2D/CollisionShape2D
func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	_sync_visual()
func _process(delta: float) -> void:
	if _rolling_back:
		var slope_len := maxf(1.0, bottom_offset.distance_to(false_crest_offset))
		_progress = maxf(0.0, _progress - rollback_speed / slope_len * delta)
		_sync_visual()
		if _progress <= 0.0:
			_rolling_back = false
func _on_interacted(actor: Node) -> void:
	if _rolling_back or _push_active or not (actor is Node2D):
		return
	_hint_shown = false
	_push_active = true
	_counter.start()
	rock_collision.set_deferred("disabled", true)
	if actor.has_method("begin_boulder_push"):
		actor.begin_boulder_push(self)
func step_push_from_player(player: Node2D, input_vec: Vector2, delta: float, speed: float) -> void:
	var dir := push_direction.normalized()
	var along_slope := input_vec.dot(dir)
	if along_slope < -0.5:
		player.end_boulder_push()
		return
	var active := along_slope > 0.2 and not _rolling_back
	_counter.step(delta, active)
	if not _hint_shown and _counter.elapsed_seconds >= 8.0:
		_hint_shown = true
		GameState.show_notice("Sisyphus: \"You know, you can just stop whenever you want.\" (Press Esc or step back)")
	if active:
		var slope_len := maxf(1.0, bottom_offset.distance_to(false_crest_offset))
		_progress += speed / slope_len * delta
		if _progress >= 1.0:
			_progress = 0.98
			_rolling_back = true
			GameState.show_notice("Almost at the crest... the boulder slips right past your hands.")
		_sync_visual()
		player.global_position = visual.global_position - dir * 34.0
func stop_push_from_player() -> void:
	if not _push_active:
		return
	_push_active = false
	var score: int = _counter.stop()
	_rolling_back = true
	rock_collision.set_deferred("disabled", false)
	GameState.record_sisyphus_score(score)
	push_finished.emit(score)
func _sync_visual() -> void:
	visual.position = bottom_offset.lerp(false_crest_offset, _progress)
