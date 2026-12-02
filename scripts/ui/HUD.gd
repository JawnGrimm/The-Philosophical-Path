extends Control
@onready var status_label: Label = $TopBar/Margin/StatusLabel
@onready var notice_panel: PanelContainer = $NoticePanel
@onready var notice_label: Label = $NoticePanel/Margin/NoticeLabel
@onready var prompt_panel: PanelContainer = $PromptPanel
@onready var prompt_label: Label = $PromptPanel/Margin/PromptLabel
var _notice_timer := 0.0
func _ready() -> void:
	notice_panel.visible = false
	prompt_panel.visible = false
	GameState.day_advanced.connect(_refresh_status_int)
	GameState.coins_changed.connect(_refresh_status_int)
	GameState.journal_updated.connect(_refresh_status)
	_refresh_status()
func _process(delta: float) -> void:
	if _notice_timer > 0.0:
		_notice_timer -= delta
		if _notice_timer <= 0.0:
			notice_panel.visible = false
func _refresh_status_int(_unused: int) -> void:
	_refresh_status()
func _refresh_status() -> void:
	var journal_text := "Journal: Yes" if GameState.has_travel_journal else "Journal: No"
	var pass_text := " | Ethics Pass: %s" % GameState.ethics_pass_state if GameState.ethics_pass_state != "none" else ""
	status_label.text = "Day %d  |  %d Coins  |  %s%s" % [GameState.day_count, GameState.coins, journal_text, pass_text]
func set_prompt_target(target: Interactable) -> void:
	prompt_panel.visible = target != null
	if target != null:
		prompt_label.text = "[E / Space] %s" % target.prompt_text
func show_notice(message: String) -> void:
	notice_label.text = message
	notice_panel.visible = true
	_notice_timer = 4.2
