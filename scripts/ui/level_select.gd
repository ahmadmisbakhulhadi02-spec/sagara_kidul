extends Control
## Peta Level Full Layar Sagara Kidul (gaya flat-vector tropis 3 zona):
## - 3 Pin bulat + Pita Nama Krem + 3 Bintang di bawah pita (persis referensi)
## - Cincin emas berdenyut lembut otomatis berpindah ke level aktif terbaru yang terbuka
## - Gembok emas otomatis tampil di level yang masih terkunci
## - Konfirmasi singkat sebelum Reset Progres agar anak tidak sengaja menghapus progres

const TEX_PIN_UNLOCKED := preload("res://assets/ui/ui_map_pin_medallion_hd.png")
const TEX_PIN_ACTIVE := preload("res://assets/ui/ui_map_pin_active_hd.png")
const TEX_PIN_LOCKED := preload("res://assets/ui/ui_map_pin_locked_hd.png")
const TEX_STAR_FILLED := preload("res://assets/ui/ui_star_filled_hd.png")
const TEX_STAR_EMPTY := preload("res://assets/ui/ui_star_empty_hd.png")

@onready var back_button: Button = $TopLeftBack/BackButton
@onready var story_button: Button = $TopRightStory/StoryPillButton
@onready var reset_button: Button = $BottomInfoBar/ResetButton
@onready var info_label: Label = $BottomInfoBar/InfoLabel

@onready var reset_dim: ColorRect = $ResetDim
@onready var reset_popup: PanelContainer = $ResetOverlay/ResetConfirmPopup
@onready var confirm_reset_btn: Button = $ResetOverlay/ResetConfirmPopup/VBox/Buttons/ConfirmResetBtn
@onready var cancel_reset_btn: Button = $ResetOverlay/ResetConfirmPopup/VBox/Buttons/CancelResetBtn

@onready var pin1_wrap: Control = $MapPins/Pin1/MedallionWrap
@onready var pin2_wrap: Control = $MapPins/Pin2/MedallionWrap
@onready var pin3_wrap: Control = $MapPins/Pin3/MedallionWrap

@onready var pin1_tex: TextureRect = $MapPins/Pin1/MedallionWrap/MedallionTex
@onready var pin2_tex: TextureRect = $MapPins/Pin2/MedallionWrap/MedallionTex
@onready var pin3_tex: TextureRect = $MapPins/Pin3/MedallionWrap/MedallionTex

@onready var pin1_button: Button = $MapPins/Pin1/MedallionWrap/PinButton
@onready var pin2_button: Button = $MapPins/Pin2/MedallionWrap/PinButton
@onready var pin3_button: Button = $MapPins/Pin3/MedallionWrap/PinButton

@onready var pin1_stars: HBoxContainer = $MapPins/Pin1/StarsRow
@onready var pin2_stars: HBoxContainer = $MapPins/Pin2/StarsRow
@onready var pin3_stars: HBoxContainer = $MapPins/Pin3/StarsRow

@onready var pin1_stats: Label = $MapPins/Pin1/Stats
@onready var pin2_stats: Label = $MapPins/Pin2/Stats
@onready var pin3_stats: Label = $MapPins/Pin3/Stats

var _active_pulse_tween: Tween = null


func _ready() -> void:
	AudioManager.play_bgm_key("menu")
	_hide_reset_popup()

	back_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.go_to_scene("res://scenes/main/main.tscn")
	)
	story_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.story_return_scene = "res://scenes/ui/level_select.tscn"
		GameManager.go_to_scene("res://scenes/ui/story_collection.tscn")
	)
	reset_button.pressed.connect(_on_reset_requested)
	confirm_reset_btn.pressed.connect(_on_reset_confirmed)
	cancel_reset_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_hide_reset_popup()
	)

	pin1_button.pressed.connect(func() -> void: _try_open_level(1))
	pin2_button.pressed.connect(func() -> void: _try_open_level(2))
	pin3_button.pressed.connect(func() -> void: _try_open_level(3))

	_bind_hover_zoom(pin1_button, pin1_wrap, Vector2(64, 64))
	_bind_hover_zoom(pin2_button, pin2_wrap, Vector2(64, 64))
	_bind_hover_zoom(pin3_button, pin3_wrap, Vector2(64, 64))

	_refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if reset_dim.visible:
			AudioManager.play_sfx("click")
			_hide_reset_popup()
			get_viewport().set_input_as_handled()


