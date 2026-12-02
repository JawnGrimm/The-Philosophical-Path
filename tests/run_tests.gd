extends SceneTree

func _initialize() -> void:
	var test_script = load("res://tests/CoreTests.gd")
	var suite = test_script.new()
	var result: Dictionary = suite.run_all()
	print("Core tests: %d passed, %d failed" % [int(result.get("passed", 0)), result.get("failures", []).size()])
	for failure in result.get("failures", []):
		push_error(str(failure))
	quit(1 if not result.get("failures", []).is_empty() else 0)
