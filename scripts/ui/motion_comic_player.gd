extends CanvasLayer
class_name MotionComicPlayer
## Pemutar Motion Komik full-screen sinematik untuk Sagara Kidul.
## - Framing full-screen dengan scrim gradien transparan di atas & bawah (tanpa tombol yang menghalangi narasi).
## - Animasi Tween halus (zoom, pan, shake, mist ungu, kilau kesembuhan, vignette)
##   dengan skala aman agar tepi layar tidak pernah kosong.
## - Efek ketik (typewriter) bertempo santai & ramah anak SD; tekan tombol/klik saat mengetik untuk langsung menampilkan teks penuh.
## - Navigasi penuh lewat keyboard (Spasi/Enter/Panah Kanan/D, Panah Kiri/A, Esc) atau klik layar.

signal comic_finished

const TYPEWRITER_CHARS_PER_SEC: float = 24.0
const TYPEWRITER_MIN_DURATION: float = 1.1
const TYPEWRITER_MAX_DURATION: float = 8.0

var panels: Array[Dictionary] = []
var current_index: int = 0
var comic_title_text: String = ""
var finish_label_text: String = "Selesai"
var active_tween: Tween = null
var typewriter_tween: Tween = null
var is_transitioning: bool = false
var is_typing: bool = false

@onready var root_control: Control = $Root
@onready var stage_viewport: Control = $Root/StageViewport
@onready var motion_layer: Control = $Root/StageViewport/MotionLayer
@onready var atmosphere_backdrop: TextureRect = $Root/StageViewport/MotionLayer/AtmosphereBackdrop
@onready var illustration_texture: TextureRect = $Root/StageViewport/MotionLayer/IllustrationTexture
@onready var purple_mist: ColorRect = $Root/StageViewport/PurpleMist
@onready var radiant_flash: ColorRect = $Root/StageViewport/RadiantFlash
@onready var vignette_overlay: ColorRect = $Root/StageViewport/VignetteOverlay
@onready var transition_fade: ColorRect = $Root/StageViewport/TransitionFade

@onready var comic_title_label: Label = $Root/TopBar/HBox/TitleVBox/ComicTitleLabel
@onready var panel_title_label: Label = $Root/TopBar/HBox/TitleVBox/PanelTitleLabel
@onready var counter_label: Label = $Root/TopBar/HBox/RightControls/CounterLabel
@onready var skip_button: Button = $Root/TopBar/HBox/RightControls/SkipButton

@onready var narrative_label: Label = $Root/BottomBar/VBox/NarrativeCard/NarrativeLabel
@onready var dots_container: HBoxContainer = $Root/BottomBar/VBox/DotsContainer
@onready var hint_label: Label = $Root/BottomBar/VBox/HintLabel


func _ready() -> void:
	root_control.visible = false
	skip_button.pressed.connect(_on_skip_pressed)
	stage_viewport.gui_input.connect(_on_stage_gui_input)
	stage_viewport.resized.connect(_sync_pivot)


func _sync_pivot() -> void:
	if is_instance_valid(motion_layer) and is_instance_valid(stage_viewport):
		motion_layer.pivot_offset = stage_viewport.size * 0.5


func _input(event: InputEvent) -> void:
	if not root_control.visible:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT, KEY_D:
				get_viewport().set_input_as_handled()
				_advance_or_complete_typing()
			KEY_LEFT, KEY_A:
				get_viewport().set_input_as_handled()
				if current_index > 0 and not is_transitioning:
					_go_previous_panel()
			KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				_on_skip_pressed()


func _on_stage_gui_input(event: InputEvent) -> void:
	if not root_control.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_advance_or_complete_typing()


## Memutar rangkaian panel motion komik.
func play_comic(comic_title: String, panel_list: Array[Dictionary], finish_text: String = "Selesai") -> void:
	if panel_list.is_empty():
		comic_finished.emit()
		return

	panels = panel_list
	current_index = 0
	comic_title_text = comic_title
	finish_label_text = finish_text
	comic_title_label.text = comic_title
	comic_title_label.visible = comic_title != ""
	root_control.visible = true
	_sync_pivot()
	_rebuild_dots()

	is_transitioning = true
	transition_fade.color.a = 1.0
	_apply_panel_content(0)
	var fade_in := create_tween()
	fade_in.tween_property(transition_fade, "color:a", 0.0, 0.35)
	fade_in.tween_callback(func() -> void: is_transitioning = false)


