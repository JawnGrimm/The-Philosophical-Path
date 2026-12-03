extends Node

@onready var world_root: Node2D = $WorldRoot
@onready var hud: Control = $UILayer/HUD
@onready var sisyphus_overlay: Control = $UILayer/SisyphusScoreOverlay
@onready var sleep_overlay: Control = $UILayer/SleepTransitionOverlay
var _active_player: Node = null

func _ready() -> void:
	WorldRouter.register_world_root(world_root)
	WorldRouter.world_changed.connect(_on_world_changed)
	GameState.notice_emitted.connect(hud.show_notice)
	GameState.sleep_sequence_requested.connect(_on_sleep_sequence_requested)
	if ResourceLoader.exists(WorldRouter.WORLD_SCENES["the_sevenfold"]):
		WorldRouter.transition_to(GameState.current_world_id, GameState.current_spawn_id)

func _on_world_changed(_world_id: String, _spawn_id: String) -> void:
	var world := WorldRouter.active_world
	if world == null:
		return
	_active_player = world.find_child("Player", true, false)
	if _active_player != null and _active_player.has_signal("interaction_target_changed"):
		if not _active_player.interaction_target_changed.is_connected(hud.set_prompt_target):
			_active_player.interaction_target_changed.connect(hud.set_prompt_target)
	for node in world.find_children("*", "Node", true, false):
		if node.has_signal("push_finished") and not node.push_finished.is_connected(_on_boulder_push_finished):
			node.push_finished.connect(_on_boulder_push_finished)

func _on_boulder_push_finished(raw_score: int) -> void:
	sisyphus_overlay.show_score(raw_score)

func _on_sleep_sequence_requested(use_chore: bool) -> void:
	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(_active_player.State.TRANSITIONING)
	await sleep_overlay.play_fade_out()
	if use_chore:
		GameState.sleep_at_inn_for_chore()
		GameState.show_notice("Swept the porch for tonight's bed. Morning arrives (Day %d)." % GameState.day_count)
	else:
		GameState.sleep_at_inn_paid()
		GameState.show_notice("Rested at the Wayside Inn (-10 coins). Morning arrives (Day %d)." % GameState.day_count)
	await sleep_overlay.play_fade_in()
	if _active_player != null and _active_player.has_method("set_state"):
		_active_player.set_state(_active_player.State.FREE)
