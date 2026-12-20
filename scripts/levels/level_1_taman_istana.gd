extends Node2D
## Level 1: Taman Istana (Upgrade Penuh: OnboardingHUD, 10 Tanaman Acak, Semak Berduri Berdenyut, Atmosfer).
## Fitur:
## - Motion Komik Pembukaan Level 1 & Kepingan Cerita 1/3 (6 Panel)
## - OnboardingHUD: Kotak Misi Aktif + Tooltip Kontrol (auto-hide) + penanda cincin lembut di tanaman terdekat
## - 10 tanaman (4 herbal kulit + 6 pengecoh) yang posisi petaknya diacak tiap kali mulai/ulang level
## - Alur Interaksi 3 Tahap + teks melayang (+25 / -15 / -10) + semak berduri berdenyut.

var active_plant: PlantSpot = null
var pending_level_complete: bool = false
var pending_score_text: String = ""
var pending_score_color: Color = Color.WHITE
var current_comic_mode: String = ""
var has_interacted_once: bool = false
var last_earned_stars: int = 0
var star_reward_display: StarRewardDisplay = null
var plant_compass_wrap: Control = null
var plant_compass_dial: PlantCompassDial = null

@onready var player: Player = $WorldYSort/Player
@onready var plants_container: Node2D = $WorldYSort/Plants
@onready var hazards_container: Node2D = $WorldYSort/Hazards
@onready var first_plant_beacon: Polygon2D = $WorldYSort/FirstPlantBeacon
@onready var gameplay_overlay: GameplayOverlay = $GameplayOverlay
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer
@onready var onboarding_hud: OnboardingHUD = $OnboardingHUD

@onready var mission_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/MissionLabel
@onready var score_label: Label = $HUD/TopBar/TopBarMargin/TopBarHBox/ScoreLabel
@onready var hint_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/HintButton
@onready var pause_button: Button = $HUD/TopBar/TopBarMargin/TopBarHBox/PauseButton

@onready var preview_card: PanelContainer = $HUD/PreviewCenter/PreviewCard
@onready var preview_image: TextureRect = $HUD/PreviewCenter/PreviewCard/Margin/VBox/PreviewImage
@onready var preview_title: Label = $HUD/PreviewCenter/PreviewCard/Margin/VBox/PreviewTitle
@onready var preview_desc: Label = $HUD/PreviewCenter/PreviewCard/Margin/VBox/PreviewDesc
@onready var choose_button: Button = $HUD/PreviewCenter/PreviewCard/Margin/VBox/Buttons/ChooseButton
@onready var cancel_button: Button = $HUD/PreviewCenter/PreviewCard/Margin/VBox/Buttons/CancelButton

@onready var edu_card: PanelContainer = $HUD/EduCenter/EduCard
@onready var edu_image: TextureRect = $HUD/EduCenter/EduCard/Margin/VBox/EduImage
@onready var edu_badge: Label = $HUD/EduCenter/EduCard/Margin/VBox/EduBadge
@onready var edu_title: Label = $HUD/EduCenter/EduCard/Margin/VBox/EduTitle
@onready var edu_body: Label = $HUD/EduCenter/EduCard/Margin/VBox/EduBody
@onready var edu_close_button: Button = $HUD/EduCenter/EduCard/Margin/VBox/EduCloseButton

@onready var achievement_panel: PanelContainer = $HUD/AchievementCenter/AchievementPanel
@onready var read_story_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/ReadStoryButton
@onready var achievement_next_button: Button = $HUD/AchievementCenter/AchievementPanel/Margin/VBox/Buttons/NextButton

@onready var finish_panel: PanelContainer = $HUD/FinishCenter/FinishPanel
@onready var finish_summary_label: Label = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishSummaryLabel
@onready var replay_button: Button = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishButtons/ReplayButton
@onready var finish_map_button: Button = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishButtons/FinishMenuButton
@onready var next_level_button: Button = $HUD/FinishCenter/FinishPanel/FinishMargin/FinishVBox/FinishButtons/NextLevelButton


