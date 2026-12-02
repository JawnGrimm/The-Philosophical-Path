extends StaticBody2D
@export_multiline var message := ""
@export var prompt_text := "Read Sign"
@onready var interactable: Interactable = $Interactable
func _ready() -> void:
	interactable.prompt_text = prompt_text
	interactable.interacted.connect(_on_interacted)
func _on_interacted(_actor: Node) -> void:
	GameState.show_notice(message)