func _rebuild_dots() -> void:
	for child in dots_container.get_children():
		child.queue_free()

	var show_dots: bool = panels.size() > 1
	dots_container.visible = show_dots
	if not show_dots:
		return

	for i in range(panels.size()):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(10, 10)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dots_container.add_child(dot)


func _update_progress_indicators() -> void:
	counter_label.text = "%d / %d" % [current_index + 1, panels.size()]
	counter_label.visible = panels.size() > 1

	var dots := dots_container.get_children()
	for i in range(dots.size()):
		var dot: Panel = dots[i] as Panel
		if dot == null:
			continue
		var sb := StyleBoxFlat.new()
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_right = 6
		sb.corner_radius_bottom_left = 6
		if i == current_index:
			dot.custom_minimum_size = Vector2(24, 10)
			sb.bg_color = Color(1.0, 0.88, 0.42, 1.0)
		elif i < current_index:
			dot.custom_minimum_size = Vector2(10, 10)
			sb.bg_color = Color(0.86, 0.72, 0.32, 0.65)
		else:
			dot.custom_minimum_size = Vector2(10, 10)
			sb.bg_color = Color(0.85, 0.92, 0.94, 0.30)
		dot.add_theme_stylebox_override("panel", sb)


func _update_keyboard_hint() -> void:
	var next_action_text: String = finish_label_text if current_index >= panels.size() - 1 else "Lanjut"
	if is_typing:
		next_action_text = "Tampilkan Semua Teks"

	var parts: PackedStringArray = PackedStringArray()
	if current_index > 0:
		parts.append("← / A : Sebelumnya")
	parts.append("Spasi / Enter / → : %s" % next_action_text)
	parts.append("Esc : Lewati")
	hint_label.text = "   •   ".join(parts)


func _transition_to_panel(index: int) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	_stop_typewriter(false)
	var tween := create_tween()
	tween.tween_property(transition_fade, "color:a", 1.0, 0.18)
	tween.tween_callback(func() -> void: _apply_panel_content(index))
	tween.tween_property(transition_fade, "color:a", 0.0, 0.28)
	tween.tween_callback(func() -> void: is_transitioning = false)


func _apply_panel_content(index: int) -> void:
	current_index = clampi(index, 0, panels.size() - 1)
	var data: Dictionary = panels[current_index]

	var panel_title: String = data.get("title", "")
	panel_title_label.text = panel_title
	panel_title_label.visible = panel_title != ""
	_update_progress_indicators()

	# Latar atmosfer gradien lembut sesuai suasana adegan panel (fallback di balik ilustrasi).
	var top_col: Color = data.get("bg_top", Color(0.14, 0.28, 0.24, 1))
	var bottom_col: Color = data.get("bg_bottom", Color(0.24, 0.42, 0.3, 1))
	var grad := Gradient.new()
	grad.colors = PackedColorArray([top_col, bottom_col])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 64
	grad_tex.height = 128
	grad_tex.fill_from = Vector2(0.5, 0.0)
	grad_tex.fill_to = Vector2(0.5, 1.0)
	atmosphere_backdrop.texture = grad_tex

	# Muat ilustrasi komik penuh panel dari res://assets/comics/.
	var image_path: String = data.get("image_path", "")
	if image_path != "" and ResourceLoader.exists(image_path):
		illustration_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		illustration_texture.texture = load(image_path)
	else:
		illustration_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var fallback_path: String = data.get("fallback_image", "res://assets/characters/Kadita_normal_depan.png")
		if ResourceLoader.exists(fallback_path):
			illustration_texture.texture = load(fallback_path)

	var bgm_path: String = data.get("bgm_path", "")
	if bgm_path != "":
		AudioManager.play_bgm(bgm_path)
	var sfx_name: String = data.get("sfx", "")
	if sfx_name != "":
		AudioManager.play_sfx(sfx_name)

	_start_typewriter(data.get("text", ""))
	_play_panel_motion(data.get("motion", "slow_zoom_in"))


func _start_typewriter(full_text: String) -> void:
	_stop_typewriter(false)
	narrative_label.text = full_text
	var total_chars: int = full_text.length()
	if total_chars <= 0:
		narrative_label.visible_characters = -1
		is_typing = false
		_update_keyboard_hint()
		return

	narrative_label.visible_characters = 0
	is_typing = true
	_update_keyboard_hint()
	var duration: float = clampf(float(total_chars) / TYPEWRITER_CHARS_PER_SEC, TYPEWRITER_MIN_DURATION, TYPEWRITER_MAX_DURATION)
	typewriter_tween = create_tween()
	typewriter_tween.tween_property(narrative_label, "visible_characters", total_chars, duration)
	typewriter_tween.tween_callback(func() -> void:
		narrative_label.visible_characters = -1
		is_typing = false
		_update_keyboard_hint()
	)


