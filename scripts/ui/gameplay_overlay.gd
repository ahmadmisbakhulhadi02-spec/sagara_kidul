extends CanvasLayer
class_name GameplayOverlay
## Overlay serbaguna untuk semua level (Level 1, 2, 3):
## - Catatan Petunjuk (tombol buku / shortcut H atau Tab)
## - Menu Jeda / Pause (tombol Jeda / shortcut Esc)
## - Efek fade singkat saat kembali ke persimpangan di Level 2 & 3.

@export_multiline var level_hint_text: String = "Ikuti petunjuk pada layar untuk menyelesaikan level ini."

@onready var fade_rect: ColorRect = $FadeRect
@onready var dim_bg: ColorRect = $DimBackground
@onready var hint_panel: PanelContainer = $Center/HintPanel
@onready var hint_body_label: Label = $Center/HintPanel/Margin/VBox/HintBodyLabel
@onready var close_hint_button: Button = $Center/HintPanel/Margin/VBox/CloseHintButton

@onready var pause_panel: PanelContainer = $Center/PausePanel
@onready var resume_button: Button = $Center/PausePanel/Margin/VBox/ResumeButton
@onready var restart_button: Button = $Center/PausePanel/Margin/VBox/RestartButton
@onready var map_button: Button = $Center/PausePanel/Margin/VBox/MapButton
@onready var main_menu_button: Button = $Center/PausePanel/Margin/VBox/MainMenuButton


func _ready() -> void:
	# Tetap merespons input saat tree sedang dijeda (paused).
	process_mode = Node.PROCESS_MODE_ALWAYS
	dim_bg.visible = false
	hint_panel.visible = false
	pause_panel.visible = false
	fade_rect.color = Color(0, 0, 0, 0)

	hint_body_label.text = (
		level_hint_text + "\n\n"
		+ "KONTROL:\n"
		+ "- Gerak: WASD / Panah  |  Interaksi: E / Spasi / Klik Kiri\n"
		+ "- Catatan Petunjuk: H / Tab  |  Jeda: Esc\n\n"
		+ "SKOR: Benar +25 | Salah/Buntu -15 | Rintangan -10"
	)

	close_hint_button.pressed.connect(close_all)
	resume_button.pressed.connect(close_all)
	restart_button.pressed.connect(_on_restart_pressed)
	map_button.pressed.connect(_on_map_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)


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


func open_hint() -> void:
	AudioManager.play_sfx("click")
	pause_panel.visible = false
	hint_panel.visible = true
	dim_bg.visible = true
	get_tree().paused = true


func open_pause() -> void:
	AudioManager.play_sfx("click")
	hint_panel.visible = false
	pause_panel.visible = true
	dim_bg.visible = true
	get_tree().paused = true


func close_all() -> void:
	AudioManager.play_sfx("click")
	hint_panel.visible = false
	pause_panel.visible = false
	dim_bg.visible = false
	get_tree().paused = false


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
