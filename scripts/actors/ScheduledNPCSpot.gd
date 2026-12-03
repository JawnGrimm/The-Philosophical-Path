extends Node2D

@export var thinker_id: String = ""
@export var spot_id: String = ""


func _ready() -> void:
	GameState.day_advanced.connect(_on_day_advanced)
	refresh()


func _on_day_advanced(_new_day: int) -> void:
	refresh()


func refresh() -> void:
	var active := not thinker_id.is_empty() and GameState.get_thinker_location(thinker_id) == spot_id
	visible = active
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	for child in find_children("*", "CollisionShape2D", true, false):
		child.set_deferred("disabled", not active)
