extends Area2D
class_name PlantSpot
## Objek tanaman yang bisa diperiksa Putri Kadita di Level 1 (Taman Istana).
## Pemain dapat mendekat lalu tekan E / Spasi, atau klik kiri pada tanaman.

signal plant_interacted(plant: PlantSpot)

@export var plant_name: String = "Tanaman"
@export_multiline var plant_description: String = "Deskripsi singkat manfaat tanaman."
@export var is_skin_herbal: bool = true
@export var feedback_correct: String = "Benar! Tanaman ini bermanfaat untuk perawatan kulit."
@export var feedback_wrong: String = "Kurang tepat, tanaman ini biasa dipakai sebagai bumbu dapur."

var player_in_range: bool = false
var is_collected: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var name_label: Label = $NameLabel
@onready var prompt_label: Label = $PromptLabel


func _ready() -> void:
	# Sembunyikan nama asli tanaman sebelum diperiksa agar pemain harus membaca Kartu Info.
	name_label.text = "Tanaman ?"
	prompt_label.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	input_event.connect(_on_input_event)


func _unhandled_input(event: InputEvent) -> void:
	if is_collected or not player_in_range:
		return

	if event.is_action_pressed("interact"):
		plant_interacted.emit(self)
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node) -> void:
	if body is Player and not is_collected:
		player_in_range = true
		prompt_label.visible = true


func _on_body_exited(body: Node) -> void:
	if body is Player:
		player_in_range = false
		prompt_label.visible = false


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if is_collected:
		return

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		plant_interacted.emit(self)


## Dipanggil oleh Level 1 setelah tanaman herbal kulit berhasil diambil (sekali klaim).
func mark_as_collected() -> void:
	is_collected = true
	player_in_range = false
	prompt_label.visible = false
	name_label.text = plant_name + " ✓"
	sprite.modulate = Color(0.65, 0.9, 0.72, 0.55)


## Menampilkan nama tanaman setelah pemain memeriksanya (baik diambil maupun dilewati).
func reveal_name() -> void:
	if not is_collected:
		name_label.text = plant_name
