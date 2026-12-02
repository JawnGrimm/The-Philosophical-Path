extends Control
@onready var score_label: Label = $CenterBox/Panel/Margin/ScoreLabel
var _timer := 0.0
func _ready() -> void:
	visible = false
func _process(delta: float) -> void:
	if not visible:
		return
	_timer -= delta
	if _timer <= 0.0:
		visible = false
func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("interact") or event.is_action_pressed("cancel")):
		visible = false
		get_viewport().set_input_as_handled()
func show_score(raw_score: int) -> void:
	score_label.text = str(raw_score)
	visible = true
	_timer = 2.6
