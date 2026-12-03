extends Area2D

@export var target_world_id: String = ""
@export var target_spawn_id: String = ""
@export var door_label: String = "Exit"

var _armed: bool = false

@onready var label_node: Label = $Label


func _ready() -> void:
	label_node.text = door_label
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(0.2).timeout
	_armed = true


func _on_body_entered(body: Node) -> void:
	if not _armed or not body.is_in_group("player"):
		return
	if not target_world_id.is_empty():
		_armed = false
		WorldRouter.transition_to.call_deferred(target_world_id, target_spawn_id)
