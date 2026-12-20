extends Control
## Peta Level Full Layar Sagara Kidul bergaya Peta Petualangan HD:
## - 3 Medali Kerajaan Sunda langsung di atas peta (Taman Istana -> Labirin Tengah Hutan -> Sungai Menuju Laut)
## - 3 Bintang Emas HD di ATAS medali lingkaran, Nama Lokasi & Skor di BAWAH medali
## - Pojok kanan atas: Ikon Buku Cerita HD + tulisan "Koleksi Cerita"

const TEX_MEDALLION_UNLOCKED := preload("res://assets/ui/ui_map_pin_medallion_hd.png")
const TEX_MEDALLION_LOCKED := preload("res://assets/ui/ui_map_pin_locked_hd.png")
const TEX_STAR_FILLED := preload("res://assets/ui/ui_star_filled_hd.png")
const TEX_STAR_EMPTY := preload("res://assets/ui/ui_star_empty_hd.png")

@onready var map_canvas: WorldMapCanvas = $WorldMapCanvas
@onready var back_button: Button = $TopLeftBack/BackButton
@onready var story_button: Button = $TopRightStory/StoryIconButton
@onready var story_count_label: Label = $TopRightStory/StoryCountLabel
@onready var reset_button: Button = $BottomBar/Margin/HBox/ResetButton
@onready var info_label: Label = $BottomBar/Margin/HBox/InfoLabel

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

@onready var pin1_stats: Label = $MapPins/Pin1/Badge/Margin/VBox/Stats
@onready var pin2_stats: Label = $MapPins/Pin2/Badge/Margin/VBox/Stats
@onready var pin3_stats: Label = $MapPins/Pin3/Badge/Margin/VBox/Stats


func _ready() -> void:
	AudioManager.play_bgm_key("menu")
	back_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.go_to_scene("res://scenes/main/main.tscn")
	)
	story_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		GameManager.go_to_scene("res://scenes/ui/story_collection.tscn")
	)
	reset_button.pressed.connect(_on_reset_pressed)

	pin1_button.pressed.connect(func() -> void: _try_open_level(1))
	pin2_button.pressed.connect(func() -> void: _try_open_level(2))
	pin3_button.pressed.connect(func() -> void: _try_open_level(3))

	# Efek hover zoom halus untuk medali & buku cerita
	_bind_hover_zoom(pin1_button, pin1_wrap, Vector2(51, 51))
	_bind_hover_zoom(pin2_button, pin2_wrap, Vector2(51, 51))
	_bind_hover_zoom(pin3_button, pin3_wrap, Vector2(51, 51))
	_bind_hover_zoom(story_button, story_button, Vector2(48, 48))

	_refresh_ui()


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


func _refresh_ui() -> void:
	var unlocked_stories: int = GameManager.get_unlocked_story_count()
	story_count_label.text = "Koleksi Cerita (%d/3)" % unlocked_stories

	map_canvas.set_unlock_state(GameManager.is_level_unlocked(2), GameManager.is_level_unlocked(3))

	_update_map_pin(1, pin1_tex, pin1_button, pin1_stars, pin1_stats)
	_update_map_pin(2, pin2_tex, pin2_button, pin2_stars, pin2_stats)
	_update_map_pin(3, pin3_tex, pin3_button, pin3_stars, pin3_stats)


func _update_map_pin(level_id: int, tex_rect: TextureRect, button: Button, stars_row: HBoxContainer, stats_label: Label) -> void:
	var star_nodes := [
		stars_row.get_node("Star1") as TextureRect,
		stars_row.get_node("Star2") as TextureRect,
		stars_row.get_node("Star3") as TextureRect,
	]

	if GameManager.is_level_unlocked(level_id):
		var best_stars: int = GameManager.level_best_stars.get(level_id, 0)
		var best_score: int = GameManager.level_best_scores.get(level_id, 0)
		tex_rect.texture = TEX_MEDALLION_UNLOCKED
		button.text = str(level_id)
		stars_row.modulate = Color(1, 1, 1, 1)
		for i in range(3):
			star_nodes[i].texture = TEX_STAR_FILLED if i < best_stars else TEX_STAR_EMPTY
		if best_stars > 0:
			stats_label.text = "Skor Terbaik: %d" % best_score
		else:
			stats_label.text = "Klik untuk Main"
	else:
		tex_rect.texture = TEX_MEDALLION_LOCKED
		button.text = "🔒"
		stars_row.modulate = Color(0.65, 0.68, 0.72, 0.75)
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


func _on_reset_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.reset_progress()
	_refresh_ui()
	info_label.text = "Progres berhasil direset! Mulai kembali dari Level 1 (Koleksi Cerita 0/3)."
