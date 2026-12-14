extends Area2D
class_name HazardBush
## Rintangan Semak Berduri / Tanaman Liar Berbahaya.
## Sesuai GDD & Detail Gameplay:
## - Menyentuh rintangan mengurangi skor -10.
## - Cooldown 1.5 detik + sprite Kadita blink + camera shake ringan.

signal hazard_hit(warning_message: String, hit_position: Vector2)

@export var warning_message: String = "Aduh! Hati-hati dengan semak berduri di taman (-10)."
@export var cooldown_seconds: float = 1.5

var is_on_cooldown: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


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
