extends StaticBody2D

const CharacterAnimator = preload("res://scripts/actors/CharacterAnimator.gd")
@export var npc_id := ""
@export var npc_name := "Resident"
@export var body_color := Color(0.65, 0.55, 0.45, 1)
@export var facing_dir := Vector2.DOWN
@export_multiline var default_line := "..."
@onready var body_visual: Polygon2D = $BodyVisual
@onready var head_visual: Polygon2D = $HeadVisual
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var name_label: Label = $NameLabel
@onready var interactable: Interactable = $Interactable
func _ready() -> void:
	body_visual.color = body_color
	var sprite_key := _get_sprite_key()
	if not sprite_key.is_empty():
		body_visual.visible = false
		head_visual.visible = false
		CharacterAnimator.configure(animated_sprite, sprite_key, facing_dir)
	else:
		animated_sprite.visible = false
	name_label.text = npc_name
	interactable.prompt_text = "Talk to %s" % npc_name
	interactable.interacted.connect(_on_interacted)
func _on_interacted(actor: Node) -> void:
	if animated_sprite.visible and actor is Node2D:
		var to_actor: Vector2 = ((actor as Node2D).global_position - global_position).normalized()
		if to_actor != Vector2.ZERO:
			CharacterAnimator.play_directional(animated_sprite, "idle", to_actor)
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
				var fare_note := "free newcomer pass" if GameState.ethics_pass_state == "issued" else "5-coin fare"
				GameState.consume_ethics_outbound_fare()
				GameState.request_train_ride("ethics_domain", "ethics_station_spawn", "Train to Ethics Domain (%s)..." % fare_note)
			else:
				GameState.show_notice("Attendant: \"Ordinary fare is 5 coins once your newcomer pass is used.\"")
		"ethics_return_attendant":
			if GameState.can_board_ethics_return():
				var ret_note := "free return pass" if GameState.ethics_pass_state == "outbound_used" else "5-coin fare"
				GameState.consume_ethics_return_fare()
				GameState.request_train_ride("the_sevenfold", "sevenfold_ethics_platform", "Returning to The Sevenfold (%s)..." % ret_note)
			else:
				GameState.show_notice("Attendant: \"Return fare is 5 coins.\"")
		"aristotle":
			GameState.journal_people["aristotle"] = "Aristotle — Exhausted neighbor trying to keep Ethics balanced."
			if GameState.is_encounter_replay("duty_hall"):
				var c: Vector2 = GameState.domain_compasses["ethics"]
				var aristotle_outcome := str(GameState.encounter_story_outcomes["duty_hall"])
				GameState.show_notice("Aristotle: \"So Duty Hall ended in '%s' (Ethics [%.2f, %.2f]). Not quite the Golden Mean, yet here you stand.\"" % [aristotle_outcome, c.x, c.y])
			else:
				GameState.show_notice("Aristotle: \"Welcome to the neighborhood. Nobody here agrees on moderation—try Kant's Duty Hall up the street if you want to see it firsthand.\"")
		"mencius":
			GameState.journal_people["mencius"] = "Mencius — Quiet presence by the neighborhood well."
			GameState.show_notice("Mencius: \"If you saw a child teetering on this well's edge, you wouldn't stop to consult a rulebook before reaching out.\"")
		"beauvoir_ethics":
			GameState.journal_people["beauvoir"] = "Simone de Beauvoir — Runs the Neighborhood Bookshop when not traveling."
			GameState.show_notice("Beauvoir: \"Every choice in this street makes you who you're becoming—even pretending you had no choice.\"")
		"ethics_baker":
			var baker_outcome := str(GameState.encounter_story_outcomes.get("duty_hall", ""))
			match baker_outcome:
				"truth":
					GameState.show_notice("Baker: \"You told the clerk right where I was standing. Paid the fine—no free bread today.\"")
				"white_lie", "alley_escape":
					GameState.show_notice("Baker: \"Still grateful you kept me out of that fine! Look after that fresh loaf.\"")
				"refused":
					GameState.show_notice("Baker: \"You didn't turn me in, at least. Slipped out while they argued over forms.\"")
				_:
					GameState.show_notice("Baker: \"Morning! Hoping Duty Hall doesn't come chasing me over pastry regulation 4B today...\"")
		"duty_receptionist", "duty_kant":
			pass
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

func _get_sprite_key() -> String:
	match npc_id:
		"kiosk":
			return "kiosk_clerk"
		"conductor", "ethics_attendant", "ethics_return_attendant":
			return "conductor"
		"farmer":
			return "farmer"
		"innkeeper":
			return "innkeeper"
		"hume_inn", "hume_sevenfold":
			return "David_Hume"
		"beauvoir_ethics", "beauvoir_inn":
			return "Simone_de_Beauvoir"
		"sisyphus":
			return "Sisyphus"
		_:
			return ""
