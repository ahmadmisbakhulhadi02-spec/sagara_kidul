extends Control
## Layar Koleksi Cerita (0/3 - 3/3) sesuai GDD Storyboard Panel 7.
## Menampilkan 3 Kepingan Cerita rakyat Putri Kadita yang terbuka bertahap
## setiap pemain menyelesaikan Level 1, Level 2, dan Level 3.

@onready var back_button: Button = $Margin/MainVBox/Header/BackButton
@onready var title_label: Label = $Margin/MainVBox/Header/TitleLabel

@onready var piece1_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece1Button
@onready var piece2_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece2Button
@onready var piece3_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece3Button

@onready var story_title_label: Label = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/StoryTitleLabel
@onready var story_body_label: Label = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/StoryBodyLabel


func _ready() -> void:
	back_button.pressed.connect(func() -> void: GameManager.go_to_scene("res://scenes/ui/level_select.tscn"))
	piece1_button.pressed.connect(func() -> void: _select_story(1))
	piece2_button.pressed.connect(func() -> void: _select_story(2))
	piece3_button.pressed.connect(func() -> void: _select_story(3))

	_refresh_buttons()

	# Otomatis tampilkan kepingan cerita pertama yang sudah terbuka (jika ada).
	for story_id in [1, 2, 3]:
		if GameManager.is_story_unlocked(story_id):
			_select_story(story_id)
			return

	story_title_label.text = "Belum Ada Kepingan Cerita Terbuka"
	story_body_label.text = "Selesaikan Level 1, Level 2, dan Level 3 untuk membuka ketiga kepingan cerita rakyat Putri Kadita / Nyi Roro Kidul."


func _refresh_buttons() -> void:
	var unlocked_count: int = GameManager.get_unlocked_story_count()
	title_label.text = "KOLEKSI CERITA (%d/3)" % unlocked_count

	piece1_button.text = "Bagian 1: Istana" if GameManager.is_story_unlocked(1) else "Bagian 1: Istana (Terkunci)"
	piece2_button.text = "Bagian 2: Hutan & Gua" if GameManager.is_story_unlocked(2) else "Bagian 2: Hutan & Gua (Terkunci)"
	piece3_button.text = "Bagian 3: Laut Selatan" if GameManager.is_story_unlocked(3) else "Bagian 3: Laut Selatan (Terkunci)"


func _select_story(story_id: int) -> void:
	if not GameManager.is_story_unlocked(story_id):
		AudioManager.play_sfx("wrong")
		story_title_label.text = "Kepingan Cerita %d/3 Masih Terkunci" % story_id
		story_body_label.text = "Selesaikan Level %d terlebih dahulu untuk membuka kepingan cerita ini." % story_id
		return

	AudioManager.play_sfx("click")
	for piece in GameManager.STORY_PIECES:
		if piece["id"] == story_id:
			story_title_label.text = piece["title"]
			story_body_label.text = piece["summary_placeholder"]
			return
