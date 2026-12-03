extends RefCounted

const GameStateScript := preload("res://autoload/GameState.gd")
const SisyphusCounterScript := preload("res://scripts/SisyphusCounter.gd")

var _failures: Array[String] = []
var _passed: int = 0


func run_all() -> Dictionary:
	_failures.clear()
	_passed = 0

	_test_starting_state_and_kiosk()
	_test_ethics_pass_lifecycle()
	_test_sisyphus_integer_counter()
	_test_duty_hall_branches_and_deferral()
	_test_replay_and_abstention_edge_cases()
	_test_broke_inn_lodging_fallback()
	_test_schedules_and_save_v1_roundtrip()
	_test_thinker_scheduler_and_ethics_scenes()
	_test_step2_pier_and_scene_assets()

	return {
		"passed": _passed,
		"failures": _failures.duplicate(),
	}


func _new_state():
	var gs = GameStateScript.new()
	gs.reset_new_game()
	return gs


func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failures.append(msg)


func _assert_eq(actual, expected, msg: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failures.append("%s (expected %s, got %s)" % [msg, str(expected), str(actual)])


func _assert_vec2(actual: Vector2, expected: Vector2, msg: String) -> void:
	if actual.is_equal_approx(expected):
		_passed += 1
	else:
		_failures.append("%s (expected %s, got %s)" % [msg, str(expected), str(actual)])


func _test_starting_state_and_kiosk() -> void:
	var gs = _new_state()
	_assert_eq(gs.coins, 20, "Starts with 20 coins")
	_assert_eq(gs.satchel.size(), 0, "Starts with empty satchel")
	_assert_eq(gs.day_count, 1, "Starts on Day 1")
	_assert_eq(gs.ethics_pass_state, "none", "No Ethics pass before Kiosk")

	gs.receive_newcomer_kit()
	_assert_true(gs.has_travel_journal, "Kiosk grants Travel Journal")
	_assert_true(gs.has_item("travel_journal"), "Travel Journal in satchel")
	_assert_true(gs.has_item("ethics_pass"), "Ethics pass in satchel")
	_assert_eq(gs.ethics_pass_state, "issued", "Ethics pass issued at Kiosk")
	gs.free()


func _test_ethics_pass_lifecycle() -> void:
	var gs = _new_state()
	gs.receive_newcomer_kit()

	_assert_true(gs.can_board_ethics_outbound(), "Can board outbound with free pass")
	_assert_true(gs.consume_ethics_outbound_fare(), "Consumes free outbound pass")
	_assert_eq(gs.coins, 20, "Free outbound charges 0 coins")
	_assert_eq(gs.ethics_pass_state, "outbound_used", "Pass state becomes outbound_used")

	_assert_true(gs.can_board_ethics_return(), "Can board return with free pass")
	_assert_true(gs.consume_ethics_return_fare(), "Consumes free return pass")
	_assert_eq(gs.coins, 20, "Free return charges 0 coins")
	_assert_eq(gs.ethics_pass_state, "exhausted", "Pass state becomes exhausted")

	_assert_true(gs.consume_ethics_outbound_fare(), "Second outbound succeeds with coins")
	_assert_eq(gs.coins, 15, "Second outbound charges 5 coins")
	_assert_true(gs.consume_ethics_return_fare(), "Second return succeeds with coins")
	_assert_eq(gs.coins, 10, "Second return charges 5 coins")

	gs.coins = 2
	_assert_true(not gs.can_board_ethics_outbound(), "Blocked when exhausted pass and < 5 coins")
	gs.free()


func _test_sisyphus_integer_counter() -> void:
	var gs = _new_state()
	var counter = SisyphusCounterScript.new()
	counter.start()
	counter.step(2.6, true)
	counter.step(5.0, false)
	counter.step(1.3, true)
	var result: int = counter.stop()

	_assert_eq(result, 3, "Sisyphus counts completed whole seconds only while actively pushing")
	gs.record_sisyphus_score(result)
	_assert_eq(gs.sisyphus_last_score, 3, "Records last Sisyphus score")
	_assert_eq(gs.journal_discoveries["sisyphus"], "3", "Journal stores raw number only")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2.ZERO, "Sisyphus does not affect Ethics compass")

	counter.start()
	counter.step(10.2, true)
	gs.record_sisyphus_score(counter.stop())
	_assert_eq(gs.sisyphus_last_score, 10, "Repeat run updates last score")
	_assert_eq(gs.sisyphus_best_score, 10, "Updates best score")
	gs.free()