func _bind_hover_zoom(trigger: Control, target: Control, pivot: Vector2) -> void:
	target.pivot_offset = pivot
	trigger.mouse_entered.connect(func() -> void:
		var t := create_tween()
		t.tween_property(target, "scale", Vector2(1.09, 1.09), 0.14).set_trans(Tween.TRANS_SINE)
	)
	trigger.mouse_exited.connect(func() -> void:
		var t := create_tween()
		t.tween_property(target, "scale", Vector2(1.0, 1.0), 0.14).set_trans(Tween.TRANS_SINE)
	)


func _get_active_level_id() -> int:
	# Level tertinggi yang sudah terbuka mendapat cincin emas aktif (seperti Level 2 di referensi)
	if GameManager.is_level_unlocked(3):
		return 3
	if GameManager.is_level_unlocked(2):
		return 2
	return 1


func _refresh_ui() -> void:
	var unlocked_stories: int = GameManager.get_unlocked_story_count()
	story_button.text = "  Koleksi Cerita %d/3" % unlocked_stories

	var active_id: int = _get_active_level_id()

	if _active_pulse_tween and _active_pulse_tween.is_valid():
		_active_pulse_tween.kill()
	for wrap in [pin1_wrap, pin2_wrap, pin3_wrap]:
		wrap.scale = Vector2.ONE

	_update_map_pin(1, active_id, pin1_tex, pin1_button, pin1_stars, pin1_stats)
	_update_map_pin(2, active_id, pin2_tex, pin2_button, pin2_stars, pin2_stats)
	_update_map_pin(3, active_id, pin3_tex, pin3_button, pin3_stars, pin3_stats)

	# Animasi denyut lembut pada cincin emas level aktif
	var active_wrap: Control = pin1_wrap if active_id == 1 else (pin2_wrap if active_id == 2 else pin3_wrap)
	active_wrap.pivot_offset = Vector2(64, 64)
	_active_pulse_tween = create_tween().set_loops()
	_active_pulse_tween.tween_property(active_wrap, "scale", Vector2(1.05, 1.05), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_active_pulse_tween.tween_property(active_wrap, "scale", Vector2(1.0, 1.0), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _update_map_pin(level_id: int, active_id: int, tex_rect: TextureRect, button: Button, stars_row: HBoxContainer, stats_label: Label) -> void:
	var star_nodes := [
		stars_row.get_node("Star1") as TextureRect,
		stars_row.get_node("Star2") as TextureRect,
		stars_row.get_node("Star3") as TextureRect,
	]

	button.text = str(level_id)

	if GameManager.is_level_unlocked(level_id):
		var best_stars: int = GameManager.level_best_stars.get(level_id, 0)
		var best_score: int = GameManager.level_best_scores.get(level_id, 0)
		tex_rect.texture = TEX_PIN_ACTIVE if level_id == active_id else TEX_PIN_UNLOCKED
		button.modulate = Color(1, 1, 1, 1)
		stars_row.modulate = Color(1, 1, 1, 1)
		for i in range(3):
			star_nodes[i].texture = TEX_STAR_FILLED if i < best_stars else TEX_STAR_EMPTY
		if best_stars > 0:
			stats_label.text = "Skor Terbaik: %d" % best_score
		else:
			stats_label.text = "Klik untuk Main"
	else:
		tex_rect.texture = TEX_PIN_LOCKED
		button.modulate = Color(0.88, 0.92, 0.92, 0.88)
		stars_row.modulate = Color(0.75, 0.8, 0.82, 0.78)
		for i in range(3):
			star_nodes[i].texture = TEX_STAR_EMPTY
		stats_label.text = "Terkunci"


func _try_open_level(level_id: int) -> void:
	if not GameManager.is_level_unlocked(level_id):
		AudioManager.play_sfx("wrong")
		info_label.text = "Level %d masih terkunci. Selesaikan Level %d terlebih dahulu!" % [level_id, level_id - 1]
		return

	AudioManager.play_sfx("click")
	var path: String = GameManager.get_level_scene_path(level_id)
	GameManager.go_to_scene(path)


func _on_reset_requested() -> void:
	AudioManager.play_sfx("click")
	reset_dim.visible = true
	reset_popup.visible = true
	reset_popup.modulate.a = 0.0
	reset_popup.scale = Vector2(0.95, 0.95)
	await get_tree().process_frame
	reset_popup.pivot_offset = reset_popup.size * 0.5
	var t := create_tween()
	t.tween_property(reset_popup, "modulate:a", 1.0, 0.16)
	t.parallel().tween_property(reset_popup, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _hide_reset_popup() -> void:
	reset_dim.visible = false
	reset_popup.visible = false


func _on_reset_confirmed() -> void:
	AudioManager.play_sfx("click")
	_hide_reset_popup()
	GameManager.reset_progress()
	_refresh_ui()
	info_label.text = "Progres berhasil direset! Mulai kembali dari Level 1 (Koleksi Cerita 0/3)."
