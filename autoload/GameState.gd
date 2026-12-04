extends Node

signal day_advanced(new_day: int)
signal coins_changed(new_coins: int)
signal compass_updated(domain_id: String, value: Vector2)
signal journal_updated()
signal notice_emitted(text: String)
signal sleep_sequence_requested(use_chore: bool)
signal train_ride_requested(target_world_id: String, target_spawn_id: String, label: String)
signal choice_menu_requested(prompt: String, choices: Array, callback: Callable)

const THINKER_HOME_SPOTS := {
	"aristotle": "ethics_neighborhood_square",
	"kant": "ethics_duty_hall_study",
	"mill": "ethics_utility_works",
	"epictetus": "ethics_stoic_ridge",
	"epicurus": "ethics_walled_garden",
	"mencius": "ethics_village_well",
	"beauvoir": "ethics_neighborhood_bookshop",
	"weil": "ethics_parish_clinic",
	"socrates": "epistemology_agora_steps",
	"hume": "epistemology_crooked_pint",
	"spinoza": "epistemology_geometric_study",
	"locke": "epistemology_blank_slate_inn",
	"pyrrho": "epistemology_mist_tower",
	"james": "epistemology_pragmatist_study",
	"plato": "metaphysics_blueprint_plaza",
	"parmenides": "metaphysics_unmoved_cube",
	"heraclitus": "metaphysics_riverside_camp",
	"sartre": "metaphysics_diy_existence_shop",
	"kierkegaard": "metaphysics_cliff_chapel",
	"camus": "metaphysics_overlook_cafe",
	"machiavelli": "political_civic_balcony",
	"hobbes": "political_leviathan_courthouse",
	"rousseau": "political_commons_sawmill",
	"diogenes": "political_clay_barrel",
	"hipparchia": "political_clay_barrel",
	"wollstonecraft": "political_pamphlet_press",
	"confucius": "political_magistrates_courtyard",
	"arendt": "political_public_archive_bench",
	"zhuangzi": "mind_butterfly_pavilion",
	"descartes": "mind_pineal_manor",
	"turing": "mind_imitation_parlor",
	"dogen": "mind_no_self_tea_house",
	"ibn_sina": "mind_floating_terrace",
	"schopenhauer": "aesthetics_misery_cafe",
	"nietzsche": "aesthetics_dionysian_amphitheater",
	"wilde": "aesthetics_velvet_salon",
	"benjamin": "aesthetics_mechanical_copy_shop",
	"russell": "logic_brass_logic_tower",
	"popper": "logic_falsification_lab",
	"kuhn": "logic_paradigm_observatory",
	"ockham": "logic_razor_works",
	"hypatia": "logic_astrolabe_courtyard",
}

const SAVE_VERSION: int = 1
const DEFAULT_SAVE_PATH: String = "user://save_v1.json"

const INN_ROOM_COST: int = 10
const FIREWOOD_JOB_PAY: int = 15
const ETHICS_TRAIN_FARE: int = 5

const DOMAIN_IDS: Array[String] = [
	"ethics",
	"epistemology",
	"metaphysics",
	"political",
	"mind",
	"aesthetics",
	"logic",
]

const ETHICS_AXES := {
	"x_neg": "Consequence",
	"x_pos": "Principle",
	"y_neg": "Self-Cultivation",
	"y_pos": "Selfless Obligation",
}

const DUTY_HALL_CONTRIBUTIONS := {
	"truth": Vector2(1.0, 0.25),
	"white_lie": Vector2(-1.0, 0.75),
	"alley_escape": Vector2(-0.5, 0.5),
}

var day_count: int = 1
var coins: int = 20
var satchel: Array[String] = []
var has_travel_journal: bool = false

# Ethics pass lifecycle: "none" -> "issued" -> "outbound_used" -> "exhausted"
var ethics_pass_state: String = "none"

var world_flags: Dictionary = {}
var discovered_places: Array[String] = []

var journal_people: Dictionary = {}
var journal_experiences: Array[Dictionary] = []
var journal_discoveries: Dictionary = {}
var journal_loose_ends: Dictionary = {}

var symposium_seals: Dictionary = {}
var encounter_story_outcomes: Dictionary = {}
var encounter_rewards_claimed: Dictionary = {}
var encounter_compass_contributions: Dictionary = {}
var domain_compasses: Dictionary = {}
var pending_compass_updates: Dictionary = {}

