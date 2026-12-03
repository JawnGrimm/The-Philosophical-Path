extends Control

@onready var bg: ColorRect = $Background
@onready var route_label: Label = $CenterBox/Panel/Margin/RouteLabel


func _ready() -> void:
	visible = false
	bg.color.a = 0.0


func play_ride(label_text: String, on_midpoint: Callable) -> void:
	visible = true
	route_label.text = label_text
	var tween_out := create_tween()
	tween_out.tween_property(bg, "color:a", 1.0, 0.35)
	await tween_out.finished

	if on_midpoint.is_valid():
		on_midpoint.call()
	await get_tree().create_timer(0.85).timeout

	var tween_in := create_tween()
	tween_in.tween_property(bg, "color:a", 0.0, 0.35)
	await tween_in.finished
	visible = false
