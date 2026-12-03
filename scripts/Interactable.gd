class_name Interactable
extends Area2D
signal interacted(actor: Node)
@export var prompt_text := "Interact"
@export var enabled := true
@export var interact_priority: int = 0
func can_interact(_actor: Node) -> bool:
	return enabled
func interact(actor: Node) -> void:
	if can_interact(actor):
		interacted.emit(actor)
