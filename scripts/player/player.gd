extends CharacterBody2D
class_name Player
## Karakter utama: Player_Kadita (2D Top-Down Pixel Art di seluruh level).
## Menggunakan AnimatedSprite2D (TEXTURE_FILTER_NEAREST) dengan:
## - 4 arah idle: idle_depan, idle_belakang, idle_kiri, idle_kanan (kadita_pixel_spritesheet.png)
## - 4 arah jalan: walk_depan, walk_belakang, walk_kiri, walk_kanan (kadita_pixel_spritesheet.png)
## - Skala seragam (0.62 -> tinggi ~104 px) agar transisi idle & walk mulus tanpa loncatan ukuran,
##   plus efek bobbing langkah ringan, blink saat kena rintangan, dan camera shake.

@export var move_speed: float = 270.0
@export var idle_scale: Vector2 = Vector2(0.62, 0.62)
@export var walk_scale: Vector2 = Vector2(0.62, 0.62)

var can_move: bool = true
var in_cutscene: bool = false
var speed_multiplier: float = 1.0
var is_slippery: bool = false
var last_direction: String = "depan"
var walk_anim_time: float = 0.0
var is_blinking: bool = false

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D

var base_sprite_pos: Vector2 = Vector2(0, -28)


func _ready() -> void:
	base_sprite_pos = anim_sprite.position
	_play_state("idle", last_direction)


func _physics_process(delta: float) -> void:
	if in_cutscene:
		velocity = Vector2.ZERO
		return

	if not can_move:
		velocity = Vector2.ZERO
		move_and_slide()
		_play_state("idle", last_direction)
		_reset_walk_visual(delta)
		return

	var input_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_slippery:
		var target_vel: Vector2 = input_direction * move_speed * 1.18
		var grip: float = 2.6 if input_direction.length() > 0.05 else 1.5
		velocity = velocity.lerp(target_vel, clampf(delta * grip, 0.0, 1.0))
	else:
		velocity = input_direction * move_speed * speed_multiplier
	move_and_slide()

	if input_direction.length() > 0.05:
		# Tentukan arah hadap dominan (4 arah).
		if abs(input_direction.x) >= abs(input_direction.y):
			last_direction = "kiri" if input_direction.x < 0.0 else "kanan"
		else:
			last_direction = "belakang" if input_direction.y < 0.0 else "depan"

		_play_state("walk", last_direction)

		# Bobbing langkah super ringan agar gerak makin hidup.
		walk_anim_time += delta * 12.0
		anim_sprite.position.y = base_sprite_pos.y - abs(sin(walk_anim_time)) * 3.5
	else:
		_play_state("idle", last_direction)
		_reset_walk_visual(delta)


func _play_state(state_prefix: String, direction_name: String) -> void:
	var anim_name: String = state_prefix + "_" + direction_name
	var target_scale: Vector2 = walk_scale if state_prefix == "walk" else idle_scale
	if anim_sprite.scale != target_scale:
		anim_sprite.scale = target_scale
	if anim_sprite.animation != anim_name or not anim_sprite.is_playing():
		anim_sprite.play(anim_name)


func _reset_walk_visual(delta: float) -> void:
	anim_sprite.position.y = lerpf(anim_sprite.position.y, base_sprite_pos.y, delta * 12.0)


func set_speed_multiplier(mult: float) -> void:
	speed_multiplier = clampf(mult, 0.35, 1.5)


func set_slippery(active: bool) -> void:
	is_slippery = active


func play_cutscene_anim(state_prefix: String, direction_name: String) -> void:
	last_direction = direction_name
	_play_state(state_prefix, direction_name)


func set_camera_zoom(target_zoom: Vector2, duration: float = 0.8) -> void:
	if camera == null:
		return
	var tween := create_tween()
	tween.tween_property(camera, "zoom", target_zoom, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	if camera == null:
		return
	camera.limit_left = left
	camera.limit_top = top
	camera.limit_right = right
	camera.limit_bottom = bottom


## Efek blink saat Putri Kadita tersenggol semak berduri / tanaman berbahaya.
func play_hurt_blink(duration: float = 1.2) -> void:
	if is_blinking:
		return
	is_blinking = true
	var tween := create_tween()
	var steps: int = 6
	var step_time: float = duration / float(steps * 2)
	for _i in range(steps):
		tween.tween_property(anim_sprite, "modulate", Color(1.0, 0.45, 0.45, 0.55), step_time)
		tween.tween_property(anim_sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), step_time)
	await tween.finished
	is_blinking = false


## Efek goyangan kamera ringan saat salah pilih atau menyentuh rintangan.
func shake_camera(intensity: float = 7.0, duration: float = 0.22) -> void:
	if camera == null:
		return
	var tween := create_tween()
	var steps: int = 5
	var step_time: float = duration / float(steps)
	for _i in range(steps):
		var offset_vec := Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))
		tween.tween_property(camera, "offset", offset_vec, step_time)
	tween.tween_property(camera, "offset", Vector2.ZERO, 0.05)