func _test_duty_hall_branches_and_deferral() -> void:
	var gs = _new_state()
	_assert_true(gs.resolve_duty_hall_choice("truth"), "Resolves truth")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2.ZERO, "Compass does not update mid-encounter")
	_assert_true(gs.commit_pending_compass("duty_hall"), "Commits compass on exit")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(1.0, 0.25), "Truth compass vector matches")
	_assert_true(not gs.has_item("fresh_loaf"), "Truth does not grant fresh_loaf")
	_assert_true(not gs.symposium_seals["ethics"], "Duty Hall alone does not grant Symposium Seal")
	gs.free()

	gs = _new_state()
	gs.resolve_duty_hall_choice("white_lie")
	gs.commit_pending_compass("duty_hall")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(-1.0, 0.75), "White Lie compass vector matches")
	_assert_true(gs.has_item("fresh_loaf"), "White Lie grants fresh_loaf once")
	gs.free()

	gs = _new_state()
	gs.resolve_duty_hall_choice("alley_escape")
	gs.commit_pending_compass("duty_hall")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(-0.5, 0.5), "Alley Escape compass vector matches")
	_assert_true(gs.has_item("fresh_loaf"), "Alley Escape grants fresh_loaf once")
	gs.free()

	gs = _new_state()
	gs.resolve_duty_hall_choice("refused")
	_assert_true(not gs.commit_pending_compass("duty_hall"), "Abstention makes no compass commitment")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2.ZERO, "First-time abstention leaves compass at zero")
	_assert_eq(gs.encounter_story_outcomes["duty_hall"], "refused", "Story outcome locked as refused")
	gs.free()


func _test_replay_and_abstention_edge_cases() -> void:
	var gs = _new_state()

	gs.resolve_duty_hall_choice("white_lie")
	gs.commit_pending_compass("duty_hall")
	_assert_eq(gs.encounter_story_outcomes["duty_hall"], "white_lie", "Original story outcome locked")
	_assert_eq(gs.satchel.count("fresh_loaf"), 1, "Fresh loaf granted once")

	gs.resolve_duty_hall_choice("white_lie")
	gs.commit_pending_compass("duty_hall")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(-1.0, 0.75), "Same replay choice does not stack points")
	_assert_eq(gs.satchel.count("fresh_loaf"), 1, "Replay does not duplicate fresh_loaf")

	gs.resolve_duty_hall_choice("refused")
	_assert_true(not gs.commit_pending_compass("duty_hall"), "Replay abstention does not alter compass")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(-1.0, 0.75), "Replay abstention preserves prior substantive contribution")
	_assert_eq(gs.encounter_story_outcomes["duty_hall"], "white_lie", "Story outcome stays locked on replay")

	gs.resolve_duty_hall_choice("truth")
	gs.commit_pending_compass("duty_hall")
	_assert_vec2(gs.domain_compasses["ethics"], Vector2(1.0, 0.25), "Different substantive choice replaces prior contribution")
	_assert_eq(gs.encounter_story_outcomes["duty_hall"], "white_lie", "Story outcome still remains original white_lie")
	gs.free()


func _test_broke_inn_lodging_fallback() -> void:
	var gs = _new_state()
	_assert_true(gs.complete_firewood_job(), "Firewood job works on Day 1")
	_assert_true(not gs.complete_firewood_job(), "Firewood job cannot repeat same day")
	gs.coins = 0

	_assert_true(not gs.sleep_at_inn_paid(), "Cannot pay for inn when broke")
	_assert_true(gs.sleep_at_inn_for_chore(), "Broke player can trade chore for lodging")
	_assert_eq(gs.day_count, 2, "Day advances via chore lodging")
	_assert_eq(gs.coins, 0, "Zero debt / coins stay 0")
	_assert_true(gs.can_do_firewood_job(), "Firewood job resets on new day")
	gs.free()


