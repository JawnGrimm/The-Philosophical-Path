extends Node2D
@export_enum("hume_inn", "hume_sevenfold", "beauvoir_inn") var schedule_rule := "hume_inn"
func _ready() -> void:
	GameState.day_advanced.connect(_on_day_advanced)
	_refresh()
func _on_day_advanced(_new_day: int) -> void:
	_refresh()
func _refresh() -> void:
	var active := false
	match schedule_rule:
		"hume_inn": active = GameState.is_hume_at_wayside_inn()
		"hume_sevenfold": active = GameState.is_hume_at_sevenfold()
		"beauvoir_inn": active = GameState.is_beauvoir_at_wayside_inn()
	visible = active
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	for child in find_children("*", "CollisionShape2D", true, false):
		child.set_deferred("disabled", not active)