var sisyphus_last_score: int = 0
var sisyphus_best_score: int = 0
var best_stone_skips: int = 0
var firewood_done_day: int = 0

var current_world_id: String = "the_sevenfold"
var current_spawn_id: String = "arrival_spawn"


func _ready() -> void:
	reset_new_game()


func reset_new_game() -> void:
	day_count = 1
	coins = 20
	satchel.clear()
	has_travel_journal = false
	ethics_pass_state = "none"

	world_flags.clear()
	discovered_places.clear()
	journal_people.clear()
	journal_experiences.clear()
	journal_discoveries.clear()
	journal_loose_ends.clear()

	symposium_seals.clear()
	encounter_story_outcomes.clear()
	encounter_rewards_claimed.clear()
	encounter_compass_contributions.clear()
	domain_compasses.clear()
	pending_compass_updates.clear()

	for domain_id in DOMAIN_IDS:
		symposium_seals[domain_id] = false
		encounter_compass_contributions[domain_id] = {}
		domain_compasses[domain_id] = Vector2.ZERO

	sisyphus_last_score = 0
	sisyphus_best_score = 0
	best_stone_skips = 0
	firewood_done_day = 0
	current_world_id = "the_sevenfold"
	current_spawn_id = "arrival_spawn"


# --- Newcomer Kiosk & Ethics Pass Lifecycle ---

func show_notice(text: String) -> void:
	notice_emitted.emit(text)


func request_inn_sleep(use_chore: bool) -> void:
	sleep_sequence_requested.emit(use_chore)


func receive_newcomer_kit() -> void:
	if not has_travel_journal:
		has_travel_journal = true
		give_item_once("item_travel_journal", "travel_journal")
	if ethics_pass_state == "none":
		ethics_pass_state = "issued"
		give_item_once("item_ethics_pass", "ethics_pass")
	journal_updated.emit()


func can_board_ethics_outbound() -> bool:
	return ethics_pass_state == "issued" or coins >= ETHICS_TRAIN_FARE


func consume_ethics_outbound_fare() -> bool:
	if ethics_pass_state == "issued":
		ethics_pass_state = "outbound_used"
		return true
	if coins >= ETHICS_TRAIN_FARE:
		add_coins(-ETHICS_TRAIN_FARE)
		return true
	return false


func can_board_ethics_return() -> bool:
	return ethics_pass_state == "outbound_used" or coins >= ETHICS_TRAIN_FARE


func consume_ethics_return_fare() -> bool:
	if ethics_pass_state == "outbound_used":
		ethics_pass_state = "exhausted"
		return true
	if coins >= ETHICS_TRAIN_FARE:
		add_coins(-ETHICS_TRAIN_FARE)
		return true
	return false


# --- Coins, Satchel & Rewards ---

func add_coins(delta: int) -> void:
	coins = maxi(0, coins + delta)
	coins_changed.emit(coins)


func has_item(item_id: String) -> bool:
	return satchel.has(item_id)


func give_item(item_id: String) -> void:
	if not satchel.has(item_id):
		satchel.append(item_id)
		journal_updated.emit()


func give_item_once(reward_id: String, item_id: String) -> bool:
	if encounter_rewards_claimed.get(reward_id, false):
		return false
	encounter_rewards_claimed[reward_id] = true
	give_item(item_id)
	return true


# --- Inn Lodging & Odd Jobs ---

func can_do_firewood_job() -> bool:
	return firewood_done_day < day_count


func complete_firewood_job() -> bool:
	if not can_do_firewood_job():
		return false
	firewood_done_day = day_count
	add_coins(FIREWOOD_JOB_PAY)
	return true


func sleep_at_inn_paid() -> bool:
	if coins < INN_ROOM_COST:
		return false
	add_coins(-INN_ROOM_COST)
	advance_day()
	return true


func sleep_at_inn_for_chore() -> bool:
	if coins >= INN_ROOM_COST:
		return false
	advance_day()
	return true


func advance_day() -> void:
	day_count += 1
	day_advanced.emit(day_count)


# --- Encounters, Replay & Abstention ---

func is_encounter_replay(encounter_id: String) -> bool:
	return encounter_story_outcomes.has(encounter_id)


