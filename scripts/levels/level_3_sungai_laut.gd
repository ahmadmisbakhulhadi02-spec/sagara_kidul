extends Node2D
## Level 3: Sungai Menuju Laut (6400 x 6400 px, Upgrade Penuh sesuai GDD & sketsa peta):
## - 4 percabangan benar (+25 masing-masing):
##   (1) Arah aliran air beriak ke tempat lebih rendah (setelah Jembatan Batu 1)
##   (2) Aliran utama sungai bergerak ke Timur (setelah Jembatan Batu 2)
##   (3) Pohon bakau di muara sungai (setelah Jembatan Batu 3)
##   (4) Pasir emas & pohon kelapa di Pantai Selatan (garis finis)
## - 5 cabang rawa diam keruh (-15 + feedback alasan + fade auto-return ke persimpangan).
## - 25 rintangan tumbuhan liar zig-zag (-10, cooldown 1.5s) + 7 genangan lumpur licin (memperlambat gerak).
## - Alur lengkap: Motion Komik Pembukaan (1P) -> Gameplay -> Motion Komik Akhir Kesembuhan (2P)
##   -> Achievement Kepingan Cerita 3/3 (tombol Putar Motion Komik 5P) -> Layar Selesai.

var current_comic_mode: String = ""
var triggered_hint_zones: Array[String] = []
var banner_tween: Tween = null

@onready var river_map_visuals: Node2D = $MapLayers/RiverMapVisuals
@onready var walls_body: StaticBody2D = $Walls

@onready var player: Player = $WorldYSort/Player
@onready var checkpoints_container: Node2D = $WorldYSort/Checkpoints
@onready var hazards_container: Node2D = $WorldYSort/Hazards
@onready var hint_zones_container: Node2D = $HintZones
@onready var gameplay_overlay: GameplayOverlay = $GameplayOverlay
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer
@onready var onboarding_hud: OnboardingHUD = $OnboardingHUD

@onready var mission_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/MissionLabel
@onready var score_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/ScoreLabel
@onready var hint_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/HintButton
@onready var pause_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/PauseButton
@onready var feedback_label: Label = $HUD/FeedbackBar/FeedbackMargin/FeedbackLabel

@onready var hint_banner: PanelContainer = $HUD/HintBannerWrap/HintBanner
@onready var hint_banner_label: Label = $HUD/HintBannerWrap/HintBanner/Margin/BannerLabel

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
	player.set_camera_limits(0, 0, 6400, 6400)

	river_map_visuals.populate_wall_collisions(walls_body)

	player.can_move = false
	hint_banner.visible = false
	hint_banner.modulate.a = 0.0
	achievement_panel.visible = false
	finish_panel.visible = false

	onboarding_hud.require_interact_to_hide_tooltip = false
	onboarding_hud.set_controls_hint("Kontrol: WASD / Panah = Jalan\nSeberangi jembatan batu, hindari lumpur & rawa diam!")

	for child in checkpoints_container.get_children():
		if child is CheckpointZone:
			child.zone_triggered.connect(_on_zone_triggered)

	for child in hazards_container.get_children():
		if child is ForestHazard:
			child.hazard_hit.connect(_on_hazard_hit)

	for hz in hint_zones_container.get_children():
		if hz is Area2D:
			hz.body_entered.connect(_on_hint_zone_entered.bind(hz))

	motion_comic.comic_finished.connect(_on_comic_finished)
	hint_button.pressed.connect(func() -> void: gameplay_overlay.open_hint())
	pause_button.pressed.connect(func() -> void: gameplay_overlay.open_pause())
	read_story_button.pressed.connect(_on_read_story_pressed)
	achievement_next_button.pressed.connect(_on_achievement_next_pressed)
	replay_button.pressed.connect(func() -> void: get_tree().reload_current_scene())
	finish_map_button.pressed.connect(_on_back_map_pressed)

	_update_hud()
	_show_feedback("Ikuti arah riak aliran sungai dan seberangi jembatan batu menuju Pantai Selatan!", Color(0.9, 0.96, 0.98, 1))

	current_comic_mode = "intro"
	motion_comic.play_comic("LEVEL 3 — SUNGAI MENUJU LAUT", GameManager.get_level3_intro_comic(), "Susuri Sungai")


