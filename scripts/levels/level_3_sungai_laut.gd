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

const TEX_RATU_LAUT: Texture2D = preload("res://assets/characters/kadita_ratu_laut_pixel.png")

var current_comic_mode: String = ""
var last_earned_stars: int = 0
var star_reward_display: StarRewardDisplay = null
var triggered_hint_zones: Array[String] = []
var banner_tween: Tween = null
var is_playing_climax_cutscene: bool = false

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
	river_map_visuals.populate_ysort_props($WorldYSort)
	_setup_finish_stars()
	InGameUIStyler.apply_to_level_hud($HUD, self)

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
	hint_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("page_turn")
		gameplay_overlay.open_hint()
	)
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
	return is_playing_climax_cutscene or current_comic_mode != "" or achievement_panel.visible or finish_panel.visible


func _on_comic_finished() -> void:
	var finished_mode: String = current_comic_mode
	current_comic_mode = ""
	if finished_mode == "intro":
		player.can_move = true
		AudioManager.play_bgm_key("level3")
		_show_one_shot_banner("Amati arah riak aliran sungai dan seberangi jembatan batu menuju Pantai Selatan!", 4.0)
	elif finished_mode == "ending":
		AudioManager.play_sfx("achievement")
		achievement_panel.visible = true
	elif finished_mode == "story_3":
		_show_finish_panel()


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
					player.set_slippery(false)
					player.global_position = zone.return_position
				)

	_update_hud()

	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		_play_sea_queen_climax_cutscene()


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
			onboarding_hud.set_mission("MISI: SUSURI ALIRAN SUNGAI", "Amati arah aliran air dan seberangi jembatan batu (0/4).")
		1:
			onboarding_hud.set_mission("MISI: PILIH ALIRAN UTAMA", "Bedakan sungai yang mengalir dari rawa yang diam (1/4).")
		2:
			onboarding_hud.set_mission("MISI: CARI TANDA MUARA", "Perhatikan perubahan ekosistem di sekitar muara sungai (2/4).")
		3:
			onboarding_hud.set_mission("MISI: MENUJU PANTAI SELATAN", "Ikuti tanda-tanda pesisir hingga tiba di tepi pantai (3/4).")
		_:
			onboarding_hud.set_mission("MISI SELESAI!", "Putri Kadita telah tiba di Pantai Selatan (4/4)!")


func _show_feedback(_message: String, _text_color: Color) -> void:
	pass


