extends Control
## Halaman Peta Level (Level Select) sesuai GDD Storyboard Panel 3.
## Menampilkan 3 level (terbuka bertahap), perolehan bintang terbaik,
## dan akses ke Koleksi Cerita (0/3 - 3/3).

@onready var back_button: Button = $Margin/MainVBox/Header/BackButton
@onready var story_button: Button = $Margin/MainVBox/Header/StoryButton
@onready var reset_button: Button = $Margin/MainVBox/Footer/ResetButton
@onready var info_label: Label = $Margin/MainVBox/Footer/InfoLabel

@onready var level1_button: Button = $Margin/MainVBox/LevelsHBox/Level1Card/Margin/VBox/PlayLevel1Button
@onready var level2_button: Button = $Margin/MainVBox/LevelsHBox/Level2Card/Margin/VBox/PlayLevel2Button
@onready var level3_button: Button = $Margin/MainVBox/LevelsHBox/Level3Card/Margin/VBox/PlayLevel3Button

@onready var level1_stats: Label = $Margin/MainVBox/LevelsHBox/Level1Card/Margin/VBox/Level1Stats
@onready var level2_stats: Label = $Margin/MainVBox/LevelsHBox/Level2Card/Margin/VBox/Level2Stats
@onready var level3_stats: Label = $Margin/MainVBox/LevelsHBox/Level3Card/Margin/VBox/Level3Stats


func _ready() -> void:
	back_button.pressed.connect(func() -> void: GameManager.go_to_scene("res://scenes/main/main.tscn"))
	story_button.pressed.connect(func() -> void: GameManager.go_to_scene("res://scenes/ui/story_collection.tscn"))
	reset_button.pressed.connect(_on_reset_pressed)

	level1_button.pressed.connect(func() -> void: _try_open_level(1))
	level2_button.pressed.connect(func() -> void: _try_open_level(2))
	level3_button.pressed.connect(func() -> void: _try_open_level(3))

	_refresh_ui()


func _refresh_ui() -> void:
	var unlocked_stories: int = GameManager.get_unlocked_story_count()
	story_button.text = "KOLEKSI CERITA (%d/3)" % unlocked_stories

	_update_level_card(1, level1_button, level1_stats)
	_update_level_card(2, level2_button, level2_stats)
	_update_level_card(3, level3_button, level3_stats)


func _update_level_card(level_id: int, button: Button, stats_label: Label) -> void:
	if GameManager.is_level_unlocked(level_id):
		var best_stars: int = GameManager.level_best_stars.get(level_id, 0)
		var best_score: int = GameManager.level_best_scores.get(level_id, 0)
		if best_stars > 0:
			stats_label.text = "Terbuka\nSkor Terbaik: %d\n%s" % [best_score, ScoreManager.get_stars_text(best_stars)]
		else:
			stats_label.text = "Terbuka\nBelum dimainkan\n☆☆☆"
		button.text = "Mainkan Level %d" % level_id
	else:
		stats_label.text = "Terkunci\nSelesaikan Level %d dahulu\n☆☆☆" % (level_id - 1)
		button.text = "Terkunci"


func _try_open_level(level_id: int) -> void:
	if not GameManager.is_level_unlocked(level_id):
		AudioManager.play_sfx("wrong")
		info_label.text = "Level %d masih terkunci. Selesaikan Level %d terlebih dahulu untuk membukanya!" % [level_id, level_id - 1]
		return

	AudioManager.play_sfx("click")
	var path: String = GameManager.get_level_scene_path(level_id)
	GameManager.go_to_scene(path)


func _on_reset_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.reset_progress()
	_refresh_ui()
	info_label.text = "Progres berhasil direset! Mulai kembali dari Level 1 (Koleksi Cerita 0/3)."
