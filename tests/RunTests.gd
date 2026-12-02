extends SceneTree

const CoreTestsScript := preload("res://tests/CoreTests.gd")


func _initialize() -> void:
	var results: Dictionary = CoreTestsScript.new().run_all()
	var passed: int = results["passed"]
	var failures: Array = results["failures"]

	print("\n--- Test Summary ---")
	print("Passed checks: %d | Failures: %d" % [passed, failures.size()])
	for err in failures:
		printerr("FAIL: ", err)

	quit(0 if failures.is_empty() else 1)
