extends Area2D
class_name HazardBush
## Rintangan Semak Berduri di Level 1 (Taman Istana).
## Sesuai GDD: menyentuh rintangan mengurangi skor -10 dengan jeda (cooldown) 1-2 detik.

signal hazard_hit(warning_message: String)

@export var warning_message: String = "Aduh! Hati-hati dengan semak berduri di sudut taman (-10)."
@export var cooldown_seconds: float = 1.5

var is_on_cooldown: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_on_cooldown:
		return

	is_on_cooldown = true
	hazard_hit.emit(warning_message)
	# Efek visual singkat pada semak selama masa cooldown (1.5 detik).
	sprite.modulate = Color(1.0, 0.55, 0.55, 0.65)
	await get_tree().create_timer(cooldown_seconds).timeout
	sprite.modulate = Color(1, 1, 1, 1)
	is_on_cooldown = false