func _stop_typewriter(show_full_text: bool) -> void:
	if typewriter_tween != null and typewriter_tween.is_running():
		typewriter_tween.kill()
	typewriter_tween = null
	if show_full_text:
		narrative_label.visible_characters = -1
	is_typing = false
	if is_instance_valid(hint_label) and not panels.is_empty():
		_update_keyboard_hint()


func _play_panel_motion(motion_type: String) -> void:
	if active_tween != null and active_tween.is_running():
		active_tween.kill()

	_sync_pivot()
	motion_layer.position = Vector2.ZERO
	motion_layer.scale = Vector2(1.02, 1.02)
	motion_layer.modulate = Color(1, 1, 1, 1)
	purple_mist.visible = false
	purple_mist.color = Color(0.42, 0.14, 0.56, 0.0)
	radiant_flash.visible = false
	radiant_flash.color = Color(1.0, 0.96, 0.78, 0.0)
	vignette_overlay.color = Color(0, 0, 0, 0.0)

	active_tween = create_tween()

	match motion_type:
		"slow_pan_lr":
			# Skala 1.12 memberi margin aman ~76px di kiri & kanan agar tidak pernah muncul celah tepi.
			motion_layer.scale = Vector2(1.12, 1.12)
			motion_layer.position = Vector2(-34, 0)
			active_tween.tween_property(motion_layer, "position", Vector2(34, 0), 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"slow_zoom_in":
			motion_layer.scale = Vector2(1.02, 1.02)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.10, 1.10), 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"slow_zoom_out":
			motion_layer.scale = Vector2(1.11, 1.11)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.03, 1.03), 4.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"slide_and_shake":
			motion_layer.scale = Vector2(1.14, 1.14)
			motion_layer.position = Vector2(-46, 0)
			active_tween.tween_property(motion_layer, "position", Vector2.ZERO, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			for _i in range(4):
				active_tween.tween_property(motion_layer, "position", Vector2(8, -3), 0.05)
				active_tween.tween_property(motion_layer, "position", Vector2(-8, 3), 0.05)
			active_tween.tween_property(motion_layer, "position", Vector2.ZERO, 0.06)
		"cross_fade_purple":
			motion_layer.scale = Vector2(1.03, 1.03)
			purple_mist.visible = true
			purple_mist.position.y = 24.0
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.10, 1.10), 4.0).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(purple_mist, "color:a", 0.32, 2.4)
			active_tween.tween_property(purple_mist, "position:y", -14.0, 4.0).set_trans(Tween.TRANS_SINE)
		"vignette_zoom":
			motion_layer.scale = Vector2(1.02, 1.02)
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.10, 1.10), 4.0).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(vignette_overlay, "color:a", 0.36, 3.0)
		"radiant_glow":
			motion_layer.scale = Vector2(1.03, 1.03)
			radiant_flash.visible = true
			radiant_flash.color = Color(1.0, 0.96, 0.78, 0.52)
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.10, 1.10), 4.2).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(radiant_flash, "color:a", 0.0, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		"shrink_fade":
			# Mulai dari zoom-in lalu mundur halus tanpa pernah mengecil di bawah 1.02 agar tanpa celah hitam.
			motion_layer.scale = Vector2(1.11, 1.11)
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.03, 1.03), 4.0).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(vignette_overlay, "color:a", 0.32, 3.6)


func _advance_or_complete_typing() -> void:
	if is_transitioning:
		return
	if is_typing:
		_stop_typewriter(true)
		return
	if current_index >= panels.size() - 1:
		AudioManager.play_sfx("click")
		_finish_comic()
	else:
		AudioManager.play_sfx("page_turn")
		_transition_to_panel(current_index + 1)


func _go_previous_panel() -> void:
	if is_transitioning or current_index <= 0:
		return
	AudioManager.play_sfx("page_turn")
	_transition_to_panel(current_index - 1)


func _on_skip_pressed() -> void:
	AudioManager.play_sfx("click")
	_finish_comic()


func _finish_comic() -> void:
	if active_tween != null and active_tween.is_running():
		active_tween.kill()
	_stop_typewriter(true)
	is_transitioning = false
	root_control.visible = false
	comic_finished.emit()
