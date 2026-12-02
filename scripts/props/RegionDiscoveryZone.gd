extends Area2D
@export var place_id := ""
@export var arrival_toast := ""
func _ready() -> void:
	body_entered.connect(_on_body_entered)
func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and not place_id.is_empty():
		var is_new := not GameState.discovered_places.has(place_id)
		GameState.add_discovered_place(place_id)
		if is_new and not arrival_toast.is_empty():
			GameState.show_notice(arrival_toast)
