extends Node2D
## Level 3: Sungai Menuju Laut (Versi Alpha - Minggu 3).
## Sesuai GDD:
## - 4 percabangan benar menuju Pantai Selatan (4 x +25):
##   (1) air beriak ke tempat lebih rendah, (2) aliran utama sungai,
##   (3) pohon bakau di muara, (4) pasir pantai & pohon kelapa.
## - Rawa buntu / cabang salah: -15 + feedback alasan + kembali ke persimpangan.
## - Rintangan tepi sungai: Daun Jelatang, Pohon Rengas, Sulur Rotan Berduri (-10).
## - Akhir Level 3: Potongan singkat kesembuhan Kadita -> Achievement 3/3 -> Layar Selesai.

@onready var player: Player = $Player
@onready var checkpoints_container: Node2D = $Checkpoints
@onready var hazards_container: Node2D = $Hazards
@onready var ripple_streaks: Node2D = $CoastBackground/RippleStreaks
@onready var gameplay_overlay: GameplayOverlay = $GameplayOverlay

var ripple_time: float = 0.0

@onready var mission_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/MissionLabel
@onready var score_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/ScoreLabel
@onready var hint_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/HintButton
@onready var pause_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/PauseButton
@onready var feedback_label: Label = $HUD/FeedbackBar/FeedbackMargin/FeedbackLabel

@onready var intro_panel: PanelContainer = $HUD/IntroCenter/IntroPanel
@onready var intro_start_button: Button = $HUD/IntroCenter/IntroPanel/Margin/VBox/StartButton

# Potongan singkat kesembuhan Kadita (khusus akhir Level 3 sesuai GDD Bagian 2.3 & 4.2)
@onready var ending_panel: PanelContainer = $HUD/EndingCenter/EndingPanel
@onready var ending_next_button: Button = $HUD/EndingCenter/EndingPanel/Margin/VBox/NextButton

@onready var achievement_panel: PanelContainer = $HUD/AchievementCenter/AchievementPanel
@onready var read_story_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/ReadStoryButton
@onready var achievement_next_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/NextButton

@onready var finish_panel: PanelContainer = $HUD/FinishCenter/FinishPanel
@onready var finish_summary_label: Label = $HUD/FinishCenter/FinishPanel/Margin/VBox/SummaryLabel
@onready var replay_button: Button = $HUD/FinishCenter/FinishPanel/Margin/VBox/Buttons/ReplayButton
@onready var finish_map_button: Button = $HUD/FinishCenter/FinishPanel/Margin/VBox/Buttons/MapButton


func _ready() -> void:
	GameManager.current_level_id = 3
	ScoreManager.reset_level_score()
	player.set_camera_limits(0, 0, 3200, 1800)

	player.can_move = false
	intro_panel.visible = true
	ending_panel.visible = false
	achievement_panel.visible = false
	finish_panel.visible = false

	for child in checkpoints_container.get_children():
		if child is CheckpointZone:
			child.zone_triggered.connect(_on_zone_triggered)

	for child in hazards_container.get_children():
		if child is HazardBush:
			child.hazard_hit.connect(_on_hazard_hit)

	intro_start_button.pressed.connect(_on_intro_start_pressed)
	hint_button.pressed.connect(func() -> void: gameplay_overlay.open_hint())
	pause_button.pressed.connect(func() -> void: gameplay_overlay.open_pause())
	ending_next_button.pressed.connect(_on_ending_next_pressed)
	read_story_button.pressed.connect(func() -> void: GameManager.go_to_scene("res://scenes/ui/story_collection.tscn"))
	achievement_next_button.pressed.connect(_on_achievement_next_pressed)
	replay_button.pressed.connect(func() -> void: get_tree().reload_current_scene())
	finish_map_button.pressed.connect(_on_back_map_pressed)

	_update_hud()
	_show_feedback("Ikuti arah riak aliran sungai dan kenali tanda ekosistem muara menuju Pantai Selatan!", Color(0.9, 0.96, 0.98, 1))


func _process(delta: float) -> void:
	# Gerakkan tanda riak air secara halus agar pemain bisa mengamati arah aliran sungai.
	if ripple_streaks != null:
		ripple_time += delta * 2.4
		ripple_streaks.position.x = sin(ripple_time) * 10.0


func _on_intro_start_pressed() -> void:
	AudioManager.play_sfx("click")
	intro_panel.visible = false
	player.can_move = true


func _on_zone_triggered(zone: CheckpointZone) -> void:
	if intro_panel.visible or ending_panel.visible or achievement_panel.visible or finish_panel.visible:
		return

	match zone.zone_type:
		"correct_branch":
			if ScoreManager.add_correct_point(zone.zone_id):
				AudioManager.play_sfx("correct")
				zone.mark_completed()
				_show_feedback("TEPAT (+25): " + zone.feedback_message, Color(0.58, 0.95, 0.68, 1))
		"dead_end":
			AudioManager.play_sfx("wrong")
			ScoreManager.add_wrong_choice_penalty()
			_show_feedback("CABANG SALAH (-15): " + zone.feedback_message, Color(1.0, 0.72, 0.52, 1))
			if zone.return_position != Vector2.ZERO:
				gameplay_overlay.play_brief_fade(func() -> void: player.global_position = zone.return_position)

	_update_hud()

	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		_complete_level()


func _on_hazard_hit(warning_message: String, _hit_position: Vector2 = Vector2.ZERO) -> void:
	if intro_panel.visible or ending_panel.visible or achievement_panel.visible or finish_panel.visible:
		return

	AudioManager.play_sfx("hazard")
	ScoreManager.add_hazard_penalty()
	_update_hud()
	_show_feedback(warning_message, Color(1.0, 0.62, 0.56, 1))


func _update_hud() -> void:
	mission_label.text = "Level 3: Sungai ke Laut  |  Menuju Laut: %d/%d" % [ScoreManager.get_claimed_count(), ScoreManager.MAX_CORRECT_POINTS]
	score_label.text = "Skor: %d" % ScoreManager.get_final_score()


func _show_feedback(message: String, text_color: Color) -> void:
	feedback_label.text = message
	feedback_label.add_theme_color_override("font_color", text_color)


func _complete_level() -> void:
	player.can_move = false
	var final_score: int = ScoreManager.get_final_score()
	var stars: int = ScoreManager.get_stars()
	GameManager.complete_level(3, final_score, stars)

	finish_summary_label.text = (
		"Selamat! Kamu menyelesaikan seluruh petualangan Sagara Kidul hingga Pantai Selatan!\n\n"
		+ "Skor Akhir Level 3: %d\n" % final_score
		+ "Pencapaian: %s\n\n" % ScoreManager.get_stars_text(stars)
		+ "Seluruh 3 Kepingan Cerita rakyat kini dapat dibaca di menu Koleksi Cerita."
	)
	# Khusus Level 3: Tampilkan potongan singkat kesembuhan Kadita terlebih dahulu.
	AudioManager.play_sfx("achievement")
	ending_panel.visible = true


func _on_ending_next_pressed() -> void:
	ending_panel.visible = false
	achievement_panel.visible = true


func _on_achievement_next_pressed() -> void:
	achievement_panel.visible = false
	finish_panel.visible = true


func _on_back_map_pressed() -> void:
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")
