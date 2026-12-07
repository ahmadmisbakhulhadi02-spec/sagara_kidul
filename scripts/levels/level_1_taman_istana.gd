extends Node2D
## Level 1: Taman Istana (Versi Alpha - Minggu 3).
## Menggunakan ScoreManager terpusat, Pengantar Awal Level, Kartu Info Tanaman,
## Achievement Kepingan Cerita 1/3, dan Layar Selesai Level sesuai GDD.

var active_plant: PlantSpot = null

@onready var player: Player = $Player
@onready var plants_container: Node2D = $Plants
@onready var hazards_container: Node2D = $Hazards
@onready var gameplay_overlay: GameplayOverlay = $GameplayOverlay

# Node HUD
@onready var mission_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/MissionLabel
@onready var score_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/ScoreLabel
@onready var hint_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/HintButton
@onready var pause_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/PauseButton
@onready var feedback_label: Label = $HUD/FeedbackBar/FeedbackMargin/FeedbackLabel

# Node Pengantar Awal Level
@onready var intro_panel: PanelContainer = $HUD/IntroCenter/IntroPanel
@onready var intro_start_button: Button = $HUD/IntroCenter/IntroPanel/IntroMargin/IntroVBox/IntroStartButton

# Node Pop-up Kartu Info Tanaman
@onready var plant_card_panel: PanelContainer = $HUD/PlantCardCenter/PlantCard
@onready var card_title_label: Label = $HUD/PlantCardCenter/PlantCard/CardMargin/CardVBox/CardTitleLabel
@onready var card_desc_label: Label = $HUD/PlantCardCenter/PlantCard/CardMargin/CardVBox/CardDescLabel
@onready var take_button: Button = $HUD/PlantCardCenter/PlantCard/CardMargin/CardVBox/CardButtons/TakeButton
@onready var skip_button: Button = $HUD/PlantCardCenter/PlantCard/CardMargin/CardVBox/CardButtons/SkipButton

# Node Pop-up Achievement Kepingan Cerita (Tahap A)
@onready var achievement_panel: PanelContainer = $HUD/AchievementCenter/AchievementPanel
@onready var read_story_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/ReadStoryButton
@onready var achievement_next_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/NextButton

# Node Panel Selesai Level (Tahap B)
@onready var finish_panel: PanelContainer = $HUD/FinishCenter/FinishPanel
@onready var finish_summary_label: Label = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishSummaryLabel
@onready var replay_button: Button = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishButtons/ReplayButton
@onready var finish_map_button: Button = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishButtons/FinishMenuButton


func _ready() -> void:
	GameManager.current_level_id = 1
	ScoreManager.reset_level_score()
	player.set_camera_limits(0, 0, 2560, 1600)

	# Tampilkan Pengantar Awal Level terlebih dahulu.
	player.can_move = false
	intro_panel.visible = true
	plant_card_panel.visible = false
	achievement_panel.visible = false
	finish_panel.visible = false

	for child in plants_container.get_children():
		if child is PlantSpot:
			child.plant_interacted.connect(_on_plant_interacted)

	for child in hazards_container.get_children():
		if child is HazardBush:
			child.hazard_hit.connect(_on_hazard_hit)

	intro_start_button.pressed.connect(_on_intro_start_pressed)
	take_button.pressed.connect(_on_take_button_pressed)
	skip_button.pressed.connect(_on_skip_button_pressed)
	hint_button.pressed.connect(func() -> void: gameplay_overlay.open_hint())
	pause_button.pressed.connect(func() -> void: gameplay_overlay.open_pause())
	read_story_button.pressed.connect(_on_read_story_pressed)
	achievement_next_button.pressed.connect(_on_achievement_next_pressed)
	replay_button.pressed.connect(_on_replay_pressed)
	finish_map_button.pressed.connect(_on_back_map_pressed)

	_update_hud()
	_show_feedback("Amati tanaman di taman istana. Cari 4 tanaman herbal kulit!", Color(0.9, 0.96, 0.98, 1))


func _on_intro_start_pressed() -> void:
	AudioManager.play_sfx("click")
	intro_panel.visible = false
	player.can_move = true


func _on_plant_interacted(plant: PlantSpot) -> void:
	if intro_panel.visible or plant_card_panel.visible or achievement_panel.visible or finish_panel.visible:
		return

	AudioManager.play_sfx("click")
	active_plant = plant
	player.can_move = false
	card_title_label.text = plant.plant_name
	card_desc_label.text = plant.plant_description
	plant_card_panel.visible = true


func _on_take_button_pressed() -> void:
	if active_plant == null:
		return

	if active_plant.is_skin_herbal:
		var claimed: bool = ScoreManager.add_correct_point(active_plant.name)
		if claimed:
			AudioManager.play_sfx("correct")
			active_plant.mark_as_collected()
			_show_feedback("BENAR (+25): " + active_plant.feedback_correct, Color(0.58, 0.95, 0.68, 1))
	else:
		AudioManager.play_sfx("wrong")
		active_plant.reveal_name()
		ScoreManager.add_wrong_choice_penalty()
		_show_feedback("SALAH PILIH (-15): " + active_plant.feedback_wrong, Color(1.0, 0.72, 0.52, 1))

	_close_plant_card()
	_update_hud()

	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		_complete_level()


func _on_skip_button_pressed() -> void:
	AudioManager.play_sfx("click")
	if active_plant != null:
		active_plant.reveal_name()
		_show_feedback("Kamu melewati " + active_plant.plant_name + ". Lanjutkan menjelajah taman.", Color(0.86, 0.92, 0.96, 1))
	_close_plant_card()


func _on_hazard_hit(warning_message: String) -> void:
	if intro_panel.visible or achievement_panel.visible or finish_panel.visible:
		return

	AudioManager.play_sfx("hazard")
	ScoreManager.add_hazard_penalty()
	_update_hud()
	_show_feedback(warning_message, Color(1.0, 0.62, 0.56, 1))


func _close_plant_card() -> void:
	active_plant = null
	plant_card_panel.visible = false
	if not achievement_panel.visible and not finish_panel.visible:
		player.can_move = true


func _update_hud() -> void:
	mission_label.text = "Level 1: Taman Istana  |  Herbal: %d/%d" % [ScoreManager.get_claimed_count(), ScoreManager.MAX_CORRECT_POINTS]
	score_label.text = "Skor: %d" % ScoreManager.get_final_score()


func _show_feedback(message: String, text_color: Color) -> void:
	feedback_label.text = message
	feedback_label.add_theme_color_override("font_color", text_color)


func _complete_level() -> void:
	player.can_move = false
	var final_score: int = ScoreManager.get_final_score()
	var stars: int = ScoreManager.get_stars()
	GameManager.complete_level(1, final_score, stars)

	finish_summary_label.text = (
		"Semua 4 tanaman herbal kulit berhasil dikumpulkan!\n\n"
		+ "Skor Akhir: %d\n" % final_score
		+ "Pencapaian: %s\n\n" % ScoreManager.get_stars_text(stars)
		+ "Level 2 (Labirin Tengah Hutan) sekarang terbuka di Peta Level!"
	)
	# Tahap A: Tampilkan Achievement Kepingan Cerita 1/3 Terbuka!
	AudioManager.play_sfx("achievement")
	achievement_panel.visible = true


func _on_read_story_pressed() -> void:
	GameManager.go_to_scene("res://scenes/ui/story_collection.tscn")


func _on_achievement_next_pressed() -> void:
	achievement_panel.visible = false
	finish_panel.visible = true


func _on_replay_pressed() -> void:
	get_tree().reload_current_scene()


func _on_back_map_pressed() -> void:
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")
