extends Node

const PlayerScript := preload("res://scripts/actors/Player.gd")

@onready var world_root: Node2D = $WorldRoot
@onready var hud: Control = $UILayer/HUD
@onready var sisyphus_overlay: Control = $UILayer/SisyphusScoreOverlay
@onready var sleep_overlay: Control = $UILayer/SleepTransitionOverlay
@onready var train_overlay: Control = $UILayer/TrainTransitionOverlay
@onready var choice_overlay: Control = $UILayer/ChoiceOverlay

var _active_player: Node = null


func _ready() -> void:
	WorldRouter.register_world_root(world_root)
	WorldRouter.world_changed.connect(_on_world_changed)
	GameState.notice_emitted.connect(hud.show_notice)
	GameState.sleep_sequence_requested.connect(_on_sleep_sequence_requested)
	GameState.train_ride_requested.connect(_on_train_ride_requested)
	GameState.choice_menu_requested.connect(_on_choice_menu_requested)
	choice_overlay.closed.connect(_on_choice_closed)

	if ResourceLoader.exists(WorldRouter.WORLD_SCENES["the_sevenfold"]):
		WorldRouter.transition_to(GameState.current_world_id, GameState.current_spawn_id)


func _on_world_changed(_world_id: String, _spawn_id: String) -> void:
	var active_world := WorldRouter.active_world
	if active_world == null:
		return

	_active_player = active_world.find_child("Player", true, false)
	if _active_player != null and _active_player.has_signal("interaction_target_changed"):
		if not _active_player.interaction_target_changed.is_connected(hud.set_prompt_target):
			_active_player.interaction_target_changed.connect(hud.set_prompt_target)

	for node in active_world.find_children("*", "Node", true, false):
		if node.has_signal("push_finished") and not node.push_finished.is_connected(_on_boulder_push_finished):
			node.push_finished.connect(_on_boulder_push_finished)


func _on_boulder_push_finished(raw_score: int) -> void:
	sisyphus_overlay.show_score(raw_score)


func _on_choice_menu_requested(prompt: String, choices: Array, callback: Callable) -> void:
	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(PlayerScript.State.DIALOGUE)
	choice_overlay.open_choices(prompt, choices, callback)


func _on_choice_closed() -> void:
	if _active_player != null and _active_player.has_method("set_state"):
		if _active_player.state == PlayerScript.State.DIALOGUE:
			_active_player.set_state(PlayerScript.State.FREE)


func _on_train_ride_requested(target_world_id: String, target_spawn_id: String, label: String) -> void:
	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(PlayerScript.State.TRANSITIONING)
	await train_overlay.play_ride(label, func() -> void:
		WorldRouter.transition_to(target_world_id, target_spawn_id)
	)


func _on_sleep_sequence_requested(use_chore: bool) -> void:
	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(PlayerScript.State.TRANSITIONING)

	await sleep_overlay.play_fade_out()
	if use_chore:
		GameState.sleep_at_inn_for_chore()
		GameState.show_notice("Swept the porch for tonight's bed. Morning arrives (Day %d)." % GameState.day_count)
	else:
		GameState.sleep_at_inn_paid()
		GameState.show_notice("Rested at the Wayside Inn (-10 coins). Morning arrives (Day %d)." % GameState.day_count)
	await sleep_overlay.play_fade_in()

	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(PlayerScript.State.FREE)
