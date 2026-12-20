extends Node2D
## Level 2: Labirin Tengah Hutan (6720 x 5670, Koridor 140 px, Upgrade Penuh):
## - Fase 1 (Pra-Gua): Efek kabut lembut (jarak pandang terbatas), 3 cabang palsu buntu sebelum Gua,
##   dan Gerbang Akar Raksasa memblokir penuh jalur selatan.
## - Saat Gua Pertapaan ditemukan (+25): Kabut memudar terang, HUD Kompas (S) aktif, Gerbang Akar terbuka.
## - Fase 2 (Pasca-Gua): Labirin lebih rumit (5 cabang buntu panjang) + 22 rintangan statis zig-zag
##   + Batu Berlumut hanya di pintu masuk jalur benar menuju Sungai pojok kiri bawah.

var has_found_cave: bool = false
var current_comic_mode: String = ""
var last_earned_stars: int = 0
var star_reward_display: StarRewardDisplay = null
var triggered_hint_zones: Array[String] = []
var banner_tween: Tween = null
var gate_warning_cooldown: bool = false

@onready var forest_map_visuals: Node2D = $MapLayers/ForestMapVisuals
@onready var walls_body: StaticBody2D = $Walls
@onready var south_gate_lock: Node2D = $SouthGateLock
@onready var south_gate_col: CollisionShape2D = $SouthGateLock/GateBody/GateCollider
@onready var south_gate_warning: Area2D = $SouthGateLock/GateWarningArea
@onready var fog_overlay: TextureRect = $FogOfWarLayer/FogOverlay

@onready var player: Player = $WorldYSort/Player
@onready var checkpoints_container: Node2D = $WorldYSort/Checkpoints
@onready var hazards_container: Node2D = $WorldYSort/Hazards
@onready var spore_clouds_container: Node2D = $WorldYSort/SporeClouds
@onready var hint_zones_container: Node2D = $HintZones
@onready var gameplay_overlay: GameplayOverlay = $GameplayOverlay
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer
@onready var onboarding_hud: OnboardingHUD = $OnboardingHUD

@onready var mission_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/MissionLabel
@onready var score_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/ScoreLabel
@onready var hint_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/HintButton
@onready var pause_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/PauseButton

@onready var hint_banner: PanelContainer = $HUD/HintBannerWrap/HintBanner
@onready var hint_banner_label: Label = $HUD/HintBannerWrap/HintBanner/Margin/BannerLabel

@onready var compass_box: Control = $HUD/CompassBox
@onready var compass_dial: CompassDial = $HUD/CompassBox/CompassDial

@onready var achievement_panel: PanelContainer = $HUD/AchievementCenter/AchievementPanel
@onready var read_story_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/ReadStoryButton
@onready var achievement_next_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/NextButton

@onready var finish_panel: PanelContainer = $HUD/FinishCenter/FinishPanel
@onready var finish_summary_label: Label = $HUD/FinishCenter/FinishPanel/Margin/VBox/SummaryLabel
@onready var replay_button: Button = $HUD/FinishCenter/FinishPanel/Margin/VBox/Buttons/ReplayButton
@onready var finish_map_button: Button = $HUD/FinishCenter/FinishPanel/Margin/VBox/Buttons/MapButton
@onready var next_level_button: Button = $HUD/FinishCenter/FinishPanel/Margin/VBox/Buttons/NextLevelButton


