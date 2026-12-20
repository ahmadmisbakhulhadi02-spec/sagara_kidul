extends CanvasLayer
class_name GameplayOverlay
## Overlay serbaguna untuk semua level (Level 1, 2, 3):
## - Buku Petunjuk (tombol buku / shortcut H atau Tab)
## - Menu Jeda / Pause (tombol Jeda / shortcut Esc) + tombol cepat Suara Aktif/Bisu
## - Efek fade singkat saat kembali ke persimpangan di Level 2 & 3.

@export_multiline var level_hint_text: String = "Ikuti petunjuk pada layar untuk menyelesaikan level ini."

@onready var fade_rect: ColorRect = $FadeRect
@onready var dim_bg: ColorRect = $DimBackground
@onready var hint_panel: PanelContainer = $Center/HintPanel
@onready var hint_body_label: Label = $Center/HintPanel/Margin/VBox/BodyCard/HintBodyLabel
@onready var close_hint_button: Button = $Center/HintPanel/Margin/VBox/CloseHintButton

@onready var pause_panel: PanelContainer = $Center/PausePanel
@onready var resume_button: Button = $Center/PausePanel/Margin/VBox/ResumeButton
@onready var mute_button: Button = $Center/PausePanel/Margin/VBox/MuteButton
@onready var restart_button: Button = $Center/PausePanel/Margin/VBox/RestartButton
@onready var map_button: Button = $Center/PausePanel/Margin/VBox/MapButton
@onready var main_menu_button: Button = $Center/PausePanel/Margin/VBox/MainMenuButton


func _ready() -> void:
	# Tetap merespons input saat tree sedang dijeda (paused).
	process_mode = Node.PROCESS_MODE_ALWAYS
	dim_bg.visible = false
	hint_panel.visible = false
	pause_panel.visible = false
	fade_rect.color = Color(0.03, 0.1, 0.12, 0)

	hint_body_label.text = (
		level_hint_text + "\n\n"
		+ "KONTROL:\n"
		+ "• Gerak: WASD / Panah  |  Interaksi: E / Spasi / Klik Kiri\n"
		+ "• Buku Petunjuk: H / Tab  |  Jeda: Esc\n\n"
		+ "SKOR: Benar +25  |  Salah/Buntu -15  |  Rintangan -10"
	)

	close_hint_button.pressed.connect(close_all)
	resume_button.pressed.connect(close_all)
	mute_button.pressed.connect(_on_mute_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	map_button.pressed.connect(_on_map_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	_update_mute_label()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		if hint_panel.visible or pause_panel.visible:
			close_all()
		else:
			open_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_hint"):
		if hint_panel.visible:
			close_all()
		else:
			open_hint()
		get_viewport().set_input_as_handled()


func _animate_panel_in(panel: Control) -> void:
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.94, 0.94)
	await get_tree().process_frame
	if not is_instance_valid(panel):
		return
	panel.pivot_offset = panel.size * 0.5
	var t := create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(panel, "scale", Vector2(1.0, 1.0), 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func open_hint() -> void:
	AudioManager.play_sfx("click")
	pause_panel.visible = false
	hint_panel.visible = true
	dim_bg.visible = true
	get_tree().paused = true
	_animate_panel_in(hint_panel)


func open_pause() -> void:
	AudioManager.play_sfx("click")
	_update_mute_label()
	hint_panel.visible = false
	pause_panel.visible = true
	dim_bg.visible = true
	get_tree().paused = true
	_animate_panel_in(pause_panel)


func close_all() -> void:
	AudioManager.play_sfx("click")
	hint_panel.visible = false
	pause_panel.visible = false
	dim_bg.visible = false
	get_tree().paused = false


func _on_mute_pressed() -> void:
	var master_idx: int = AudioServer.get_bus_index("Master")
	var now_muted: bool = not AudioServer.is_bus_mute(master_idx)
	AudioServer.set_bus_mute(master_idx, now_muted)
	_update_mute_label()
	if not now_muted:
		AudioManager.play_sfx("click")


func _update_mute_label() -> void:
	var master_idx: int = AudioServer.get_bus_index("Master")
	var is_muted: bool = AudioServer.is_bus_mute(master_idx)
	mute_button.text = "Suara: Bisu (Klik untuk Aktifkan)" if is_muted else "Suara: Aktif (Klik untuk Bisu)"


## Efek fade singkat (0.3 detik) saat pemain kembali ke titik sebelum persimpangan.
func play_brief_fade(on_midpoint: Callable) -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 0.72, 0.14)
	tween.tween_callback(on_midpoint)
	tween.tween_property(fade_rect, "color:a", 0.0, 0.18)


func _on_restart_pressed() -> void:
	AudioManager.play_sfx("click")
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_map_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/ui/level_select.tscn")


func _on_main_menu_pressed() -> void:
	AudioManager.play_sfx("click")
	GameManager.current_level_id = 0
	GameManager.go_to_scene("res://scenes/main/main.tscn")