func resolve_duty_hall_choice(choice_id: String) -> bool:
	var valid_choices := ["truth", "white_lie", "alley_escape", "refused"]
	if not valid_choices.has(choice_id):
		return false

	var is_first_completion := not encounter_story_outcomes.has("duty_hall")
	if is_first_completion:
		encounter_story_outcomes["duty_hall"] = choice_id
		if choice_id == "white_lie" or choice_id == "alley_escape":
			give_item_once("duty_hall_fresh_loaf", "fresh_loaf")
		add_experience("duty_hall", "Kant's Duty Hall", choice_id)

	var is_abstention := (choice_id == "refused")
	var vector: Vector2 = Vector2.ZERO if is_abstention else DUTY_HALL_CONTRIBUTIONS[choice_id]
	pending_compass_updates["duty_hall"] = {
		"domain": "ethics",
		"choice_id": choice_id,
		"vector": vector,
		"is_abstention": is_abstention,
	}
	return true


func commit_pending_compass(encounter_id: String) -> bool:
	if not pending_compass_updates.has(encounter_id):
		return false

	var pending: Dictionary = pending_compass_updates[encounter_id]
	pending_compass_updates.erase(encounter_id)

	var is_abstention: bool = bool(pending.get("is_abstention", false))
	if is_abstention:
		# First participation + abstention: no contribution.
		# Replay + abstention: preserves any existing contribution.
		return false

	var domain_id: String = str(pending["domain"])
	var vector: Vector2 = pending["vector"]
	var domain_map: Dictionary = encounter_compass_contributions[domain_id]
	domain_map[encounter_id] = vector
	recalculate_domain_compass(domain_id)
	compass_updated.emit(domain_id, domain_compasses[domain_id])
	journal_updated.emit()
	return true


func recalculate_domain_compass(domain_id: String) -> void:
	var total := Vector2.ZERO
	var domain_map: Dictionary = encounter_compass_contributions.get(domain_id, {})
	for contrib in domain_map.values():
		if contrib is Vector2:
			total += contrib
	domain_compasses[domain_id] = total


# --- Sisyphus ---

func record_sisyphus_score(seconds: int) -> void:
	var clamped := maxi(0, seconds)
	sisyphus_last_score = clamped
	if clamped > sisyphus_best_score:
		sisyphus_best_score = clamped
	journal_discoveries["sisyphus"] = str(clamped)
	journal_updated.emit()


# --- Journal Helpers ---

func record_stone_skip(skips: int) -> void:
	var clamped := maxi(0, skips)
	if clamped > best_stone_skips:
		best_stone_skips = clamped
	journal_discoveries["pier_skips"] = "Best stone skip: %d" % best_stone_skips
	journal_updated.emit()


func add_discovered_place(place_id: String) -> void:
	if not discovered_places.has(place_id):
		discovered_places.append(place_id)
		journal_updated.emit()


func add_experience(encounter_id: String, title: String, summary: String) -> void:
	journal_experiences.append({
		"id": encounter_id,
		"day": day_count,
		"title": title,
		"summary": summary,
	})
	journal_updated.emit()


# --- Thinker Location Resolution ---
# Unscheduled Thinkers remain at their canonical primary home address.
# Travel exceptions below are explicit authored day-based assignments.

func get_thinker_location(thinker_id: String) -> String:
	match thinker_id:
		"hume":
			if day_count == 1:
				return "world_wayside_inn"
			return "the_sevenfold_cafe"
		"beauvoir":
			if day_count >= 2:
				return "world_wayside_inn"
			return THINKER_HOME_SPOTS["beauvoir"]
	return str(THINKER_HOME_SPOTS.get(thinker_id, ""))


func is_hume_at_wayside_inn() -> bool:
	return get_thinker_location("hume") == "world_wayside_inn"


func is_hume_at_sevenfold() -> bool:
	return get_thinker_location("hume") == "the_sevenfold_cafe"


func is_beauvoir_at_wayside_inn() -> bool:
	return get_thinker_location("beauvoir") == "world_wayside_inn"


func request_train_ride(target_world_id: String, target_spawn_id: String, label: String) -> void:
	train_ride_requested.emit(target_world_id, target_spawn_id, label)


func request_choices(prompt: String, choices: Array, callback: Callable) -> void:
	choice_menu_requested.emit(prompt, choices, callback)


# --- Save / Load (Versioned JSON, Vector2 <-> [x, y]) ---

