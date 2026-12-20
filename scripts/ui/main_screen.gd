extends Control
## Menu Awal Full Layar Sagara Kidul (gaya flat-vector tropis senja):
## - Rata tengah: Logo SAGARA KIDUL + 5 tombol (MULAI, KOLEKSI CERITA, PANDUAN, PENGATURAN, KELUAR)
##   dengan efek highlight pil transparan saat di-hover/fokus
## - Pojok kanan bawah: Tombol kecil "Tentang" untuk membuka Pop-up Tentang & Kredit
## - Pop-up modern frosted dark-teal (Pengaturan, Panduan, Tentang & Kredit, Konfirmasi Keluar)

@onready var logo_image: TextureRect = $CenterLayout/CenterVBox/LogoImage
@onready var menu_buttons_box: VBoxContainer = $CenterLayout/CenterVBox/MenuButtons
@onready var play_button: Button = $CenterLayout/CenterVBox/MenuButtons/PlayButton
@onready var story_button: Button = $CenterLayout/CenterVBox/MenuButtons/StoryButton
@onready var guide_button: Button = $CenterLayout/CenterVBox/MenuButtons/GuideButton
@onready var settings_button: Button = $CenterLayout/CenterVBox/MenuButtons/SettingsButton
@onready var quit_button: Button = $CenterLayout/CenterVBox/MenuButtons/QuitButton
@onready var about_button: Button = $BottomRightAbout/AboutButton

@onready var popup_dim: ColorRect = $PopupDim

# Pop-up Pengaturan (Audio + Fullscreen + Tentang & Kredit)
@onready var settings_popup: PanelContainer = $PopupOverlay/SettingsPopup
@onready var bgm_slider: HSlider = $PopupOverlay/SettingsPopup/Margin/VBox/BgmSlider
@onready var sfx_slider: HSlider = $PopupOverlay/SettingsPopup/Margin/VBox/SfxSlider
@onready var bgm_value_label: Label = $PopupOverlay/SettingsPopup/Margin/VBox/BgmLabel
@onready var sfx_value_label: Label = $PopupOverlay/SettingsPopup/Margin/VBox/SfxLabel
@onready var fullscreen_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/FullscreenButton
@onready var open_about_from_settings_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/OpenGuideButton
@onready var settings_close_button: Button = $PopupOverlay/SettingsPopup/Margin/VBox/CloseSettingsButton

# Pop-up Panduan Permainan
@onready var guide_popup: PanelContainer = $PopupOverlay/GuidePopup
@onready var guide_close_button: Button = $PopupOverlay/GuidePopup/Margin/VBox/CloseGuideButton

# Pop-up Tentang & Kredit (1 Halaman Scrollable)
@onready var about_popup: PanelContainer = $PopupOverlay/AboutPopup
@onready var about_scroll: ScrollContainer = $PopupOverlay/AboutPopup/Margin/VBox/AboutScroll
@onready var about_close_button: Button = $PopupOverlay/AboutPopup/Margin/VBox/CloseAboutButton

# Pemutar Motion Komik Opening Cutscene (saat klik "MULAI" pertama kali)
@onready var motion_comic: MotionComicPlayer = $MotionComicPlayer

# Pop-up Konfirmasi Keluar (Yakin Keluar / Lanjut Main)
@onready var quit_popup: PanelContainer = $PopupOverlay/QuitConfirmPopup
@onready var confirm_quit_button: Button = $PopupOverlay/QuitConfirmPopup/Margin/VBox/Buttons/ConfirmQuitButton
@onready var cancel_quit_button: Button = $PopupOverlay/QuitConfirmPopup/Margin/VBox/Buttons/CancelQuitButton


func _ready() -> void:
	_hide_all_popups()
	AudioManager.play_bgm_key("menu")

	play_button.pressed.connect(_on_play_pressed)
	story_button.pressed.connect(_on_story_pressed)
	guide_button.pressed.connect(_on_guide_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	about_button.pressed.connect(_on_about_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	open_about_from_settings_button.pressed.connect(_on_about_pressed)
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

	# Fokus awal halus pada tombol MULAI (menampilkan highlight pil lembut persis referensi)
	play_button.grab_focus()

	# Efek scale halus saat hover tombol menu tengah
	for btn: Button in [play_button, story_button, guide_button, settings_button, quit_button]:
		btn.pivot_offset = btn.custom_minimum_size * 0.5
		btn.mouse_entered.connect(func() -> void:
			btn.grab_focus()
			var t := create_tween()
			t.tween_property(btn, "scale", Vector2(1.04, 1.04), 0.12).set_trans(Tween.TRANS_SINE)
		)
		btn.mouse_exited.connect(func() -> void:
			var t := create_tween()
			t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.12).set_trans(Tween.TRANS_SINE)
		)

	_play_entrance_animation()


func _play_entrance_animation() -> void:
	var from_splash: bool = GameManager.coming_from_splash
	GameManager.coming_from_splash = false

	menu_buttons_box.modulate.a = 0.0
	about_button.modulate.a = 0.0

	var tween := create_tween()
	if not from_splash:
		logo_image.modulate.a = 0.0
		tween.tween_property(logo_image, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(menu_buttons_box, "modulate:a", 1.0, 0.42).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(about_button, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)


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
	target.modulate.a = 0.0
	target.scale = Vector2(0.95, 0.95)
	await get_tree().process_frame
	target.pivot_offset = target.size * 0.5
	var t := create_tween()
	t.tween_property(target, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(target, "scale", Vector2(1.0, 1.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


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


func _on_story_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.story_return_scene = "res://scenes/main/main.tscn"
	GameManager.go_to_scene("res://scenes/ui/story_collection.tscn")


func _on_guide_pressed() -> void:
	AudioManager.play_sfx("click")
	_show_popup(guide_popup)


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
