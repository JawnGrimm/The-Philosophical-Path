extends Node

const CoreTestsScript := preload("res://tests/CoreTests.gd")

@onready var result_label: Label = $ResultLabel


func _ready() -> void:
	var results: Dictionary = CoreTestsScript.new().run_all()
	var passed: int = results["passed"]
	var failures: Array = results["failures"]

	var lines: Array[String] = []
	lines.append("--- Test Summary ---")
	lines.append("Passed checks: %d | Failures: %d" % [passed, failures.size()])
	for err in failures:
		lines.append("FAIL: %s" % err)
		printerr("FAIL: ", err)

	var summary := "\n".join(lines)
	print(summary)
	result_label.text = summary
