extends Node2D

@onready var baker_npc: Node2D = $Neighborhood/BakeryBaker
@onready var side_window: Interactable = $DutyHallExterior/SideWindowInteractable
@onready var alley_door: Interactable = $DutyHallExterior/AlleyBackDoorInteractable
@onready var alley_door_visual: Polygon2D = $DutyHallExterior/AlleyBackDoorVisual


func _ready() -> void:
	GameState.add_discovered_place("ethics_domain")
	side_window.interacted.connect(_on_side_window)
	alley_door.interacted.connect(_on_alley_door)
	_refresh_state()


func _refresh_state() -> void:
	var story_done := GameState.is_encounter_replay("duty_hall")
	var hiding_now: bool = bool(GameState.world_flags.get("duty_hall_baker_hiding", false)) and not story_done and not bool(GameState.world_flags.get("baker_alley_escaped", false)) and not bool(GameState.world_flags.get("duty_hall_baker_caught", false))

	baker_npc.visible = not hiding_now
	for col in baker_npc.find_children("*", "CollisionShape2D", true, false):
		col.set_deferred("disabled", hiding_now)

	var unlatched: bool = bool(GameState.world_flags.get("duty_hall_back_door_unlatched", false))
	alley_door_visual.color = Color(0.22, 0.45, 0.28, 1) if unlatched else Color(0.42, 0.25, 0.16, 1)
	alley_door.prompt_text = "Enter Storage Door" if unlatched else "Unlatch Back Storage Door"


func _on_side_window(_actor: Node) -> void:
	if GameState.is_encounter_replay("duty_hall"):
		GameState.show_notice("Side Window: Looking into the storage alcove. Quiet now—everything here is settled.")
		return

	if GameState.world_flags.get("baker_alley_escaped", false):
		GameState.show_notice("Side Window: The storage alcove inside is empty.")
	elif GameState.world_flags.get("duty_hall_baker_caught", false):
		GameState.show_notice("Side Window: Empty storage alcove—the fine has already been issued.")
	else:
		GameState.world_flags["duty_hall_baker_hiding"] = true
		GameState.show_notice("Side Window: Through the glass, you spot the Baker crouching nervously behind a partition inside the storage alcove!")
		_refresh_state()


func _on_alley_door(_actor: Node) -> void:
	var unlatched: bool = bool(GameState.world_flags.get("duty_hall_back_door_unlatched", false))
	if not unlatched:
		GameState.world_flags["duty_hall_back_door_unlatched"] = true
		if not GameState.is_encounter_replay("duty_hall") and not GameState.world_flags.get("duty_hall_baker_caught", false) and not GameState.world_flags.get("baker_alley_escaped", false):
			GameState.world_flags["baker_alley_escaped"] = true
			GameState.show_notice("You unlatch the back storage door! The Baker slips quietly out into the alley: \"Thank you—I owe you one!\"")
		else:
			GameState.show_notice("Unlatched the back storage door into Duty Hall.")
		_refresh_state()
		return

	WorldRouter.transition_to.call_deferred("kant_duty_hall_interior", "from_alley_door")
