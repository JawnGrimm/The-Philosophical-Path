extends StaticBody2D
@export var npc_id := ""
@export var npc_name := "Resident"
@export var body_color := Color(0.65, 0.55, 0.45, 1)
@export_multiline var default_line := "..."
@onready var body_visual: Polygon2D = $BodyVisual
@onready var name_label: Label = $NameLabel
@onready var interactable: Interactable = $Interactable
func _ready() -> void:
	body_visual.color = body_color
	name_label.text = npc_name
	interactable.prompt_text = "Talk to %s" % npc_name
	interactable.interacted.connect(_on_interacted)
func _on_interacted(_actor: Node) -> void:
	match npc_id:
		"conductor":
			GameState.show_notice("Conductor: \"End of the ordinary timetable. Watch your step—the rails inside don't always agree on where they're going.\"")
		"kiosk":
			if GameState.has_travel_journal:
				GameState.show_notice("Clerk: \"Keep that journal handy. Your Ethics pass covers one trip out and back.\"")
			else:
				GameState.receive_newcomer_kit()
				GameState.add_discovered_place("the_sevenfold")
				GameState.show_notice("Clerk: \"Standard fresh-start kit—Travel Journal and one free round-trip Ethics pass.\"")
		"socrates":
			GameState.journal_people["socrates"] = "Socrates — Friendly nuisance by the Sevenfold fountain."
			if not GameState.world_flags.get("met_socrates", false):
				GameState.world_flags["met_socrates"] = true
				GameState.show_notice("Socrates: \"Ah, blank pages! Tell me: did you come out here looking for something, or trying to get away from something?\"")
			else:
				GameState.show_notice("Socrates: \"Still wandering, my friend? Come back anytime you want to compare notes on what that journal says about you.\"")
		"ethics_attendant":
			if GameState.can_board_ethics_outbound():
				GameState.show_notice("Attendant: \"Ethics line is active—your %s covers boarding! (Ethics station opens in Step 4.)\"" % ("free newcomer pass" if GameState.ethics_pass_state == "issued" else "5-coin fare"))
			else:
				GameState.show_notice("Attendant: \"Ordinary fare is 5 coins once your newcomer pass is used.\"")
		"farmer":
			if GameState.world_flags.get("goats_herded", false):
				GameState.show_notice("Farmer: \"Both goats back in the fence! Enjoy that apple—turnips are safe for another afternoon.\"")
			else:
				GameState.show_notice("Farmer: \"Two blasted goats got loose in the orchard again. Nudge 'em north through the pen gate if you've got a minute!\"")
		"hume_inn":
			GameState.journal_people["hume"] = "David Hume — Debating causality with the Wayside Inn barkeep."
			GameState.show_notice("Hume: \"Technically speaking, yesterday's bar tab only preceded today's coffee—it didn't *cause* an obligation!\"")
		"hume_sevenfold":
			GameState.journal_people["hume"] = "David Hume — Moved from Millbrook to the Sevenfold cafe on Day 2."
			GameState.show_notice("Hume: \"Nice day at the plaza! Left the innkeeper to ponder my tab in peace.\"")
		"beauvoir_inn":
			GameState.journal_people["beauvoir"] = "Simone de Beauvoir — Taking notes at the Wayside Inn corner table."
			GameState.show_notice("Beauvoir: \"Nobody hands you a ready-made itinerary out here. That's the best and worst part of it.\"")
		"innkeeper":
			GameState.request_inn_sleep(GameState.coins < GameState.INN_ROOM_COST)
		"sisyphus":
			GameState.journal_people["sisyphus"] = "Sisyphus — Pushing a boulder up Millbrook's quarry slope."
			GameState.show_notice("Sisyphus: \"Care to lend a hand behind the rock? Or just watch—either way, it'll still be here.\"")
		_:
			GameState.show_notice("%s: \"%s\"" % [npc_name, default_line])