func _is_any_modal_open() -> bool:
	return current_comic_mode != "" or achievement_panel.visible or finish_panel.visible


func _on_comic_finished() -> void:
	var finished_mode: String = current_comic_mode
	current_comic_mode = ""
	if finished_mode == "intro":
		player.can_move = true
		_show_one_shot_banner("Amati arah riak aliran sungai dan seberangi jembatan batu menuju Pantai Selatan!", 4.0)
	elif finished_mode == "ending":
		AudioManager.play_sfx("achievement")
		achievement_panel.visible = true
	elif finished_mode == "story_3":
		finish_panel.visible = true


func _on_hint_zone_entered(body: Node, zone_area: Area2D) -> void:
	if not (body is Player) or _is_any_modal_open():
		return
	var hz_name: String = zone_area.name
	if hz_name in triggered_hint_zones:
		return

	triggered_hint_zones.append(hz_name)
	match hz_name:
		"HintIntersection1":
			_show_one_shot_banner("Air sungai selalu mengalir dari tempat tinggi ke tempat yang lebih rendah—ikuti arah arusnya!", 4.2)
		"HintIntersection2":
			_show_one_shot_banner("Hati-hati, air yang diam dan keruh adalah rawa. Pilih aliran sungai utama yang terus mengalir.", 4.2)
		"HintIntersection3":
			_show_one_shot_banner("Lihat deretan pohon bakau itu! Pohon bakau tumbuh di dekat muara menuju laut.", 4.2)
		"HintIntersection4":
			_show_one_shot_banner("Tanah mulai berpasir dan ada pohon kelapa—Pantai Selatan sudah di depan mata!", 4.2)


func _show_one_shot_banner(text_msg: String, hold_seconds: float = 3.8) -> void:
	hint_banner_label.text = text_msg
	hint_banner.visible = true
	if banner_tween != null and banner_tween.is_running():
		banner_tween.kill()
	hint_banner.modulate.a = 0.0
	banner_tween = create_tween()
	banner_tween.tween_property(hint_banner, "modulate:a", 1.0, 0.25)
	banner_tween.tween_interval(hold_seconds)
	banner_tween.tween_property(hint_banner, "modulate:a", 0.0, 0.45)
	banner_tween.tween_callback(func() -> void: hint_banner.visible = false)


func _on_zone_triggered(zone: CheckpointZone) -> void:
	if _is_any_modal_open():
		return

	match zone.zone_type:
		"correct_branch":
			if ScoreManager.add_correct_point(zone.zone_id):
				AudioManager.play_sfx("correct")
				zone.mark_completed()
				_spawn_floating_text(zone.global_position + Vector2(0, -55), "+25", Color(0.45, 1.0, 0.58, 1))
				_show_feedback("TEPAT (+25): " + zone.feedback_message, Color(0.58, 0.95, 0.68, 1))
		"dead_end":
			AudioManager.play_sfx("wrong")
			player.shake_camera(6.0, 0.2)
			ScoreManager.add_wrong_choice_penalty()
			_spawn_floating_text(player.global_position + Vector2(0, -55), "-15", Color(1.0, 0.62, 0.35, 1))
			_show_one_shot_banner("Ups, ini rawa air diam! Pilih aliran sungai yang mengalir.", 3.6)
			_show_feedback("CABANG SALAH (-15): " + zone.feedback_message, Color(1.0, 0.72, 0.52, 1))
			if zone.return_position != Vector2.ZERO:
				gameplay_overlay.play_brief_fade(func() -> void:
					player.set_speed_multiplier(1.0)
					player.global_position = zone.return_position
				)

	_update_hud()

	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		_complete_level()