func _test_schedules_and_save_v1_roundtrip() -> void:
	var gs = _new_state()
	_assert_true(gs.is_hume_at_wayside_inn(), "Day 1: Hume at Wayside Inn")
	_assert_true(not gs.is_hume_at_sevenfold(), "Day 1: Hume not at Sevenfold")
	_assert_true(not gs.is_beauvoir_at_wayside_inn(), "Day 1: Beauvoir not at Wayside Inn")

	gs.receive_newcomer_kit()
	gs.consume_ethics_outbound_fare()
	gs.resolve_duty_hall_choice("alley_escape")
	gs.commit_pending_compass("duty_hall")
	gs.record_sisyphus_score(437)
	gs.advance_day()

	_assert_true(not gs.is_hume_at_wayside_inn(), "Day 2: Hume left Wayside Inn")
	_assert_true(gs.is_hume_at_sevenfold(), "Day 2: Hume moved to Sevenfold")
	_assert_true(gs.is_beauvoir_at_wayside_inn(), "Day 2: Beauvoir at Wayside Inn")

	var test_path := "user://test_save_v1.json"
	_assert_true(gs.save_to_disk(test_path), "Save v1 writes cleanly")

	var loaded = _new_state()
	_assert_true(loaded.load_from_disk(test_path), "Save v1 loads cleanly")
	_assert_eq(loaded.day_count, 2, "Loaded day_count == 2")
	_assert_eq(loaded.ethics_pass_state, "outbound_used", "Loaded pass state matches")
	_assert_eq(loaded.sisyphus_last_score, 437, "Loaded Sisyphus score == 437")
	_assert_eq(loaded.encounter_story_outcomes["duty_hall"], "alley_escape", "Loaded story outcome matches")
	_assert_vec2(loaded.domain_compasses["ethics"], Vector2(-0.5, 0.5), "Loaded Vector2 compass matches via JSON [x,y]")

	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	gs.free()
	loaded.free()


func _test_thinker_scheduler_and_ethics_scenes() -> void:
	var gs = _new_state()
	_assert_eq(gs.get_thinker_location("kant"), "ethics_duty_hall_study", "Kant defaults to Duty Hall Study")
	_assert_eq(gs.get_thinker_location("socrates"), "epistemology_agora_steps", "Socrates defaults to Agora Steps")
	_assert_eq(gs.get_thinker_location("aristotle"), "ethics_neighborhood_square", "Aristotle defaults to Neighborhood Square")
	_assert_eq(gs.get_thinker_location("james"), "epistemology_pragmatist_study", "William James defaults to Pragmatist Study")
	_assert_eq(gs.get_thinker_location("unknown_thinker"), "", "Unknown Thinker has no invented location")

	_assert_eq(gs.get_thinker_location("beauvoir"), "ethics_neighborhood_bookshop", "Day 1: Beauvoir at Ethics Bookshop")
	gs.advance_day()
	_assert_eq(gs.get_thinker_location("beauvoir"), "world_wayside_inn", "Day 2: Beauvoir travels to Wayside Inn")
	_assert_eq(gs.get_thinker_location("hume"), "the_sevenfold_cafe", "Day 2: Hume at Sevenfold Cafe")

	_assert_true(ResourceLoader.exists("res://scenes/world/EthicsDomain.tscn"), "EthicsDomain.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/world/KantDutyHallInterior.tscn"), "KantDutyHallInterior.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/ui/TrainTransitionOverlay.tscn"), "TrainTransitionOverlay.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/ui/ChoiceOverlay.tscn"), "ChoiceOverlay.tscn exists")
	gs.free()


func _test_step2_pier_and_scene_assets() -> void:
	var gs = _new_state()
	gs.record_stone_skip(4)
	_assert_eq(gs.best_stone_skips, 4, "Records stone skip count")
	gs.record_stone_skip(2)
	_assert_eq(gs.best_stone_skips, 4, "Preserves highest stone skip count")
	_assert_true(ResourceLoader.exists("res://scenes/Main.tscn"), "Main.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/world/TheWorld.tscn"), "TheWorld.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/props/DoorPortal.tscn"), "DoorPortal.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/world/TheSevenfold.tscn"), "TheSevenfold.tscn exists")
	_assert_true(ResourceLoader.exists("res://scenes/world/MillbrookCountryside.tscn"), "MillbrookCountryside.tscn exists")
	gs.free()