func _ready() -> void:
	GameManager.current_level_id = 1
	ScoreManager.reset_level_score()
	player.set_camera_limits(0, 0, 3840, 2560)
	$MapLayers/GardenMapVisuals.populate_wall_collisions($Walls)
	$MapLayers/GardenMapVisuals.populate_ysort_props($WorldYSort)
	preview_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	edu_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_setup_plant_compass()
	_setup_finish_stars()
	InGameUIStyler.apply_to_level_hud($HUD, self)

	# Acak posisi 10 tanaman menyebar luas ke 14 petak kebun (7 zona istana) setiap mulai/ulangi level.
	_randomize_plant_positions()

	player.can_move = false
	preview_card.visible = false
	edu_card.visible = false
	achievement_panel.visible = false
	finish_panel.visible = false

	onboarding_hud.require_interact_to_hide_tooltip = true
	onboarding_hud.set_controls_hint("Kontrol: WASD / Panah = Jalan\nE / Spasi / Klik = Periksa Tanaman")
	first_plant_beacon.visible = false

	motion_comic.comic_finished.connect(_on_comic_finished)
	current_comic_mode = "intro"
	motion_comic.play_comic("LEVEL 1 — TAMAN ISTANA", GameManager.get_level1_intro_comic(), "Mulai Mencari Herbal")

	for child in plants_container.get_children():
		if child is PlantSpot:
			child.plant_interacted.connect(_on_plant_interacted)

	for child in hazards_container.get_children():
		if child is HazardBush:
			child.hazard_hit.connect(_on_hazard_hit)

	choose_button.pressed.connect(_on_choose_button_pressed)
	cancel_button.pressed.connect(_on_cancel_button_pressed)
	edu_close_button.pressed.connect(_on_edu_close_pressed)
	hint_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("page_turn")
		gameplay_overlay.open_hint()
	)
	pause_button.pressed.connect(func() -> void: gameplay_overlay.open_pause())
	read_story_button.pressed.connect(_on_read_story_pressed)
	achievement_next_button.pressed.connect(_on_achievement_next_pressed)
	replay_button.pressed.connect(_on_replay_pressed)
	finish_map_button.pressed.connect(_on_back_map_pressed)
	next_level_button.pressed.connect(_on_next_level_pressed)

	_update_hud()
	_show_feedback("Dekati tanaman di petak kebun (lihat penanda cahaya emas), lalu tekan E atau Klik.", Color(0.9, 0.96, 0.98, 1))


func _randomize_plant_positions() -> void:
	var all_beds: Array[Vector2] = []
	all_beds.append_array($MapLayers/GardenMapVisuals.PLANT_BEDS)

	var inner_beds: Array[Vector2] = all_beds.slice(0, 4)
	var outer_beds: Array[Vector2] = all_beds.slice(4)
	inner_beds.shuffle()
	outer_beds.shuffle()

	var herbs: Array[PlantSpot] = []
	var decoys: Array[PlantSpot] = []
	for child in plants_container.get_children():
		if child is PlantSpot:
			if child.is_skin_herbal:
				herbs.append(child)
			else:
				decoys.append(child)
	herbs.shuffle()
	decoys.shuffle()

	# Pastikan minimal 2 dari 4 herbal kulit tersebar di sayap luar (dekat saung & seberang jembatan kayu)
	var chosen_herb_beds: Array[Vector2] = []
	for _i in range(mini(2, herbs.size())):
		if not outer_beds.is_empty():
			chosen_herb_beds.append(outer_beds.pop_back())

	var remaining_beds: Array[Vector2] = []
	remaining_beds.append_array(inner_beds)
	remaining_beds.append_array(outer_beds)
	remaining_beds.shuffle()

	while chosen_herb_beds.size() < herbs.size() and not remaining_beds.is_empty():
		chosen_herb_beds.append(remaining_beds.pop_back())

	for i in range(mini(herbs.size(), chosen_herb_beds.size())):
		herbs[i].position = chosen_herb_beds[i]

	for i in range(mini(decoys.size(), remaining_beds.size())):
		decoys[i].position = remaining_beds[i]


## Menaruh penanda cincin cahaya lembut pada tanaman terdekat dari spawn sampai interaksi pertama.
func _setup_first_plant_beacon() -> void:
	var nearest: PlantSpot = null
	var best_dist: float = INF
	for child in plants_container.get_children():
		if child is PlantSpot:
			var d: float = player.position.distance_to(child.position)
			if d < best_dist:
				best_dist = d
				nearest = child

	if nearest != null:
		first_plant_beacon.position = nearest.position + Vector2(0, 26)
		first_plant_beacon.visible = true
		var pulse := create_tween().set_loops()
		pulse.tween_property(first_plant_beacon, "scale", Vector2(1.22, 1.22), 0.7).set_trans(Tween.TRANS_SINE)
		pulse.tween_property(first_plant_beacon, "scale", Vector2(0.94, 0.94), 0.7).set_trans(Tween.TRANS_SINE)


func _is_any_modal_open() -> bool:
	return current_comic_mode != "" or preview_card.visible or edu_card.visible or achievement_panel.visible or finish_panel.visible


