extends CanvasLayer
class_name MotionComicPlayer
## Pemutar Motion Komik serbaguna untuk Sagara Kidul.
## - Tanpa teks mentah "Visual: ..." di layar pemain.
## - Container ilustrasi penuh panel (siap drag-and-drop file PNG komik ke assets/ui/comic_*.png)
##   dengan latar atmosfer gradien harmonis sementara.
## - Efek transisi fade halus antar-panel + animasi Tween (slow zoom-in, slow pan, shake, mist, vignette).

signal comic_finished

var panels: Array[Dictionary] = []
var current_index: int = 0
var finish_label_text: String = "Selesai"
var active_tween: Tween = null
var is_transitioning: bool = false

@onready var root_control: Control = $Root
@onready var header_title: Label = $Root/Center/Card/Margin/VBox/Header/HeaderTitle
@onready var page_label: Label = $Root/Center/Card/Margin/VBox/Header/PageLabel
@onready var skip_button: Button = $Root/Center/Card/Margin/VBox/Header/SkipButton

@onready var stage_viewport: Control = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport
@onready var motion_layer: Control = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/MotionLayer
@onready var atmosphere_backdrop: TextureRect = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/MotionLayer/AtmosphereBackdrop
@onready var illustration_texture: TextureRect = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/MotionLayer/IllustrationTexture
@onready var purple_mist: ColorRect = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/PurpleMist
@onready var vignette_overlay: ColorRect = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/VignetteOverlay
@onready var transition_fade: ColorRect = $Root/Center/Card/Margin/VBox/StageFrame/StageViewport/TransitionFade

@onready var panel_title_label: Label = $Root/Center/Card/Margin/VBox/PanelTitleLabel
@onready var narrative_label: Label = $Root/Center/Card/Margin/VBox/NarrativeScroll/NarrativeLabel
@onready var prev_button: Button = $Root/Center/Card/Margin/VBox/Footer/PrevButton
@onready var next_button: Button = $Root/Center/Card/Margin/VBox/Footer/NextButton


func _ready() -> void:
	root_control.visible = false
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	skip_button.pressed.connect(_finish_comic)


## Memutar rangkaian panel motion komik.
func play_comic(comic_title: String, panel_list: Array[Dictionary], finish_text: String = "Selesai") -> void:
	if panel_list.is_empty():
		comic_finished.emit()
		return

	panels = panel_list
	current_index = 0
	finish_label_text = finish_text
	header_title.text = comic_title
	root_control.visible = true
	transition_fade.color.a = 1.0
	_apply_panel_content(0)
	var fade_in := create_tween()
	fade_in.tween_property(transition_fade, "color:a", 0.0, 0.35)


func _transition_to_panel(index: int) -> void:
	if is_transitioning:
		return
	is_transitioning = true
	var tween := create_tween()
	tween.tween_property(transition_fade, "color:a", 1.0, 0.18)
	tween.tween_callback(func() -> void: _apply_panel_content(index))
	tween.tween_property(transition_fade, "color:a", 0.0, 0.28)
	tween.tween_callback(func() -> void: is_transitioning = false)


func _apply_panel_content(index: int) -> void:
	current_index = clampi(index, 0, panels.size() - 1)
	var data: Dictionary = panels[current_index]

	page_label.text = "Panel %d / %d" % [current_index + 1, panels.size()]
	panel_title_label.text = data.get("title", "")
	narrative_label.text = data.get("text", "")

	# Buat latar atmosfer gradien lembut sesuai suasana adegan panel.
	var top_col: Color = data.get("bg_top", Color(0.14, 0.28, 0.24, 1))
	var bottom_col: Color = data.get("bg_bottom", Color(0.24, 0.42, 0.3, 1))
	var grad := Gradient.new()
	grad.colors = PackedColorArray([top_col, bottom_col])
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.width = 800
	grad_tex.height = 360
	grad_tex.fill_from = Vector2(0.5, 0.0)
	grad_tex.fill_to = Vector2(0.5, 1.0)
	atmosphere_backdrop.texture = grad_tex

	# Muat ilustrasi komik penuh panel jika sudah tersedia di assets/ui/, atau tampilkan karakter Kadita sementara.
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

	prev_button.visible = current_index > 0
	next_button.text = finish_label_text if current_index >= panels.size() - 1 else "Lanjut >"

	_play_panel_motion(data.get("motion", "slow_zoom_in"))


func _play_panel_motion(motion_type: String) -> void:
	if active_tween != null and active_tween.is_running():
		active_tween.kill()

	motion_layer.position = Vector2.ZERO
	motion_layer.scale = Vector2.ONE
	motion_layer.modulate = Color(1, 1, 1, 1)
	motion_layer.pivot_offset = stage_viewport.size * 0.5
	purple_mist.visible = false
	purple_mist.color = Color(0.42, 0.14, 0.56, 0.0)
	vignette_overlay.color = Color(0, 0, 0, 0.0)

	active_tween = create_tween()

	match motion_type:
		"slow_pan_lr":
			motion_layer.scale = Vector2(1.08, 1.08)
			motion_layer.position = Vector2(-28, 0)
			active_tween.tween_property(motion_layer, "position", Vector2(28, 0), 3.0).set_trans(Tween.TRANS_SINE)
		"slow_zoom_in":
			motion_layer.scale = Vector2(1.0, 1.0)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.08, 1.08), 3.2).set_trans(Tween.TRANS_SINE)
		"slide_and_shake":
			motion_layer.scale = Vector2(1.04, 1.04)
			motion_layer.position = Vector2(-70, 0)
			active_tween.tween_property(motion_layer, "position", Vector2.ZERO, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			for _i in range(4):
				active_tween.tween_property(motion_layer, "position", Vector2(7, -3), 0.05)
				active_tween.tween_property(motion_layer, "position", Vector2(-7, 3), 0.05)
			active_tween.tween_property(motion_layer, "position", Vector2.ZERO, 0.06)
		"cross_fade_purple":
			motion_layer.scale = Vector2(1.02, 1.02)
			purple_mist.visible = true
			purple_mist.position.y = 32.0
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.07, 1.07), 3.0).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(purple_mist, "color:a", 0.34, 2.4)
			active_tween.tween_property(purple_mist, "position:y", -18.0, 3.0).set_trans(Tween.TRANS_SINE)
		"vignette_zoom":
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(1.08, 1.08), 3.2).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(vignette_overlay, "color:a", 0.42, 2.8)
		"shrink_fade":
			motion_layer.scale = Vector2(1.06, 1.06)
			active_tween.set_parallel(true)
			active_tween.tween_property(motion_layer, "scale", Vector2(0.95, 0.95), 3.2).set_trans(Tween.TRANS_SINE)
			active_tween.tween_property(vignette_overlay, "color:a", 0.45, 3.2)


func _on_prev_pressed() -> void:
	AudioManager.play_sfx("click")
	_transition_to_panel(current_index - 1)


func _on_next_pressed() -> void:
	AudioManager.play_sfx("click")
	if current_index >= panels.size() - 1:
		_finish_comic()
	else:
		_transition_to_panel(current_index + 1)


func _finish_comic() -> void:
	if active_tween != null and active_tween.is_running():
		active_tween.kill()
	is_transitioning = false
	root_control.visible = false
	comic_finished.emit()
