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
@onready var story_body_label: Label = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/StoryScroll/StoryBodyLabel
@onready var play_comic_button: Button = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/PlayComicButton
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer

var selected_story_id: int = 0


func _ready() -> void:
	back_button.pressed.connect(func() -> void: GameManager.go_to_scene("res://scenes/ui/level_select.tscn"))
	piece1_button.pressed.connect(func() -> void: _select_story(1))
	piece2_button.pressed.connect(func() -> void: _select_story(2))
	piece3_button.pressed.connect(func() -> void: _select_story(3))
	play_comic_button.pressed.connect(_on_play_comic_pressed)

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

	piece1_button.text = "1/3: Dewi Srengenge" if GameManager.is_story_unlocked(1) else "1/3: Dewi Srengenge (Terkunci)"
	piece2_button.text = "2/3: 7 Hari ke Selatan" if GameManager.is_story_unlocked(2) else "2/3: 7 Hari ke Selatan (Terkunci)"
	piece3_button.text = "3/3: Nyi Rara Kidul" if GameManager.is_story_unlocked(3) else "3/3: Nyi Rara Kidul (Terkunci)"


func _select_story(story_id: int) -> void:
	selected_story_id = story_id
	if not GameManager.is_story_unlocked(story_id):
		AudioManager.play_sfx("wrong")
		play_comic_button.visible = false
		story_title_label.text = "Kepingan Cerita %d/3 Masih Terkunci" % story_id
		story_body_label.text = "Selesaikan Level %d terlebih dahulu untuk membuka kepingan cerita ini." % story_id
		return

	AudioManager.play_sfx("click")
	var comic_panels: Array[Dictionary] = GameManager.get_story_comic_panels(story_id)
	play_comic_button.visible = not comic_panels.is_empty()

	for piece in GameManager.STORY_PIECES:
		if piece["id"] == story_id:
			story_title_label.text = piece["title"]
			story_body_label.text = piece["summary_placeholder"]
			return


func _on_play_comic_pressed() -> void:
	var comic_panels: Array[Dictionary] = GameManager.get_story_comic_panels(selected_story_id)
	if comic_panels.is_empty():
		return
	AudioManager.play_sfx("click")
	motion_comic.play_comic(story_title_label.text, comic_panels, "Tutup Komik")