func _on_comic_finished() -> void:
	var finished_mode: String = current_comic_mode
	current_comic_mode = ""
	if finished_mode == "intro":
		player.can_move = true
		AudioManager.play_bgm_key("level1_2")
	elif finished_mode == "story_1":
		_show_finish_panel()


func _on_plant_interacted(plant: PlantSpot) -> void:
	if _is_any_modal_open():
		return

	if not has_interacted_once:
		has_interacted_once = true
		first_plant_beacon.visible = false
		onboarding_hud.notify_first_interaction()

	AudioManager.play_sfx("click")
	active_plant = plant
	player.can_move = false

	# Jika tanaman sudah pernah dipilih, buka kembali kartu hasil terakhir (Benar/Salah) tanpa mengubah skor.
	if plant.is_resolved:
		_open_edu_card(plant, plant.last_choice_correct, true)
		return

	plant.has_been_inspected = true
	preview_image.texture = plant.get_card_texture()
	preview_title.text = plant.plant_name
	preview_desc.text = plant.hint_description
	preview_card.visible = true


func _on_cancel_button_pressed() -> void:
	AudioManager.play_sfx("click")
	active_plant = null
	preview_card.visible = false
	player.can_move = true
	_show_feedback("Kartu ditutup tanpa mengurangi skor. Lanjutkan menjelajah taman.", Color(0.86, 0.92, 0.96, 1))


func _on_choose_button_pressed() -> void:
	if active_plant == null:
		return

	var plant: PlantSpot = active_plant
	preview_card.visible = false

	if plant.is_skin_herbal:
		var claimed: bool = ScoreManager.add_correct_point(plant.name)
		if claimed:
			AudioManager.play_sfx("correct")
			plant.mark_as_correct()
			pending_score_text = "+25"
			pending_score_color = Color(0.45, 1.0, 0.58, 1)
			_open_edu_card(plant, true)
	else:
		AudioManager.play_sfx("wrong")
		plant.mark_as_tried_wrong()
		player.shake_camera(6.5, 0.22)
		ScoreManager.add_wrong_choice_penalty()
		pending_score_text = "-15"
		pending_score_color = Color(1.0, 0.62, 0.35, 1)
		_open_edu_card(plant, false)

	_update_hud()
	if ScoreManager.get_claimed_count() >= ScoreManager.MAX_CORRECT_POINTS:
		pending_level_complete = true


func _open_edu_card(plant: PlantSpot, is_correct: bool, is_review: bool = false) -> void:
	edu_image.texture = plant.get_card_texture()
	edu_title.text = plant.plant_name + " — " + plant.edu_title
	edu_body.text = plant.edu_body

	var style := StyleBoxFlat.new()
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_right = 14
	style.corner_radius_bottom_left = 14
	style.border_width_left = 3
	style.border_width_top = 3
	style.border_width_right = 3
	style.border_width_bottom = 3

	if is_correct:
		style.bg_color = Color(0.07, 0.24, 0.16, 0.97)
		style.border_color = Color(0.46, 0.92, 0.6, 0.95)
		edu_badge.text = "SUDAH DIPILIH — BENAR ✓" if is_review else "PILIHAN BENAR! ✓"
		edu_badge.add_theme_color_override("font_color", Color(0.55, 1.0, 0.68, 1))
	else:
		style.bg_color = Color(0.27, 0.17, 0.08, 0.97)
		style.border_color = Color(1.0, 0.72, 0.32, 0.95)
		edu_badge.text = "SUDAH DIPILIH — SALAH ✗" if is_review else "BUKAN HERBAL KULIT ✗"
		edu_badge.add_theme_color_override("font_color", Color(1.0, 0.78, 0.42, 1))

	edu_close_button.text = "Tutup" if is_review else "Lanjutkan"
	edu_card.add_theme_stylebox_override("panel", style)
	edu_card.visible = true


func _on_edu_close_pressed() -> void:
	AudioManager.play_sfx("click")
	edu_card.visible = false
	active_plant = null

	if pending_score_text != "":
		_spawn_floating_text(player.global_position + Vector2(0, -55), pending_score_text, pending_score_color)
		pending_score_text = ""

	if pending_level_complete:
		pending_level_complete = false
		_complete_level()
	else:
		player.can_move = true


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
	mission_label.text = "Level 1: Taman Istana  |  Herbal: %d/%d" % [count, ScoreManager.MAX_CORRECT_POINTS]
	score_label.text = "Skor: %d" % ScoreManager.get_final_score()
	onboarding_hud.set_mission(
		"MISI TAMAN ISTANA (%d/%d)" % [count, ScoreManager.MAX_CORRECT_POINTS],
		"Temukan 4 tanaman herbal pereda sakit kulit. Periksa ciri-cirinya lewat Kartu Petunjuk!"
	)


