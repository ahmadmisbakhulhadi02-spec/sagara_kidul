extends Control
## Splash Screen Full Layar Sagara Kidul.
## Menampilkan logo & judul game dengan animasi fade-in halus selama ~2.6 detik,
## lalu otomatis berpindah ke Menu Awal (atau bisa langsung dilewati dengan klik / tombol apa saja).

var is_leaving: bool = false

@onready var content_box: VBoxContainer = $CenterBox/ContentVBox
@onready var skip_hint: Label = $SkipHint
@onready var fade_overlay: ColorRect = $FadeOverlay


func _ready() -> void:
	fade_overlay.color = Color(0.02, 0.06, 0.10, 1.0)
	content_box.modulate.a = 0.0
	content_box.scale = Vector2(0.92, 0.92)
	content_box.pivot_offset = Vector2(360, 180)
	skip_hint.modulate.a = 0.0

	var intro := create_tween()
	intro.tween_property(fade_overlay, "color:a", 0.0, 0.45)
	intro.parallel().tween_property(content_box, "modulate:a", 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	intro.parallel().tween_property(content_box, "scale", Vector2(1.0, 1.0), 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	intro.parallel().tween_property(skip_hint, "modulate:a", 0.85, 0.9)
	intro.tween_interval(1.4)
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
