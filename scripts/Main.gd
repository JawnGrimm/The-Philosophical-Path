extends Node

@onready var world_root: Node2D = $WorldRoot
@onready var ui_layer: CanvasLayer = $UILayer


func _ready() -> void:
	WorldRouter.register_world_root(world_root)
	# Overworld.tscn will be loaded here in Step 2 once created.
	if ResourceLoader.exists(WorldRouter.WORLD_SCENES["overworld"]):
		WorldRouter.transition_to(GameState.current_world_id, GameState.current_spawn_id)