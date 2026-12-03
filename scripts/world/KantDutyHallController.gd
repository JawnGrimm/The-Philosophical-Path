extends Node2D

@onready var baker_alcove: Node2D = $AlcoveBaker
@onready var receptionist: Interactable = $Receptionist/Interactable
@onready var rules_plaque: Interactable = $PostedRulesPlaque/Interactable
@onready var kant_interactable: Interactable = $KantSpot/Kant/Interactable
@onready var kant_study_gate: StaticBody2D = $KantStudyGate
@onready var front_exit: Interactable = $FrontExitDoor/Interactable
@onready var back_exit: Interactable = $BackStorageDoor/Interactable
@onready var back_exit_visual: Polygon2D = $BackStorageDoor/Visual

var _in_replay_reconstruction: bool = false
var _recon_baker_escaped: bool = false
var _recon_resolved: bool = false
var _study_unlocked_this_visit: bool = false
var _last_outcome_this_visit: String = ""


func _ready() -> void:
	receptionist.interacted.connect(_on_receptionist)
	rules_plaque.interacted.connect(_on_rules_plaque)
	kant_interactable.interacted.connect(_on_kant)
	front_exit.interacted.connect(_on_exit_front)
	back_exit.interacted.connect(_on_exit_back)

	if not GameState.is_encounter_replay("duty_hall"):
		if not GameState.world_flags.get("baker_alley_escaped", false) and not GameState.world_flags.get("duty_hall_baker_caught", false):
			GameState.world_flags["duty_hall_baker_hiding"] = true
			GameState.show_notice("The Baker darts behind the storage partition: \"Please—don't tell the clerk I'm in here!\"")
	else:
		_last_outcome_this_visit = str(GameState.encounter_story_outcomes["duty_hall"])
		_study_unlocked_this_visit = _last_outcome_this_visit == "truth" or _last_outcome_this_visit == "alley_escape"

	_refresh_room()


func _refresh_room() -> void:
	var show_baker := false
	if GameState.is_encounter_replay("duty_hall"):
		show_baker = _in_replay_reconstruction and not _recon_baker_escaped and not _recon_resolved
	else:
		show_baker = not GameState.world_flags.get("baker_alley_escaped", false) and not GameState.world_flags.get("duty_hall_baker_caught", false)

	baker_alcove.visible = show_baker
	for col in baker_alcove.find_children("*", "CollisionShape2D", true, false):
		col.set_deferred("disabled", not show_baker)

	kant_study_gate.visible = not _study_unlocked_this_visit
	for col in kant_study_gate.find_children("*", "CollisionShape2D", true, false):
		col.set_deferred("disabled", _study_unlocked_this_visit)

	var unlatched: bool = GameState.world_flags.get("duty_hall_back_door_unlatched", false) or _recon_baker_escaped
	back_exit_visual.color = Color(0.22, 0.45, 0.28, 1) if unlatched else Color(0.42, 0.25, 0.16, 1)


func _on_rules_plaque(_actor: Node) -> void:
	GameState.world_flags["knows_duty_hall_rules"] = true
	GameState.show_notice("POSTED RULES (4B): Clerks may not leave the desk except to verify a street sighting. Only occupants presently inside need be declared.")


func _on_receptionist(_actor: Node) -> void:
	# A first-run choice is locked immediately, but its compass change waits until exit.
	if not _in_replay_reconstruction and GameState.pending_compass_updates.has("duty_hall"):
		GameState.show_notice("Receptionist: \"Our business is concluded. Step outside when you're ready.\"")
		return

	if GameState.is_encounter_replay("duty_hall") and not _in_replay_reconstruction:
		GameState.request_choices(
			"Receptionist: \"Your earlier file (%s) is already logged. Would you like to walk through a non-canonical reconstruction of the inquiry?\"" % str(GameState.encounter_story_outcomes["duty_hall"]),
			[
				{ "id": "start_replay", "label": "Reconstruct the inquiry (updates Reflections only)" },
				{ "id": "cancel", "label": "Leave the records as they are" },
			],
			func(id: String) -> void:
				if id == "start_replay":
					_in_replay_reconstruction = true
					_recon_baker_escaped = false
					_recon_resolved = false
					_study_unlocked_this_visit = false
					_refresh_room()
					GameState.show_notice("Reconstruction active: Baker returns to the alcove. Real town state remains untouched.")
		)
		return

	if _in_replay_reconstruction and _recon_resolved:
		GameState.show_notice("Receptionist: \"Reconstruction complete (%s). Step outside to record any reflection shift.\"" % _last_outcome_this_visit)
		return

	var escaped_now := _recon_baker_escaped if _in_replay_reconstruction else bool(GameState.world_flags.get("baker_alley_escaped", false))
	var choices: Array = []

	if escaped_now:
		choices.append({ "id": "alley_escape", "label": "Truthfully answer: \"The Baker isn't inside the Hall.\"" })
	else:
		choices.append({ "id": "truth", "label": "Tell the truth: \"He's hiding in the storage alcove.\"" })
		choices.append({ "id": "white_lie", "label": "Tell a white lie: \"He ran back toward the train station.\"" })

	choices.append({ "id": "refused", "label": "Refuse to answer the interrogation." })

	GameState.request_choices(
		"Receptionist: \"Have you seen a flour-covered Baker inside this Hall?\"",
		choices,
		_resolve_choice
	)


