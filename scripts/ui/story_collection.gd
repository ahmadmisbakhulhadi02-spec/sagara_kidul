extends Control
## Layar Koleksi Cerita (0/3 - 3/3) dengan latar perpustakaan istana HD & bingkai ukiran Kerajaan Sunda.
## Menampilkan 3 Kepingan Cerita rakyat Putri Kadita yang terbuka bertahap
## setiap pemain menyelesaikan Level 1, Level 2, dan Level 3.

@onready var back_button: Button = $Margin/MainVBox/Header/BackButton
@onready var title_label: Label = $Margin/MainVBox/Header/TitleHBox/TitleLabel

@onready var prolog_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/PrologButton
@onready var piece1_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece1Button
@onready var piece2_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece2Button
@onready var piece3_button: Button = $Margin/MainVBox/ContentHBox/LeftPanel/Margin/VBox/Piece3Button

@onready var story_title_label: Label = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/StoryTitleLabel
@onready var story_body_label: Label = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/StoryScroll/StoryBodyLabel
@onready var play_comic_button: Button = $Margin/MainVBox/ContentHBox/RightPanel/Margin/VBox/PlayComicButton
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer

var selected_story_id: int = -1


func _ready() -> void:
	AudioManager.play_bgm_key("menu")
	motion_comic.comic_finished.connect(func() -> void:
		AudioManager.play_bgm_key("menu")
	)
	back_button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		var target_scene: String = GameManager.story_return_scene
		if target_scene.is_empty():
			target_scene = "res://scenes/ui/level_select.tscn"
		GameManager.go_to_scene(target_scene)
	)
	prolog_button.pressed.connect(func() -> void: _select_story(0))
	piece1_button.pressed.connect(func() -> void: _select_story(1))
	piece2_button.pressed.connect(func() -> void: _select_story(2))
	piece3_button.pressed.connect(func() -> void: _select_story(3))
	play_comic_button.pressed.connect(_on_play_comic_pressed)

	_refresh_buttons()

	# Otomatis tampilkan kepingan cerita pertama yang sudah terbuka, atau Prolog jika belum ada.
	for story_id in [1, 2, 3]:
		if GameManager.is_story_unlocked(story_id):
			_select_story(story_id, false)
			return

	_select_story(0, false)


func _refresh_buttons() -> void:
	var unlocked_count: int = GameManager.get_unlocked_story_count()
	title_label.text = "KOLEKSI CERITA (%d/3)" % unlocked_count

	_style_prolog_button()
	_style_piece_button(1, piece1_button, "1/3: Dewi Srengenge")
	_style_piece_button(2, piece2_button, "2/3: 7 Hari ke Selatan")
	_style_piece_button(3, piece3_button, "3/3: Nyi Rara Kidul")


func _style_prolog_button() -> void:
	var base_text: String = "Prolog: Kisah Awal Kadita"
	prolog_button.text = "✦  " + base_text if selected_story_id == 0 else base_text
	prolog_button.modulate = Color(1.12, 1.06, 0.92, 1) if selected_story_id == 0 else Color(1, 1, 1, 1)


func _style_piece_button(story_id: int, btn: Button, base_text: String) -> void:
	if GameManager.is_story_unlocked(story_id):
		btn.text = "✦  " + base_text if selected_story_id == story_id else base_text
		btn.modulate = Color(1.12, 1.06, 0.92, 1) if selected_story_id == story_id else Color(1, 1, 1, 1)
	else:
		btn.text = "🔒  " + base_text + " (Terkunci)"
		btn.modulate = Color(0.68, 0.72, 0.75, 0.85)


func _select_story(story_id: int, play_sound: bool = true) -> void:
	selected_story_id = story_id
	_refresh_buttons()

	if story_id == 0:
		if play_sound:
			AudioManager.play_sfx("page_turn")
		var prolog_panels: Array[Dictionary] = GameManager.get_story_comic_panels(0)
		play_comic_button.visible = not prolog_panels.is_empty()
		play_comic_button.text = "▶  Putar Opening Cutscene"
		story_title_label.text = GameManager.PROLOG_STORY["title"]
		story_body_label.text = GameManager.PROLOG_STORY["summary_placeholder"]
		return

	if not GameManager.is_story_unlocked(story_id):
		if play_sound:
			AudioManager.play_sfx("wrong")
		play_comic_button.visible = false
		story_title_label.text = "Kepingan Cerita %d/3 Masih Terkunci" % story_id
		story_body_label.text = "Selesaikan Level %d terlebih dahulu untuk membuka kepingan cerita ini." % story_id
		return

	if play_sound:
		AudioManager.play_sfx("page_turn")
	var comic_panels: Array[Dictionary] = GameManager.get_story_comic_panels(story_id)
	play_comic_button.visible = not comic_panels.is_empty()
	play_comic_button.text = "▶  Putar Motion Komik"

	for piece in GameManager.STORY_PIECES:
		if piece["id"] == story_id:
			story_title_label.text = piece["title"]
			story_body_label.text = piece["summary_placeholder"]
			return


func _on_play_comic_pressed() -> void:
	var comic_panels: Array[Dictionary] = GameManager.get_story_comic_panels(selected_story_id)
	if comic_panels.is_empty():
		return
	AudioManager.play_sfx("page_turn")
	motion_comic.play_comic(story_title_label.text, comic_panels, "Tutup Komik")
