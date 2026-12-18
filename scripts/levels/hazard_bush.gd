extends Area2D
class_name HazardBush
## Rintangan Semak Berduri di Level 1 (Taman Istana).
## - Menyentuh rintangan mengurangi skor -10 dengan cooldown 1.5 detik + blink Kadita + camera shake.
## - Opsi pulsing_thorns: duri mengembang & mengempis pelan secara berkala agar butuh timing saat lewat.

signal hazard_hit(warning_message: String, hit_position: Vector2)

@export var warning_message: String = "Aduh! Hati-hati dengan semak berduri di taman (-10)."
@export var cooldown_seconds: float = 1.5
@export var pulsing_thorns: bool = false
@export var pulse_speed: float = 2.2

var is_on_cooldown: bool = false
var pulse_time: float = 0.0
var base_sprite_scale: Vector2 = Vector2(0.13, 0.13)
var base_col_scale: Vector2 = Vector2.ONE

@onready var sprite: Sprite2D = $Sprite2D
@onready var col_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	base_sprite_scale = sprite.scale
	base_col_scale = col_shape.scale
	pulse_time = randf() * TAU
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if not pulsing_thorns:
		return
	pulse_time += delta * pulse_speed
	# Skala berdenyut halus antara 0.84x hingga 1.24x agar pemain perlu membaca timing saat lewat celah sempit.
	var factor: float = 1.04 + sin(pulse_time) * 0.20
	sprite.scale = base_sprite_scale * factor
	col_shape.scale = base_col_scale * factor


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_on_cooldown:
		return

	is_on_cooldown = true
	body.play_hurt_blink(1.2)
	body.shake_camera(6.0, 0.2)
	hazard_hit.emit(warning_message, body.global_position + Vector2(0, -45))

	sprite.modulate = Color(1.0, 0.55, 0.55, 0.7)
	await get_tree().create_timer(cooldown_seconds).timeout
	sprite.modulate = Color(1, 1, 1, 1)
	is_on_cooldown = false