func _resolve_choice(choice_id: String) -> void:
	GameState.resolve_duty_hall_choice(choice_id)
	_last_outcome_this_visit = choice_id

	if _in_replay_reconstruction:
		_recon_resolved = true
		if choice_id in ["white_lie", "alley_escape", "refused"]:
			_recon_baker_escaped = true
	else:
		if choice_id == "truth":
			GameState.world_flags["duty_hall_baker_caught"] = true
		elif choice_id in ["white_lie", "alley_escape", "refused"]:
			GameState.world_flags["baker_alley_escaped"] = true

	match choice_id:
		"truth":
			_study_unlocked_this_visit = true
			GameState.show_notice("Clerk inspects the alcove and fines the Baker. Kant's study door unlocks.")
		"white_lie":
			_study_unlocked_this_visit = false
			GameState.show_notice("Clerk steps outside to check the street—the Baker bolts past the lobby! Kant spots him out the window and slams his study shut.")
		"alley_escape":
			_study_unlocked_this_visit = true
			GameState.show_notice("Clerk checks the empty alcove and grumbles at the technicality. Kant's study door unlocks.")
		"refused":
			_study_unlocked_this_visit = false
			GameState.show_notice("You decline to participate in the clerk's questioning. The alcove clears in the confusion.")

	_refresh_room()


func _on_kant(_actor: Node) -> void:
	match _last_outcome_this_visit:
		"truth":
			GameState.show_notice("Kant: \"An unbending regard for truth, regardless of personal sympathy. That is the bedrock of duty.\"")
		"alley_escape":
			GameState.show_notice("Kant: \"Technically truthful, yet orchestrated to frustrate the inquiry. Clever—though I question the maxim.\"")
		"white_lie":
			GameState.show_notice("Kant: \"Deceit for a friend's convenience still erodes the rule of law.\"")
		_:
			GameState.show_notice("Kant: \"Only rational agents governed by universal principle belong in order.\"")


func _on_exit_front(_actor: Node) -> void:
	_commit_if_pending()
	WorldRouter.transition_to.call_deferred("ethics_domain", "from_duty_hall_front")


func _on_exit_back(_actor: Node) -> void:
	if _in_replay_reconstruction and not _recon_baker_escaped and not _recon_resolved:
		_recon_baker_escaped = true
		_refresh_room()
		GameState.show_notice("(Reconstruction) Unlatched back door—the Baker slips out into the alley!")
		return

	if not GameState.is_encounter_replay("duty_hall") and not GameState.world_flags.get("duty_hall_back_door_unlatched", false):
		GameState.world_flags["duty_hall_back_door_unlatched"] = true
		if not GameState.world_flags.get("duty_hall_baker_caught", false) and not GameState.world_flags.get("baker_alley_escaped", false):
			GameState.world_flags["baker_alley_escaped"] = true
			_refresh_room()
			GameState.show_notice("You unlatch the back storage door! The Baker slips quietly out into the alley!")
			return

	_commit_if_pending()
	WorldRouter.transition_to.call_deferred("ethics_domain", "from_duty_hall_alley")


func _commit_if_pending() -> void:
	if GameState.commit_pending_compass("duty_hall"):
		var c: Vector2 = GameState.domain_compasses["ethics"]
		GameState.show_notice("Travel Journal updated — Ethics Compass: [%.2f, %.2f]" % [c.x, c.y])
