extends Node

signal world_changed(world_id: String, spawn_id: String)

const WORLD_SCENES := {
	"the_sevenfold": "res://scenes/world/TheSevenfold.tscn",
	"the_world": "res://scenes/world/TheWorld.tscn",
	"ethics_domain": "res://scenes/world/EthicsDomain.tscn",
	"kant_duty_hall_interior": "res://scenes/world/KantDutyHallInterior.tscn",
}

var world_root: Node = null
var active_world: Node = null


func register_world_root(root: Node) -> void:
	world_root = root


func transition_to(world_id: String, spawn_id: String) -> bool:
	if world_root == null:
		push_error("WorldRouter: world_root is not registered.")
		return false
	if not WORLD_SCENES.has(world_id):
		push_error("WorldRouter: unknown world_id '%s'." % world_id)
		return false

	var scene_path: String = WORLD_SCENES[world_id]
	if not ResourceLoader.exists(scene_path):
		push_warning("WorldRouter: scene '%s' not built yet." % scene_path)
		return false

	if active_world != null:
		active_world.queue_free()
		active_world = null

	var packed: PackedScene = load(scene_path)
	if packed == null:
		return false

	active_world = packed.instantiate()
	world_root.add_child(active_world)
	GameState.current_world_id = world_id
	GameState.current_spawn_id = spawn_id
	_place_player_at_spawn(active_world, spawn_id)
	world_changed.emit(world_id, spawn_id)
	return true


func _place_player_at_spawn(world_node: Node, spawn_id: String) -> void:
	var player := world_node.find_child("Player", true, false)
	var marker := world_node.find_child(spawn_id, true, false)
	if player is Node2D and marker is Node2D:
		player.global_position = marker.global_position
