extends Control
## Splash Screen Full Layar Sagara Kidul (gaya flat-vector tropis senja).
## Menampilkan ilustrasi pesisir & logo SAGARA KIDUL di tengah layar, lalu melakukan
## transisi seamless ke Menu Utama (latar sama, logo meluncur ke atas & tombol muncul halus).

var is_leaving: bool = false

@onready var custom_splash_bg: TextureRect = $CustomSplashBg
@onready var center_box: CenterContainer = $CenterBox
@onready var skip_hint: Label = $SkipHint
@onready var fade_overlay: ColorRect = $FadeOverlay


func _ready() -> void:
	fade_overlay.color = Color(0.05, 0.14, 0.16, 1.0)
	skip_hint.modulate.a = 0.0
	custom_splash_bg.pivot_offset = get_viewport_rect().size * 0.5
	custom_splash_bg.scale = Vector2(1.03, 1.03)
	if center_box:
		center_box.pivot_offset = get_viewport_rect().size * 0.5
		center_box.scale = Vector2(0.92, 0.92)
		center_box.modulate.a = 0.0

	var intro := create_tween()
	intro.tween_property(fade_overlay, "color:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE)
	intro.parallel().tween_property(custom_splash_bg, "scale", Vector2(1.0, 1.0), 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if center_box:
		intro.parallel().tween_property(center_box, "modulate:a", 1.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		intro.parallel().tween_property(center_box, "scale", Vector2(1.0, 1.0), 0.95).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	intro.parallel().tween_property(skip_hint, "modulate:a", 0.92, 1.0)
	intro.tween_interval(0.55)
	intro.tween_callback(_go_to_main_menu)


func _unhandled_input(event: InputEvent) -> void:
	if is_leaving:
		return
	if event is InputEventMouseButton and event.pressed:
		_go_to_main_menu()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode != KEY_F11:
			_go_to_main_menu()


func _go_to_main_menu() -> void:
	if is_leaving:
		return
	is_leaving = true
	GameManager.coming_from_splash = true
	var out := create_tween()
	out.tween_property(skip_hint, "modulate:a", 0.0, 0.22)
	if center_box:
		out.parallel().tween_property(center_box, "position:y", -105.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		out.parallel().tween_property(center_box, "scale", Vector2(0.84, 0.84), 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	out.tween_callback(func() -> void: GameManager.go_to_scene("res://scenes/main/main.tscn"))
