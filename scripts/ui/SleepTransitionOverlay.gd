extends Control
@onready var fade_rect: ColorRect = $FadeRect
func _ready() -> void:
	visible = false
	fade_rect.color.a = 0.0
func play_fade_out() -> void:
	visible = true
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, 0.4)
	await tween.finished
	await get_tree().create_timer(0.25).timeout
func play_fade_in() -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.0, 0.4)
	await tween.finished
	visible = false