func to_save_dict() -> Dictionary:
	var serialized_contributions := {}
	for domain_id in encounter_compass_contributions.keys():
		serialized_contributions[domain_id] = {}
		var domain_map: Dictionary = encounter_compass_contributions[domain_id]
		for enc_id in domain_map.keys():
			var v: Vector2 = domain_map[enc_id]
			serialized_contributions[domain_id][enc_id] = [v.x, v.y]

	var serialized_compasses := {}
	for domain_id in domain_compasses.keys():
		var v: Vector2 = domain_compasses[domain_id]
		serialized_compasses[domain_id] = [v.x, v.y]

	return {
		"save_version": SAVE_VERSION,
		"day_count": day_count,
		"coins": coins,
		"satchel": satchel.duplicate(),
		"has_travel_journal": has_travel_journal,
		"ethics_pass_state": ethics_pass_state,
		"world_flags": world_flags.duplicate(true),
		"discovered_places": discovered_places.duplicate(),
		"journal_people": journal_people.duplicate(true),
		"journal_experiences": journal_experiences.duplicate(true),
		"journal_discoveries": journal_discoveries.duplicate(true),
		"journal_loose_ends": journal_loose_ends.duplicate(true),
		"symposium_seals": symposium_seals.duplicate(true),
		"encounter_story_outcomes": encounter_story_outcomes.duplicate(true),
		"encounter_rewards_claimed": encounter_rewards_claimed.duplicate(true),
		"encounter_compass_contributions": serialized_contributions,
		"domain_compasses": serialized_compasses,
		"sisyphus_last_score": sisyphus_last_score,
		"sisyphus_best_score": sisyphus_best_score,
		"best_stone_skips": best_stone_skips,
		"firewood_done_day": firewood_done_day,
		"current_world_id": current_world_id,
		"current_spawn_id": current_spawn_id,
	}


func from_save_dict(data: Dictionary) -> bool:
	if int(data.get("save_version", -1)) != SAVE_VERSION:
		return false

	reset_new_game()
	day_count = int(data.get("day_count", 1))
	coins = int(data.get("coins", 20))

	satchel.clear()
	for item in data.get("satchel", []):
		satchel.append(str(item))

	has_travel_journal = bool(data.get("has_travel_journal", false))
	ethics_pass_state = str(data.get("ethics_pass_state", "none"))
	world_flags = data.get("world_flags", {}).duplicate(true)

	discovered_places.clear()
	for place in data.get("discovered_places", []):
		discovered_places.append(str(place))

	journal_people = data.get("journal_people", {}).duplicate(true)

	journal_experiences.clear()
	for exp_entry in data.get("journal_experiences", []):
		if exp_entry is Dictionary:
			journal_experiences.append(exp_entry.duplicate(true))

	journal_discoveries = data.get("journal_discoveries", {}).duplicate(true)
	journal_loose_ends = data.get("journal_loose_ends", {}).duplicate(true)

	var saved_seals: Dictionary = data.get("symposium_seals", {})
	for domain_id in DOMAIN_IDS:
		symposium_seals[domain_id] = bool(saved_seals.get(domain_id, false))

	encounter_story_outcomes = data.get("encounter_story_outcomes", {}).duplicate(true)
	encounter_rewards_claimed = data.get("encounter_rewards_claimed", {}).duplicate(true)

	var saved_contribs: Dictionary = data.get("encounter_compass_contributions", {})
	for domain_id in DOMAIN_IDS:
		encounter_compass_contributions[domain_id] = {}
		var domain_src: Dictionary = saved_contribs.get(domain_id, {})
		for enc_id in domain_src.keys():
			var arr = domain_src[enc_id]
			if arr is Array and arr.size() >= 2:
				encounter_compass_contributions[domain_id][enc_id] = Vector2(float(arr[0]), float(arr[1]))
		recalculate_domain_compass(domain_id)

	sisyphus_last_score = int(data.get("sisyphus_last_score", 0))
	sisyphus_best_score = int(data.get("sisyphus_best_score", 0))
	best_stone_skips = int(data.get("best_stone_skips", 0))
	firewood_done_day = int(data.get("firewood_done_day", 0))
	current_world_id = str(data.get("current_world_id", "the_sevenfold"))
	current_spawn_id = str(data.get("current_spawn_id", "arrival_spawn"))
	return true


func save_to_disk(path: String = DEFAULT_SAVE_PATH) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_save_dict(), "\t"))
	file.close()
	return true


func load_from_disk(path: String = DEFAULT_SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return false
	return from_save_dict(parsed)