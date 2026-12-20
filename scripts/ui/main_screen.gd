extends Control
## Menu Awal Full Layar Sagara Kidul (mengikuti komposisi gambar referensi):
## - Sisi Kiri: Logo "Sagara Kidul" + 3 tombol berbingkai emas-toska (Main, Pengaturan, Keluar)
## - Sisi Kanan: Ilustrasi Putri Kadita (bernapas/mengambang halus) + latar ombak & istana penuh layar
## - Pop-up Pengaturan (Volume BGM/SFX + Toggle Fullscreen + tombol Petunjuk Permainan)
## - Pop-up Konfirmasi Keluar ("Yakin Keluar" & "Lanjut Main")

@onready var play_button: Button = $LayoutMargin/MainHBox/LeftColumn/MenuButtons/PlayButton
@onready var settings_button: Button = $LayoutMargin/MainHBox/LeftColumn/MenuButtons/SettingsButton
@onready var about_button: Button = $LayoutMargin/MainHBox/LeftColumn/MenuButtons/AboutButton
@onready var quit_button: Button = $LayoutMargin/MainHBox/LeftColumn/MenuButtons/QuitButton

@onready var popup_dim: ColorRect = $PopupDim

# Pop-up Pengaturan (Audio + Fullscreen + Petunjuk)
@onready var settings_popup: PanelContainer = $PopupOverlay/SettingsPopup
@onready var bgm_slider: HSlider = $PopupOverlay/SettingsPopup/Margin/VBox/BgmSlider
@onready var sfx_slider: HSlider = $PopupOverlay/SettingsPopup/Margin/VBox/SfxSlider
@onready var bgm_value_label: Label = $PopupOverlay/SettingsPopup/Margin/VBox/BgmLabel
@onready var sfx_value_label: Label = $PopupOverlay/SettingsPopup/Margin/VBox/SfxLabel
@onready var fullscreen_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/FullscreenButton
@onready var open_guide_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/OpenGuideButton
@onready var settings_close_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/CloseSettingsButton

# Pop-up Petunjuk Permainan
@onready var guide_popup: PanelContainer = $PopupOverlay/GuidePopup
@onready var guide_close_button: Button = $PopupOverlay/GuidePopup/Margin/VBox/CloseGuideButton

# Pop-up Tentang & Kredit (1 Halaman Scrollable)
@onready var about_popup: PanelContainer = $PopupOverlay/AboutPopup
@onready var about_scroll: ScrollContainer = $PopupOverlay/AboutPopup/Margin/VBox/AboutScroll
@onready var about_close_button: Button = $PopupOverlay/AboutPopup/Margin/VBox/CloseAboutButton

# Pemutar Motion Komik Opening Cutscene (saat klik "Main" pertama kali)
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer

# Pop-up Konfirmasi Keluar (Yakin Keluar / Lanjut Main)
@onready var quit_popup: PanelContainer = $PopupOverlay/QuitConfirmPopup
@onready var confirm_quit_button: Button = $PopupOverlay/QuitConfirmPopup/Margin/VBox/Buttons/ConfirmQuitButton
@onready var cancel_quit_button: Button = $PopupOverlay/QuitConfirmPopup/Margin/VBox/Buttons/CancelQuitButton


func _ready() -> void:
	_hide_all_popups()
	AudioManager.play_bgm_key("menu")

	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	about_button.pressed.connect(_on_about_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	open_guide_button.pressed.connect(_on_open_guide_pressed)
	settings_close_button.pressed.connect(_hide_all_popups)
	guide_close_button.pressed.connect(_hide_all_popups)
	about_close_button.pressed.connect(_hide_all_popups)
	motion_comic.comic_finished.connect(_on_intro_comic_finished)
	confirm_quit_button.pressed.connect(_on_confirm_quit_pressed)
	cancel_quit_button.pressed.connect(_on_cancel_quit_pressed)

	bgm_slider.value = GameManager.bgm_volume
	sfx_slider.value = GameManager.sfx_volume
	_update_audio_labels()
	_update_fullscreen_label()
	bgm_slider.value_changed.connect(_on_bgm_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	# Efek geser halus saat tombol teks di-hover (gaya Call of the Sea)
	for btn: Button in [play_button, settings_button, about_button, quit_button]:
		btn.mouse_entered.connect(func() -> void:
			var t := create_tween()
			t.tween_property(btn, "position:x", 10.0, 0.14).set_trans(Tween.TRANS_SINE)
		)
		btn.mouse_exited.connect(func() -> void:
			var t := create_tween()
			t.tween_property(btn, "position:x", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
		)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if popup_dim.visible:
			AudioManager.play_sfx("click")
			_hide_all_popups()
			get_viewport().set_input_as_handled()


func _hide_all_popups() -> void:
	popup_dim.visible = false
	settings_popup.visible = false
	guide_popup.visible = false
	about_popup.visible = false
	quit_popup.visible = false


func _show_popup(target: Control) -> void:
	_hide_all_popups()
	popup_dim.visible = true
	target.visible = true


func _on_play_pressed() -> void:
	AudioManager.play_sfx("click")
	if not GameManager.has_seen_intro:
		_hide_all_popups()
		motion_comic.play_comic(
			"PROLOG — KISAH PUTRI KADITA",
			GameManager.get_opening_intro_comic(),
			"Mulai Petualangan ►"
		)
	else:
		GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_intro_comic_finished() -> void:
	GameManager.has_seen_intro = true
	GameManager.save_progress()
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_settings_pressed() -> void:
	AudioManager.play_sfx("click")
	_update_fullscreen_label()
	_show_popup(settings_popup)


func _on_about_pressed() -> void:
	AudioManager.play_sfx("click")
	about_scroll.scroll_vertical = 0
	_show_popup(about_popup)


func _on_open_guide_pressed() -> void:
	AudioManager.play_sfx("click")
	_show_popup(guide_popup)


func _on_fullscreen_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.toggle_fullscreen()
	_update_fullscreen_label()


func _update_fullscreen_label() -> void:
	fullscreen_button.text = "Mode Layar: Layar Penuh (F11)" if GameManager.is_fullscreen() else "Mode Layar: Jendela / Windowed (F11)"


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
	AudioManager.play_sfx("click")
	_show_popup(quit_popup)


func _on_cancel_quit_pressed() -> void:
	AudioManager.play_sfx("click")
	_hide_all_popups()


func _on_confirm_quit_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().quit()
