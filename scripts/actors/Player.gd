extends CharacterBody2D

const CharacterAnimator = preload("res://scripts/actors/CharacterAnimator.gd")
signal interaction_target_changed(target: Interactable)
enum State { FREE, DIALOGUE, JOURNAL_OPEN, PUSHING_BOULDER, TRANSITIONING }
@export var move_speed := 165.0
@export var push_move_speed := 75.0
var state: State = State.FREE
var facing_dir := Vector2.DOWN
var _current_target: Interactable
var _active_boulder: Node
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_visual: Polygon2D = $BodyVisual
@onready var head_visual: Polygon2D = $HeadVisual
@onready var interact_pivot: Node2D = $InteractPivot
@onready var interact_area: Area2D = $InteractPivot/InteractArea
func _ready() -> void:
	add_to_group("player")
	_ensure_default_inputs()
	body_visual.visible = false
	head_visual.visible = false
	CharacterAnimator.configure(animated_sprite, "player", facing_dir)
	interact_pivot.rotation = facing_dir.angle()
func _physics_process(delta: float) -> void:
	match state:
		State.FREE:
			_process_free_movement()
			_update_interaction_target()
		State.PUSHING_BOULDER:
			_process_boulder_push(delta)
		_:
			velocity = Vector2.ZERO
func _unhandled_input(event: InputEvent) -> void:
	if state == State.FREE and event.is_action_pressed("interact"):
		if _current_target != null and _current_target.can_interact(self):
			_current_target.interact(self)
			get_viewport().set_input_as_handled()
	elif state == State.PUSHING_BOULDER:
		if event.is_action_pressed("cancel") or event.is_action_pressed("move_down"):
			end_boulder_push()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("move_up") or event.is_action_pressed("interact"):
			if _active_boulder != null and _active_boulder.has_method("register_mash_tap"):
				_active_boulder.register_mash_tap()
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if _active_boulder != null and _active_boulder.has_method("register_mash_tap"):
					_active_boulder.register_mash_tap()
				get_viewport().set_input_as_handled()
func set_state(new_state: State) -> void:
	state = new_state
	if state != State.FREE:
		_set_current_target(null)
		velocity = Vector2.ZERO
		CharacterAnimator.play_directional(animated_sprite, "idle", facing_dir)
func begin_boulder_push(boulder: Node) -> void:
	_active_boulder = boulder
	set_state(State.PUSHING_BOULDER)
func end_boulder_push() -> void:
	if _active_boulder != null and _active_boulder.has_method("stop_push_from_player"):
		_active_boulder.stop_push_from_player()
	_active_boulder = null
	if state == State.PUSHING_BOULDER:
		set_state(State.FREE)
func _process_free_movement() -> void:
	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vec.length_squared() > 0.0:
		facing_dir = input_vec.normalized()
		interact_pivot.rotation = facing_dir.angle()
	velocity = input_vec * move_speed
	move_and_slide()
	var action := "walk" if input_vec.length_squared() > 0.0 else "idle"
	CharacterAnimator.play_directional(animated_sprite, action, facing_dir)
func _process_boulder_push(delta: float) -> void:
	if _active_boulder == null or not _active_boulder.has_method("step_push_from_player"):
		end_boulder_push()
		return
	_active_boulder.step_push_from_player(self, Input.get_vector("move_left", "move_right", "move_up", "move_down"), delta, push_move_speed)
func _update_interaction_target() -> void:
	var best: Interactable = null
	var best_score: float = -INF
	for area in interact_area.get_overlapping_areas():
		if area is Interactable and area.can_interact(self):
			var target := area as Interactable
			var dist: float = global_position.distance_to(target.global_position)
			var score: float = float(target.interact_priority) * 1000.0 - dist
			if score > best_score:
				best_score = score
				best = target
	_set_current_target(best)
func _set_current_target(target: Interactable) -> void:
	if _current_target == target:
		return
	_current_target = target
	interaction_target_changed.emit(target)
func _ensure_default_inputs() -> void:
	_bind_key_if_missing("move_up", [KEY_W, KEY_UP])
	_bind_key_if_missing("move_down", [KEY_S, KEY_DOWN])
	_bind_key_if_missing("move_left", [KEY_A, KEY_LEFT])
	_bind_key_if_missing("move_right", [KEY_D, KEY_RIGHT])
	_bind_key_if_missing("interact", [KEY_E, KEY_SPACE, KEY_ENTER])
	_bind_key_if_missing("cancel", [KEY_ESCAPE])
	_bind_key_if_missing("toggle_journal", [KEY_J, KEY_TAB])
func _bind_key_if_missing(action_name: String, keys: Array[Key]) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action_name, ev)