func _show_feedback(_message: String, _text_color: Color) -> void:
	pass


func _complete_level() -> void:
	player.can_move = false
	var final_score: int = ScoreManager.get_final_score()
	last_earned_stars = ScoreManager.get_stars()
	GameManager.complete_level(1, final_score, last_earned_stars)

	finish_summary_label.text = (
		"Semua 4 tanaman herbal kulit berhasil dikumpulkan!\n\n"
		+ "Skor Akhir: %d   |   %d/3 Bintang\n\n" % [final_score, last_earned_stars]
		+ "Level 2 (Labirin Tengah Hutan) sekarang terbuka di Peta Level!"
	)
	AudioManager.play_sfx("achievement")
	achievement_panel.visible = true


func _setup_finish_stars() -> void:
	var vbox := finish_panel.get_node_or_null("FinishMargin/FinishVBox") as VBoxContainer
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
	current_comic_mode = "story_1"
	motion_comic.play_comic(
		"KEPINGAN CERITA 1/3 — DEWI SRENGENGE & HASUTAN IBU TIRI",
		GameManager.get_story_comic_panels(1),
		"Lihat Skor"
	)


func _on_achievement_next_pressed() -> void:
	AudioManager.play_sfx("click")
	achievement_panel.visible = false
	_show_finish_panel()


func _on_replay_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().reload_current_scene()


func _on_back_map_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_next_level_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.go_to_scene("res://scenes/levels/level_2_labirin_hutan.tscn")


func _setup_plant_compass() -> void:
	var wrap := VBoxContainer.new()
	wrap.name = "PlantCompassWrap"
	wrap.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	wrap.offset_left = -148.0
	wrap.offset_top = -156.0
	wrap.offset_right = -20.0
	wrap.offset_bottom = -16.0
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_theme_constant_override("separation", 2)

	var dial := PlantCompassDial.new()
	dial.custom_minimum_size = Vector2(128, 108)
	dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(dial)

	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.08, 0.24, 0.27, 0.92)
	pstyle.border_width_left = 2
	pstyle.border_width_top = 2
	pstyle.border_width_right = 2
	pstyle.border_width_bottom = 2
	pstyle.border_color = Color(0.94, 0.85, 0.56, 0.78)
	pstyle.corner_radius_top_left = 14
	pstyle.corner_radius_top_right = 14
	pstyle.corner_radius_bottom_right = 14
	pstyle.corner_radius_bottom_left = 14
	pstyle.content_margin_left = 10.0
	pstyle.content_margin_right = 10.0
	pstyle.content_margin_top = 3.0
	pstyle.content_margin_bottom = 3.0
	pstyle.shadow_color = Color(0.02, 0.08, 0.10, 0.36)
	pstyle.shadow_size = 5
	pstyle.shadow_offset = Vector2(0, 2)
	pill.add_theme_stylebox_override("panel", pstyle)

	var lbl := Label.new()
	lbl.text = "Arah Tanaman"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", InGameUIStyler.FONT_SEMI)
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(0.99, 0.94, 0.74, 1.0))
	pill.add_child(lbl)
	wrap.add_child(pill)

	$HUD.add_child(wrap)
	plant_compass_wrap = wrap
	plant_compass_dial = dial


func _process(_delta: float) -> void:
	if plant_compass_wrap == null or plant_compass_dial == null:
		return
	var show_compass: bool = not _is_any_modal_open()
	plant_compass_wrap.visible = show_compass
	if not show_compass:
		return

	# Prioritas 1: Tanaman terdekat yang BELUM pernah diperiksa sama sekali (netral: asli maupun pengecoh!).
	var nearest_unseen: PlantSpot = null
	var best_unseen_d2: float = INF
	# Prioritas 2: Jika semua tanaman sudah pernah diintip, arahkan ke tanaman terdekat yang belum dipilih.
	var nearest_unresolved: PlantSpot = null
	var best_unresolved_d2: float = INF

	for child in plants_container.get_children():
		if child is PlantSpot and not child.is_resolved:
			var d2: float = player.global_position.distance_squared_to(child.global_position)
			if d2 < best_unresolved_d2:
				best_unresolved_d2 = d2
				nearest_unresolved = child
			if not child.has_been_inspected and d2 < best_unseen_d2:
				best_unseen_d2 = d2
				nearest_unseen = child

	var target: PlantSpot = nearest_unseen if nearest_unseen != null else nearest_unresolved
	if target != null:
		plant_compass_dial.set_target_vector(target.global_position - player.global_position, true)
	else:
		plant_compass_dial.set_target_vector(Vector2.ZERO, false)