func _ready() -> void:
	GameManager.current_level_id = 2
	ScoreManager.reset_level_score()
	player.set_camera_limits(0, 0, 6720, 5670)

	forest_map_visuals.populate_wall_collisions(walls_body)
	forest_map_visuals.populate_ysort_props($WorldYSort)
	_setup_finish_stars()
	InGameUIStyler.apply_to_level_hud($HUD, self)

	player.can_move = false
	compass_box.visible = false
	fog_overlay.visible = true
	fog_overlay.modulate.a = 0.84
	hint_banner.visible = false
	hint_banner.modulate.a = 0.0
	achievement_panel.visible = false
	finish_panel.visible = false

	onboarding_hud.require_interact_to_hide_tooltip = false
	onboarding_hud.set_controls_hint("Kontrol: WASD / Panah = Jalan\nHindari tanaman berbahaya & jalan buntu!")

	south_gate_warning.body_entered.connect(_on_south_gate_warning_entered)

	for child in checkpoints_container.get_children():
		if child is CheckpointZone:
			child.zone_triggered.connect(_on_zone_triggered)

	for child in hazards_container.get_children():
		if child is ForestHazard:
			child.hazard_hit.connect(_on_hazard_hit)

	for child in spore_clouds_container.get_children():
		if child is SporeCloud:
			child.hazard_hit.connect(_on_hazard_hit)

	for hz in hint_zones_container.get_children():
		if hz is Area2D:
			hz.body_entered.connect(_on_hint_zone_entered.bind(hz))

	motion_comic.comic_finished.connect(_on_comic_finished)
	hint_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("page_turn")
		gameplay_overlay.open_hint()
	)
	pause_button.pressed.connect(func() -> void: gameplay_overlay.open_pause())
	read_story_button.pressed.connect(_on_read_story_pressed)
	achievement_next_button.pressed.connect(_on_achievement_next_pressed)
	replay_button.pressed.connect(func() -> void: get_tree().reload_current_scene())
	finish_map_button.pressed.connect(_on_back_map_pressed)
	next_level_button.pressed.connect(_on_next_level_pressed)

	_update_hud()
	_show_feedback("Hutan berkabut! Jelajahi jalur utara-barat untuk menemukan Gua Pertapaan dulu.", Color(0.9, 0.96, 0.98, 1))

	current_comic_mode = "intro"
	motion_comic.play_comic("LEVEL 2 — LABIRIN TENGAH HUTAN", GameManager.get_level2_intro_comic(), "Masuki Hutan")


func _process(delta: float) -> void:
	if has_found_cave and compass_box.visible:
		_update_dynamic_compass(delta)


func _update_dynamic_compass(delta: float) -> void:
	# Kompas murni menunjukkan arah mata angin gerak Kadita (BUKAN menunjuk arah jalan keluar!).
	var move_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var heading_angle: float = PI * 0.5 # Default Selatan (bawah)
	if move_vec.length() > 0.1:
		heading_angle = move_vec.angle()
	else:
		match player.last_direction:
			"belakang":
				heading_angle = -PI * 0.5
			"depan":
				heading_angle = PI * 0.5
			"kiri":
				heading_angle = PI
			"kanan":
				heading_angle = 0.0

	var target_needle: float = heading_angle + PI * 0.5
	compass_dial.set_needle_angle(lerp_angle(compass_dial.needle_angle, target_needle, delta * 9.0))


func _angle_to_cardinal_label(rad: float) -> String:
	var deg: float = rad_to_deg(rad)
	if deg >= -22.5 and deg < 22.5:
		return "Timur →"
	elif deg >= 22.5 and deg < 67.5:
		return "Tenggara ↘"
	elif deg >= 67.5 and deg < 112.5:
		return "Selatan ↓"
	elif deg >= 112.5 and deg < 157.5:
		return "Barat Daya ↙"
	elif deg >= 157.5 or deg < -157.5:
		return "Barat ←"
	elif deg >= -157.5 and deg < -112.5:
		return "Barat Laut ↖"
	elif deg >= -112.5 and deg < -67.5:
		return "Utara ↑"
	return "Timur Laut ↗"


func _get_next_unclaimed_checkpoint() -> CheckpointZone:
	var order: Array[String] = ["Branch1Correct", "Branch2Correct", "Branch3River"]
	for node_name in order:
		var z := checkpoints_container.get_node_or_null(node_name)
		if z is CheckpointZone and not z.is_completed:
			return z
	return null


func _is_any_modal_open() -> bool:
	return current_comic_mode != "" or achievement_panel.visible or finish_panel.visible


