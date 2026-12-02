extends Node2D
@onready var pen_area: Area2D = $OrchardAndPen/GoatPenTrigger
@onready var goat_1: CharacterBody2D = $OrchardAndPen/Goat1
@onready var goat_2: CharacterBody2D = $OrchardAndPen/Goat2
@onready var pier_interactable: Interactable = $CreekPier/PierInteractable
@onready var pebble_visual: Polygon2D = $CreekPier/PebbleVisual
@onready var firewood_nodes: Array[Node] = [$WaysideInnArea/Firewood1, $WaysideInnArea/Firewood2, $WaysideInnArea/Firewood3]
var _penned_goats: Array[Node] = []
var _is_skipping := false
var _stacked_today := 0
func _ready() -> void:
	pen_area.body_entered.connect(_on_pen_body_entered)
	pier_interactable.interacted.connect(_on_pier_interacted)
	pebble_visual.visible = false
	GameState.day_advanced.connect(_on_day_advanced)
	for bundle in firewood_nodes:
		bundle.get_node("Interactable").interacted.connect(_on_firewood_interacted.bind(bundle))
	_refresh_firewood()
	if GameState.world_flags.get("goats_herded", false):
		goat_1.global_position = pen_area.global_position + Vector2(-24, 0)
		goat_2.global_position = pen_area.global_position + Vector2(24, 0)
		goat_1.set_penned(true)
		goat_2.set_penned(true)
func _on_pen_body_entered(body: Node) -> void:
	if not body.is_in_group("goats"):
		return
	body.set_penned(true)
	if not _penned_goats.has(body):
		_penned_goats.append(body)
	if _penned_goats.size() >= 2 and not GameState.world_flags.get("goats_herded", false):
		GameState.world_flags["goats_herded"] = true
		GameState.add_coins(10)
		GameState.give_item_once("orchard_goats", "apple")
		GameState.journal_discoveries["orchard_goats"] = "Herded two stubborn goats out of the orchard turnips."
		GameState.show_notice("Both goats penned! Farmer gives you 10 coins and a crisp apple.")
func _on_pier_interacted(_actor: Node) -> void:
	if _is_skipping:
		return
	_is_skipping = true
	var skips := randi_range(2, 6)
	pebble_visual.position = Vector2(0, 12)
	pebble_visual.visible = true
	var tween := create_tween()
	for i in range(skips):
		tween.tween_property(pebble_visual, "position", Vector2(sin(float(i) * 1.4) * 6.0, 12.0 + float(i + 1) * 18.0), 0.14)
	await tween.finished
	pebble_visual.visible = false
	_is_skipping = false
	GameState.record_stone_skip(skips)
	GameState.show_notice("Skipped a flat stone %d times across Millbrook Creek. (Best: %d)" % [skips, GameState.best_stone_skips])
func _on_firewood_interacted(_actor: Node, bundle: Node) -> void:
	if not GameState.can_do_firewood_job():
		GameState.show_notice("Corkboard: Already stacked today's firewood for the Wayside Inn.")
		return
	bundle.visible = false
	bundle.get_node("Interactable").enabled = false
	_stacked_today += 1
	if _stacked_today >= firewood_nodes.size():
		GameState.complete_firewood_job()
		GameState.show_notice("Stacked all 3 firewood bundles for the innkeeper (+%d coins)." % GameState.FIREWOOD_JOB_PAY)
	else:
		GameState.show_notice("Stacked firewood (%d/%d)." % [_stacked_today, firewood_nodes.size()])
func _on_day_advanced(_new_day: int) -> void:
	_stacked_today = 0
	_refresh_firewood()
func _refresh_firewood() -> void:
	var available := GameState.can_do_firewood_job()
	for bundle in firewood_nodes:
		bundle.visible = available
		bundle.get_node("Interactable").enabled = available