func _play_sea_queen_climax_cutscene() -> void:
	if is_playing_climax_cutscene:
		return
	is_playing_climax_cutscene = true
	player.can_move = false
	player.in_cutscene = true
	player.set_speed_multiplier(1.0)
	player.set_slippery(false)

	# Nonaktifkan kolisi dinding laut sementara agar Kadita bisa melangkah masuk ke ombak.
	for child in walls_body.get_children():
		if child is CollisionShape2D:
			child.set_deferred("disabled", true)

	_show_one_shot_banner("Putri Kadita melangkah masuk ke dalam ombak Laut Selatan...", 2.4)
	_show_feedback("Tiba di Pantai Selatan! Menyaksikan klimaks transformasi Putri Kadita...", Color(0.64, 0.98, 0.86, 1))

	# Tahap 1: Kadita berjalan otomatis dari pasir pantai masuk ke ombak Laut Selatan.
	var sea_target := Vector2(maxf(player.global_position.x, 5120.0), 5840.0)
	player.play_cutscene_anim("walk", "depan")
	var walk_tween := create_tween()
	walk_tween.tween_property(player, "global_position", sea_target, 1.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await walk_tween.finished

	if not is_inside_tree():
		return

	# Tahap 2: Berhenti di dalam ombak, kamera zoom-in, & mulai cahaya transformasi!
	player.play_cutscene_anim("idle", "depan")
	player.set_camera_zoom(Vector2(1.38, 1.38), 1.0)

	var aura := _SeaQueenAura.new()
	aura.z_index = -1
	player.add_child(aura)

	var sparkles := CPUParticles2D.new()
	sparkles.amount = 48
	sparkles.lifetime = 1.6
	sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparkles.emission_sphere_radius = 48.0
	sparkles.direction = Vector2(0, -1)
	sparkles.spread = 35.0
	sparkles.gravity = Vector2(0, -18)
	sparkles.initial_velocity_min = 24.0
	sparkles.initial_velocity_max = 62.0
	sparkles.scale_amount_min = 4.0
	sparkles.scale_amount_max = 8.0
	sparkles.color = Color(0.45, 1.0, 0.78, 0.92)
	sparkles.z_index = 6
	player.add_child(sparkles)

	# Kilatan cahaya kesembuhan lalu bertransformasi penuh menjadi Pixel Art Ratu Laut Selatan!
	AudioManager.play_sfx("magic_heal")
	var flash_tween := create_tween()
	flash_tween.tween_property(player.anim_sprite, "modulate", Color(1.9, 2.2, 1.9, 1.0), 0.55)
	await flash_tween.finished

	if not is_inside_tree():
		return

	AudioManager.play_sfx("level_clear")
	player.anim_sprite.visible = false

	var ratu_sprite := Sprite2D.new()
	ratu_sprite.texture = TEX_RATU_LAUT
	ratu_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ratu_sprite.position = Vector2(0, -34)
	ratu_sprite.scale = Vector2(0.66, 0.66)
	ratu_sprite.modulate = Color(1.8, 2.0, 1.8, 0.0)
	ratu_sprite.z_index = 4
	player.add_child(ratu_sprite)

	var reveal_tween := create_tween().set_parallel(true)
	reveal_tween.tween_property(ratu_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.55).set_trans(Tween.TRANS_SINE)
	reveal_tween.tween_property(ratu_sprite, "position:y", -42.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await reveal_tween.finished

	if not is_inside_tree():
		return

	# Efek melayang halus di atas ombak Laut Selatan
	var hover_tween := create_tween().set_loops()
	hover_tween.tween_property(ratu_sprite, "position:y", -48.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	hover_tween.tween_property(ratu_sprite, "position:y", -38.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_show_one_shot_banner("Penyakit kulitnya sembuh seketika! Lahirlah Sang Ratu Laut Selatan (Nyi Rara Kidul)!", 3.4)
	_show_feedback("Putri Kadita telah sembuh dan menjelma menjadi Ratu Laut Selatan!", Color(0.58, 1.0, 0.80, 1))
	await get_tree().create_timer(3.2).timeout

	if not is_inside_tree():
		return

	hover_tween.kill()
	player.set_camera_zoom(Vector2.ONE, 0.5)
	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return

	is_playing_climax_cutscene = false
	_complete_level()


func _complete_level() -> void:
	player.can_move = false
	player.set_speed_multiplier(1.0)
	var final_score: int = ScoreManager.get_final_score()
	last_earned_stars = ScoreManager.get_stars()
	GameManager.complete_level(3, final_score, last_earned_stars)

	finish_summary_label.text = (
		"Selamat! Kamu menyelesaikan seluruh petualangan Sagara Kidul hingga Pantai Selatan!\n\n"
		+ "Skor Akhir Level 3: %d   |   %d/3 Bintang\n\n" % [final_score, last_earned_stars]
		+ "Seluruh 3 Kepingan Cerita rakyat kini dapat diputar kembali kapan saja di menu Koleksi Cerita."
	)
	# Khusus Level 3 (GDD Bagian 2.3 & 4.2): Putar Motion Komik Akhir (2 Panel Kesembuhan Kadita) dulu!
	current_comic_mode = "ending"
	motion_comic.play_comic("AKHIR PERJALANAN — KESEMBUHAN PUTRI KADITA", GameManager.get_level3_ending_comic(), "Buka Kepingan Cerita 3/3")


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
	current_comic_mode = "story_3"
	motion_comic.play_comic("KEPINGAN CERITA 3/3 — LAHIRNYA NYI RARA KIDUL", GameManager.get_story_comic_panels(3), "Lihat Skor")


func _on_achievement_next_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	_show_finish_panel()


func _on_back_map_pressed() -> void:
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


class _SeaQueenAura extends Node2D:
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		# Riak ombak & pendar aura zamrud-emas lembut melingkari Ratu Laut Selatan
		var r1: float = 36.0 + fmod(t * 44.0, 64.0)
		var a1: float = clampf(1.0 - (r1 - 36.0) / 64.0, 0.0, 1.0)
		draw_arc(Vector2(0, 18), r1, 0.0, TAU, 36, Color(0.58, 1.0, 0.88, a1 * 0.82), 3.5)
		var r2: float = 36.0 + fmod(t * 44.0 + 32.0, 64.0)
		var a2: float = clampf(1.0 - (r2 - 36.0) / 64.0, 0.0, 1.0)
		draw_arc(Vector2(0, 18), r2, 0.0, TAU, 36, Color(0.98, 0.88, 0.45, a2 * 0.52), 2.5)
		var pulse: float = 1.0 + sin(t * 4.2) * 0.08
		draw_circle(Vector2(0, -24), 60.0 * pulse, Color(0.14, 0.82, 0.62, 0.22))
		draw_circle(Vector2(0, -24), 40.0 * pulse, Color(0.96, 0.88, 0.42, 0.16))