func _on_comic_finished() -> void:
	var finished_mode: String = current_comic_mode
	current_comic_mode = ""
	if finished_mode == "intro":
		player.can_move = true
		AudioManager.play_bgm_key("level1_2")
		_show_one_shot_banner("Hutan ini berkabut dan lebat... aku harus mencari Gua Pertapaan terlebih dahulu.", 4.2)
	elif finished_mode == "story_2":
		_show_finish_panel()


func _on_south_gate_warning_entered(body: Node) -> void:
	if not (body is Player) or has_found_cave or gate_warning_cooldown:
		return

	gate_warning_cooldown = true
	AudioManager.play_sfx("wrong")
	_show_one_shot_banner("Cari Gua terlebih dahulu untuk mendapatkan petunjuk arah!", 3.5)
	_show_feedback("Gerbang Akar terkunci! Cari Gua terlebih dahulu untuk mendapatkan petunjuk arah!", Color(1.0, 0.88, 0.48, 1))
	await get_tree().create_timer(2.0).timeout
	gate_warning_cooldown = false


func _unlock_south_gate_and_clear_fog() -> void:
	south_gate_col.set_deferred("disabled", true)
	var gate_tween := create_tween()
	gate_tween.tween_property(south_gate_lock, "modulate:a", 0.0, 0.55)
	gate_tween.tween_callback(func() -> void: south_gate_lock.visible = false)

	# Hilangkan kabut hutan secara halus setelah Gua Pertapaan ditemukan.
	var fog_tween := create_tween()
	fog_tween.tween_property(fog_overlay, "modulate:a", 0.0, 1.2).set_trans(Tween.TRANS_SINE)
	fog_tween.tween_callback(func() -> void: fog_overlay.visible = false)


func _on_hint_zone_entered(body: Node, zone_area: Area2D) -> void:
	if not (body is Player) or _is_any_modal_open() or not has_found_cave:
		return
	var hz_name: String = zone_area.name
	if hz_name in triggered_hint_zones:
		return

	triggered_hint_zones.append(hz_name)
	match hz_name:
		"HintIntersection1":
			_show_one_shot_banner("Di persimpangan ini ada tanda alam yang berbeda... aku harus memperhatikannya baik-baik.", 4.0)
		"HintIntersection2":
			_show_one_shot_banner("Jarum kompas mulai bereaksi. Sebaiknya aku teliti memilih jalur agar tidak masuk lorong buntu.", 4.0)
		"HintIntersection3":
			_show_one_shot_banner("Suara gemericik air sudah mulai terdengar! Tepi sungai pasti sudah dekat.", 4.0)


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

	if zone.requires_cave and not has_found_cave:
		AudioManager.play_sfx("wrong")
		_show_one_shot_banner("Cari Gua terlebih dahulu untuk mendapatkan petunjuk arah!", 3.5)
		return

	match zone.zone_type:
		"cave":
			if ScoreManager.add_correct_point(zone.zone_id):
				AudioManager.play_sfx("cave_whisper")
				AudioManager.play_voice("bisikan_gua")
				has_found_cave = true
				zone.mark_completed()
				_unlock_south_gate_and_clear_fog()
				_activate_compass_hud()
				_spawn_floating_text(zone.global_position + Vector2(0, -55), "+25", Color(0.45, 1.0, 0.58, 1))
				_show_feedback("Gua ditemukan (+25)! Kabut menghilang, Kompas aktif, dan Gerbang Akar terbuka!", Color(0.58, 0.95, 0.68, 1))
				_show_one_shot_banner("Bisikan Gaib: \"Pergilah ke Selatan, di sana kau akan sembuh dari luka-lukamu.\"", 3.6)
				await get_tree().create_timer(3.9).timeout
				if is_inside_tree() and not _is_any_modal_open():
					_show_one_shot_banner("Gerbang Akar ke Selatan kini terbuka! Ikuti Kompas (S) dan Batu Berlumut.", 3.8)
		"correct_branch":
			if ScoreManager.add_correct_point(zone.zone_id):
				AudioManager.play_sfx("correct")
				zone.mark_completed()
				_spawn_floating_text(zone.global_position + Vector2(0, -55), "+25", Color(0.45, 1.0, 0.58, 1))
				_show_feedback("Jalur Benar (+25): " + zone.feedback_message, Color(0.58, 0.95, 0.68, 1))
		"dead_end":
			AudioManager.play_sfx("wrong")
			player.shake_camera(6.0, 0.2)
			ScoreManager.add_wrong_choice_penalty()
			_spawn_floating_text(player.global_position + Vector2(0, -55), "-15", Color(1.0, 0.62, 0.35, 1))
			var msg: String = "Jalan buntu! Cari jalur lain menuju Gua Pertapaan." if not has_found_cave else "Jalan buntu! Perhatikan kompas dan batu berlumut."
			_show_one_shot_banner(msg, 3.4)
			_show_feedback(msg + " (-15)", Color(1.0, 0.72, 0.52, 1))
			if zone.return_position != Vector2.ZERO:
				gameplay_overlay.play_brief_fade(func() -> void:
					player.set_speed_multiplier(1.0)
					player.set_slippery(false)
					player.global_position = zone.return_position
				)

	_update_hud()

	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		_complete_level()