func _on_hazard_hit(warning_message: String, hit_position: Vector2 = Vector2.ZERO) -> void:
	if _is_any_modal_open():
		return

	AudioManager.play_sfx("hazard")
	ScoreManager.add_hazard_penalty()
	_update_hud()
	_show_feedback(warning_message, Color(1.0, 0.62, 0.56, 1))
	var spawn_pos: Vector2 = hit_position if hit_position != Vector2.ZERO else player.global_position + Vector2(0, -50)
	_spawn_floating_text(spawn_pos, "-10", Color(1.0, 0.38, 0.38, 1))


func _spawn_floating_text(world_pos: Vector2, text_value: String, color: Color) -> void:
	var label := Label.new()
	label.text = text_value
	label.z_index = 50
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05, 1))
	label.add_theme_constant_override("outline_size", 6)
	label.global_position = world_pos - Vector2(28, 16)
	add_child(label)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(label, "global_position:y", label.global_position.y - 54.0, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.95)
	await tween.finished
	label.queue_free()


func _update_hud() -> void:
	var count: int = ScoreManager.get_claimed_count()
	mission_label.text = "Level 3: Sungai ke Laut  |  Menuju Laut: %d/%d" % [count, ScoreManager.MAX_CORRECT_POINTS]
	score_label.text = "Skor: %d" % ScoreManager.get_final_score()

	match count:
		0:
			onboarding_hud.set_mission("MISI: IKUTI ARUS SUNGAI", "Seberangi jembatan batu & ikuti aliran air beriak (0/4).")
		1:
			onboarding_hud.set_mission("MISI: CARI ALIRAN UTAMA", "Hindari cabang rawa diam yang keruh & seberangi jembatan kedua (1/4).")
		2:
			onboarding_hud.set_mission("MISI: MENUJU MUARA BAKAU", "Susuri aliran utama ke Timur lalu cari deretan pohon bakau di muara (2/4).")
		3:
			onboarding_hud.set_mission("MISI: TIBA DI PANTAI SELATAN", "Ikuti tanah berpasir dan pohon kelapa menuju ombak Pantai Selatan (3/4).")
		_:
			onboarding_hud.set_mission("MISI SELESAI!", "Putri Kadita telah tiba di Pantai Selatan (4/4)!")


func _show_feedback(message: String, text_color: Color) -> void:
	feedback_label.text = message
	feedback_label.add_theme_color_override("font_color", text_color)


func _complete_level() -> void:
	player.can_move = false
	player.set_speed_multiplier(1.0)
	var final_score: int = ScoreManager.get_final_score()
	var stars: int = ScoreManager.get_stars()
	GameManager.complete_level(3, final_score, stars)

	finish_summary_label.text = (
		"Selamat! Kamu menyelesaikan seluruh petualangan Sagara Kidul hingga Pantai Selatan!\n\n"
		+ "Skor Akhir Level 3: %d\n" % final_score
		+ "Pencapaian: %s\n\n" % ScoreManager.get_stars_text(stars)
		+ "Seluruh 3 Kepingan Cerita rakyat kini dapat diputar kembali kapan saja di menu Koleksi Cerita."
	)
	# Khusus Level 3 (GDD Bagian 2.3 & 4.2): Putar Motion Komik Akhir (2 Panel Kesembuhan Kadita) dulu!
	current_comic_mode = "ending"
	motion_comic.play_comic("AKHIR PERJALANAN — KESEMBUHAN PUTRI KADITA", GameManager.get_level3_ending_comic(), "Buka Kepingan Cerita 3/3")


func _on_read_story_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	current_comic_mode = "story_3"
	motion_comic.play_comic("KEPINGAN CERITA 3/3 — LAHIRNYA NYI RARA KIDUL", GameManager.get_story_comic_panels(3), "Selesai Menonton")


func _on_achievement_next_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	finish_panel.visible = true


func _on_back_map_pressed() -> void:
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")
