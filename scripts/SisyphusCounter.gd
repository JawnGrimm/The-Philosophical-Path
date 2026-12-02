class_name SisyphusCounter
extends RefCounted

var is_pushing: bool = false
var elapsed_seconds: float = 0.0


func start() -> void:
	is_pushing = true
	elapsed_seconds = 0.0


func step(delta: float, actively_pushing: bool) -> void:
	if not is_pushing or not actively_pushing or delta <= 0.0:
		return
	elapsed_seconds += delta


func stop() -> int:
	is_pushing = false
	return int(floor(elapsed_seconds))