func _activate_compass_hud() -> void:
	compass_box.visible = true
	compass_box.modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(compass_box, "modulate:a", 1.0, 0.35)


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
	mission_label.text = "Level 2: Labirin Hutan  |  Titik Benar: %d/%d" % [count, ScoreManager.MAX_CORRECT_POINTS]
	score_label.text = "Skor: %d" % ScoreManager.get_final_score()

	if not has_found_cave:
		onboarding_hud.set_mission(
			"FASE 1: CARI GUA PERTAPAAN (0/4)",
			"Jelajahi hutan berkabut untuk menemukan Gua Pertapaan agar petunjuk arah terbuka."
		)
	else:
		onboarding_hud.set_mission(
			"FASE 2: TEMBUS LABIRIN (%d/4)" % count,
			"Gunakan Kompas dan amati tanda alam di persimpangan untuk menemukan aliran sungai."
		)


func _show_feedback(_message: String, _text_color: Color) -> void:
	pass


func _complete_level() -> void:
	player.can_move = false
	var final_score: int = ScoreManager.get_final_score()
	last_earned_stars = ScoreManager.get_stars()
	GameManager.complete_level(2, final_score, last_earned_stars)

	finish_summary_label.text = (
		"Kamu berhasil menembus Labirin Tengah Hutan dan tiba di Tepi Sungai!\n\n"
		+ "Skor Akhir: %d   |   %d/3 Bintang\n\n" % [final_score, last_earned_stars]
		+ "Level 3 (Sungai Menuju Laut) sekarang terbuka di Peta Level!"
	)
	AudioManager.play_sfx("achievement")
	achievement_panel.visible = true


func _setup_finish_stars() -> void:
	var vbox := finish_panel.get_node_or_null("Margin/VBox") as VBoxContainer
	if vbox != null and star_reward_display == null:
		star_reward_display = StarRewardDisplay.new()
		vbox.add_child(star_reward_display)
		vbox.move_child(star_reward_display, 1)


func _show_finish_panel() -> void:
	finish_panel.visible = true
	if star_reward_display != null:
		star_reward_display.play_stars_animation(last_earned_stars)


func _on_read_story_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	current_comic_mode = "story_2"
	motion_comic.play_comic(
		"KEPINGAN CERITA 2/3 — TUJUH HARI TUJUH MALAM KE SELATAN",
		GameManager.get_story_comic_panels(2),
		"Lihat Skor"
	)


func _on_achievement_next_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	_show_finish_panel()


func _on_back_map_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_next_level_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.go_to_scene("res://scenes/levels/level_3_sungai_laut.tscn")
