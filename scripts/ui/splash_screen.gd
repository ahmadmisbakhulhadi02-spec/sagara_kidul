extends Control
## Splash Screen Full Layar Sagara Kidul.
## Menampilkan logo & judul game dengan animasi fade-in halus selama ~2.6 detik,
## lalu otomatis berpindah ke Menu Awal (atau bisa langsung dilewati dengan klik / tombol apa saja).

var is_leaving: bool = false

@onready var custom_splash_bg: TextureRect = $CustomSplashBg
@onready var skip_hint: Label = $SkipHint
@onready var fade_overlay: ColorRect = $FadeOverlay


func _ready() -> void:
	fade_overlay.color = Color(0.02, 0.06, 0.10, 1.0)
	skip_hint.modulate.a = 0.0
	custom_splash_bg.pivot_offset = get_viewport_rect().size * 0.5
	custom_splash_bg.scale = Vector2(1.0, 1.0)

	var intro := create_tween()
	intro.tween_property(fade_overlay, "color:a", 0.0, 0.55)
	intro.parallel().tween_property(custom_splash_bg, "scale", Vector2(1.04, 1.04), 2.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	intro.parallel().tween_property(skip_hint, "modulate:a", 0.9, 0.9)
	intro.tween_interval(0.35)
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
	var out := create_tween()
	out.tween_property(fade_overlay, "color:a", 1.0, 0.35)
	out.tween_callback(func() -> void: GameManager.go_to_scene("res://scenes/main/main.tscn"))
