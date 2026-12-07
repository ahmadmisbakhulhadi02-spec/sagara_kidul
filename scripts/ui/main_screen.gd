extends Control
## Menu Utama Sagara Kidul (sesuai GDD Storyboard Panel 1 & Panel 2).
## Berisi 4 tombol: PLAY, PETUNJUK, PENGATURAN AUDIO, KELUAR,
## serta pop-up Intro Pembuka (muncul otomatis saat pertama kali klik PLAY).

@onready var play_button: Button = $CenterContainer/MainCard/CardMargin/ContentBox/MenuButtons/PlayButton
@onready var guide_button: Button = $CenterContainer/MainCard/CardMargin/ContentBox/MenuButtons/GuideButton
@onready var audio_button: Button = $CenterContainer/MainCard/CardMargin/ContentBox/MenuButtons/AudioButton
@onready var quit_button: Button = $CenterContainer/MainCard/CardMargin/ContentBox/MenuButtons/QuitButton

# Pop-up Petunjuk
@onready var guide_popup: PanelContainer = $PopupOverlay/GuidePopup
@onready var guide_close_button: Button = $PopupOverlay/GuidePopup/Margin/VBox/CloseGuideButton

# Pop-up Pengaturan Audio
@onready var audio_popup: PanelContainer = $PopupOverlay/AudioPopup
@onready var bgm_slider: HSlider = $PopupOverlay/AudioPopup/Margin/VBox/BgmSlider
@onready var sfx_slider: HSlider = $PopupOverlay/AudioPopup/Margin/VBox/SfxSlider
@onready var bgm_value_label: Label = $PopupOverlay/AudioPopup/Margin/VBox/BgmLabel
@onready var sfx_value_label: Label = $PopupOverlay/AudioPopup/Margin/VBox/SfxLabel
@onready var audio_close_button: Button = $PopupOverlay/AudioPopup/Margin/VBox/CloseAudioButton

# Pop-up Intro Pembuka (1 gambar/panel pengantar singkat sebelum Peta Level)
@onready var intro_popup: PanelContainer = $PopupOverlay/IntroPopup
@onready var intro_next_button: Button = $PopupOverlay/IntroPopup/Margin/VBox/IntroNextButton


func _ready() -> void:
	_hide_all_popups()

	play_button.pressed.connect(_on_play_pressed)
	guide_button.pressed.connect(_on_guide_pressed)
	audio_button.pressed.connect(_on_audio_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	guide_close_button.pressed.connect(_hide_all_popups)
	audio_close_button.pressed.connect(_hide_all_popups)
	intro_next_button.pressed.connect(_on_intro_next_pressed)

	bgm_slider.value = GameManager.bgm_volume
	sfx_slider.value = GameManager.sfx_volume
	_update_audio_labels()
	bgm_slider.value_changed.connect(_on_bgm_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)


func _hide_all_popups() -> void:
	guide_popup.visible = false
	audio_popup.visible = false
	intro_popup.visible = false


func _on_play_pressed() -> void:
	AudioManager.play_sfx("click")
	if not GameManager.has_seen_intro:
		_hide_all_popups()
		intro_popup.visible = true
	else:
		GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_intro_next_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.has_seen_intro = true
	GameManager.save_progress()
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_guide_pressed() -> void:
	AudioManager.play_sfx("click")
	_hide_all_popups()
	guide_popup.visible = true


func _on_audio_pressed() -> void:
	AudioManager.play_sfx("click")
	_hide_all_popups()
	audio_popup.visible = true


func _on_bgm_changed(new_value: float) -> void:
	GameManager.bgm_volume = new_value
	AudioManager.apply_volumes()
	GameManager.save_progress()
	_update_audio_labels()


func _on_sfx_changed(new_value: float) -> void:
	GameManager.sfx_volume = new_value
	AudioManager.apply_volumes()
	AudioManager.play_sfx("click")
	GameManager.save_progress()
	_update_audio_labels()


func _update_audio_labels() -> void:
	bgm_value_label.text = "Volume Musik Latar (BGM): %d%%" % int(round(GameManager.bgm_volume * 100.0))
	sfx_value_label.text = "Volume Efek Suara (SFX): %d%%" % int(round(GameManager.sfx_volume * 100.0))


func _on_quit_pressed() -> void:
	get_tree().quit()
