extends Node2D

signal push_finished(raw_score: int)

@export var bottom_offset := Vector2.ZERO
@export var false_crest_offset := Vector2(0.0, -240.0)
@export var push_direction := Vector2.UP
@export var mash_boost := 0.055
@export var gravity_pull := 0.22
@export var rollback_speed := 340.0

var _counter := SisyphusCounter.new()
var _progress := 0.0
var _rolling_back := false
var _hint_shown := false
var _push_active := false
var _active_effort_timer := 0.0
var _shake_x := 0.0

@onready var visual: Node2D = $Visual
@onready var interactable: Interactable = $Visual/Interactable
@onready var rock_collision: CollisionShape2D = $Visual/StaticBody2D/CollisionShape2D


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	_sync_visual()


func _process(delta: float) -> void:
	_shake_x = move_toward(_shake_x, 0.0, delta * 24.0)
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
	_active_effort_timer = 0.65
	_counter.start()
	rock_collision.set_deferred("disabled", true)
	if actor.has_method("begin_boulder_push"):
		actor.begin_boulder_push(self)
	GameState.show_notice("Mash [W / Space / Click] fast to heave the boulder up! ([Esc] or [S] to quit)")


func register_mash_tap() -> void:
	if not _push_active or _rolling_back:
		return
	_active_effort_timer = 0.65
	_progress += mash_boost
	_shake_x = randf_range(-3.0, 3.0)
	if _progress >= 1.0:
		_progress = 0.98
		_rolling_back = true
		GameState.show_notice("Almost at the crest... the boulder slips right past your hands.")
	_sync_visual()


func step_push_from_player(player: Node2D, input_vec: Vector2, delta: float, _speed: float) -> void:
	var dir := push_direction.normalized()
	if input_vec.dot(dir) < -0.5:
		player.end_boulder_push()
		return

	_active_effort_timer = maxf(0.0, _active_effort_timer - delta)
	var active := _active_effort_timer > 0.0 and not _rolling_back
	_counter.step(delta, active)

	if not _rolling_back and _progress > 0.0:
		_progress = maxf(0.0, _progress - gravity_pull * delta)
		_sync_visual()

	if not _hint_shown and _counter.elapsed_seconds >= 8.0:
		_hint_shown = true
		GameState.show_notice("Sisyphus: \"You know, you can just stop whenever you want.\" ([Esc] or [S])")

	player.global_position = visual.global_position - dir * 34.0


func stop_push_from_player() -> void:
	if not _push_active:
		return
	_push_active = false
	_active_effort_timer = 0.0
	var score: int = _counter.stop()
	_rolling_back = true
	rock_collision.set_deferred("disabled", false)
	GameState.record_sisyphus_score(score)
	push_finished.emit(score)


func _sync_visual() -> void:
	visual.position = bottom_offset.lerp(false_crest_offset, _progress) + Vector2(_shake_x, 0.0)
