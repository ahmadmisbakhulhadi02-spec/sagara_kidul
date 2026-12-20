extends HBoxContainer
class_name StarRewardDisplay
## Komponen animasi perolehan 3 Bintang Kuning Keemasan untuk layar Level Selesai (Level 1, 2, & 3).
## Menampilkan 3 slot bintang melengkung (bintang tengah sedikit lebih besar & tinggi):
## bintang yang diraih muncul satu per satu (1 -> 2 -> 3) dengan efek memantul (pop bounce),
## percikan kilau emas (CPUParticles2D), serta efek suara nada bintang naik (ting! ting! ting!)
## lalu ditutup sfx_level_clear.wav.

const TEX_STAR_FILLED: Texture2D = preload("res://assets/ui/ui_star_filled_hd.png")
const TEX_STAR_EMPTY: Texture2D = preload("res://assets/ui/ui_star_empty_hd.png")

var star_slots: Array[Control] = []
var star_rects: Array[TextureRect] = []
var anim_run_id: int = 0


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 18)
	custom_minimum_size = Vector2(0, 108)
	_build_slots()


func _build_slots() -> void:
	if not star_rects.is_empty():
		return

	var sizes: Array[Vector2] = [Vector2(76, 76), Vector2(94, 94), Vector2(76, 76)]
	var y_offsets: Array[float] = [14.0, 0.0, 14.0]

	for i in range(3):
		var slot := Control.new()
		slot.custom_minimum_size = Vector2(sizes[i].x, 104.0)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(slot)
		star_slots.append(slot)

		var tex_rect := TextureRect.new()
		tex_rect.texture = TEX_STAR_EMPTY
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.size = sizes[i]
		tex_rect.position = Vector2(0.0, y_offsets[i])
		tex_rect.pivot_offset = sizes[i] * 0.5
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(tex_rect)
		star_rects.append(tex_rect)


## Memainkan animasi kemunculan bintang satu per satu sesuai jumlah bintang yang diraih (1..3).
func play_stars_animation(earned_stars: int) -> void:
	_build_slots()
	anim_run_id += 1
	var my_run: int = anim_run_id
	var count: int = clampi(earned_stars, 0, 3)

	# Reset semua bintang ke posisi kosong dulu
	for rect in star_rects:
		rect.texture = TEX_STAR_EMPTY
		rect.scale = Vector2.ONE
		rect.rotation_degrees = 0.0
		rect.modulate = Color(0.92, 0.92, 0.92, 0.95)

	await get_tree().create_timer(0.28).timeout
	if not is_inside_tree() or my_run != anim_run_id:
		return

	for i in range(count):
		var rect: TextureRect = star_rects[i]
		rect.texture = TEX_STAR_FILLED
		rect.scale = Vector2(2.15, 2.15)
		rect.rotation_degrees = -18.0 if i % 2 == 0 else 18.0
		rect.modulate = Color(1.6, 1.5, 1.0, 0.0)

		# Efek suara denting bintang emas naik nada (ting! ting! ting!)
		AudioManager.play_star_sfx(i + 1)

		var tw := create_tween().set_parallel(true)
		tw.tween_property(rect, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(rect, "rotation_degrees", 0.0, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(rect, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.24).set_trans(Tween.TRANS_QUAD)

		_spawn_star_sparkles(star_slots[i], rect.position + rect.size * 0.5)

		await get_tree().create_timer(0.36).timeout
		if not is_inside_tree() or my_run != anim_run_id:
			return

	# Tutup dengan suara kemenangan level setelah seluruh bintang selesai muncul
	await get_tree().create_timer(0.14).timeout
	if is_inside_tree() and my_run == anim_run_id:
		AudioManager.play_sfx("level_clear")


func _spawn_star_sparkles(parent_slot: Control, center_pos: Vector2) -> void:
	var burst := CPUParticles2D.new()
	burst.position = center_pos
	burst.emitting = true
	burst.one_shot = true
	burst.explosiveness = 0.92
	burst.amount = 18
	burst.lifetime = 0.72
	burst.direction = Vector2(0, -1)
	burst.spread = 180.0
	burst.gravity = Vector2(0, 140)
	burst.initial_velocity_min = 65.0
	burst.initial_velocity_max = 155.0
	burst.scale_amount_min = 4.0
	burst.scale_amount_max = 8.0
	burst.color = Color(1.0, 0.90, 0.32, 0.96)
	burst.z_index = 20
	parent_slot.add_child(burst)

	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)
