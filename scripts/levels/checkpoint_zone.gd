extends Area2D
class_name CheckpointZone
## Zona titik pengamatan serbaguna untuk Level 2 (Gua, Persimpangan Labirin, Jalan Buntu)
## dan Level 3 (Percabangan Sungai, Ekosistem Muara/Pantai, Rawa Buntu).

signal zone_triggered(zone: CheckpointZone)

@export var zone_id: String = "point_1"
@export var zone_label: String = "Titik Jalur"
@export var neutral_label: String = "?"
@export var hide_label_until_triggered: bool = true
@export_enum("cave", "correct_branch", "dead_end") var zone_type: String = "correct_branch"
@export var requires_cave: bool = false
@export_multiline var feedback_message: String = ""
@export var return_position: Vector2 = Vector2.ZERO

var is_completed: bool = false
var is_cooling_down: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var label: Label = $Label


func _ready() -> void:
	label.text = neutral_label if hide_label_until_triggered else zone_label
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_completed or is_cooling_down:
		return

	zone_triggered.emit(self)

	# Beri jeda singkat untuk jalan buntu agar tidak terpanggil dua kali berturut-turut.
	if zone_type == "dead_end":
		is_cooling_down = true
		await get_tree().create_timer(1.0).timeout
		is_cooling_down = false


func mark_completed() -> void:
	is_completed = true
	label.text = zone_label + " ✓"
	sprite.modulate = Color(0.6, 0.95, 0.72, 0.75)
