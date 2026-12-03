extends Control

signal closed()

@onready var prompt_label: Label = $CenterBox/Panel/Margin/VBox/PromptLabel
@onready var choices_box: VBoxContainer = $CenterBox/Panel/Margin/VBox/ChoicesBox

var _callback: Callable


func _ready() -> void:
	visible = false


func open_choices(prompt: String, choices: Array, callback: Callable) -> void:
	prompt_label.text = prompt
	_callback = callback

	for child in choices_box.get_children():
		child.queue_free()

	for item in choices:
		if item is Dictionary:
			var btn := Button.new()
			btn.text = str(item.get("label", "..."))
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var choice_id := str(item.get("id", ""))
			btn.pressed.connect(_on_choice_pressed.bind(choice_id))
			choices_box.add_child(btn)

	visible = true
	if choices_box.get_child_count() > 0:
		var first_btn := choices_box.get_child(0) as Control
		first_btn.grab_focus.call_deferred()


func _on_choice_pressed(choice_id: String) -> void:
	visible = false
	var cb := _callback
	_callback = Callable()
	closed.emit()
	if cb.is_valid():
		cb.call(choice_id)
