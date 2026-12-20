extends Area2D
class_name PlantSpot
## Objek tanaman Level 1 (Taman Istana) sesuai Alur Interaksi 3 Tahap:
## 1. Mendekat -> muncul panel gelap semi-transparan berisi nama tanaman & "[E] Periksa" + Tween skala 1.0 -> 1.1.
## 2. Klik / tekan E -> buka Kartu Petunjuk Singkat (Pratinjau: Pilih / Batal).
## 3. Klik Pilih -> efek kilau (+25) atau koreksi (-15), lalu ditandai selesai agar tidak diklik ulang.

signal plant_interacted(plant: PlantSpot)

@export var plant_name: String = "Tanaman"
@export var plant_texture: Texture2D
@export var card_texture: Texture2D
@export_multiline var hint_description: String = "Ciri netral tanaman."
@export var is_skin_herbal: bool = true
@export_multiline var edu_title: String = "Manfaat & Cara Pakai"
@export_multiline var edu_body: String = "Penjelasan edukasi tanaman."

var player_in_range: bool = false
var mouse_hovered: bool = false
var is_resolved: bool = false
var has_been_inspected: bool = false
var last_choice_correct: bool = false
var sway_phase: float = 0.0
var base_scale: Vector2 = Vector2(0.125, 0.125)
var scale_tween: Tween = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var hover_panel: PanelContainer = $HoverPanel
@onready var name_label: Label = $HoverPanel/Margin/HoverBox/NameLabel
@onready var prompt_label: Label = $HoverPanel/Margin/HoverBox/PromptLabel
@onready var status_panel: PanelContainer = $StatusPanel
@onready var status_badge: Label = $StatusPanel/Margin/StatusBadge


func _ready() -> void:
	sway_phase = randf() * TAU
	base_scale = sprite.scale
	if plant_texture != null:
		sprite.texture = plant_texture

	name_label.text = plant_name
	hover_panel.visible = false
	status_panel.visible = false

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)


func get_card_texture() -> Texture2D:
	return card_texture if card_texture != null else sprite.texture


func _process(delta: float) -> void:
	# Gerak goyangan angin super halus agar tanaman terasa hidup.
	sway_phase += delta * 1.8
	sprite.rotation = sin(sway_phase) * 0.022


func _unhandled_input(event: InputEvent) -> void:
	if not player_in_range:
		return

	if event.is_action_pressed("interact"):
		plant_interacted.emit(self)
		get_viewport().set_input_as_handled()


func _on_body_entered(body: Node) -> void:
	if body is Player:
		player_in_range = true
		prompt_label.text = "[E] Lihat Hasil" if is_resolved else "[E] Periksa"
		hover_panel.visible = true
		_update_interact_highlight()


func _on_body_exited(body: Node) -> void:
	if body is Player:
		player_in_range = false
		hover_panel.visible = false
		_update_interact_highlight()


func _on_mouse_entered() -> void:
	mouse_hovered = true
	_update_interact_highlight()


func _on_mouse_exited() -> void:
	mouse_hovered = false
	_update_interact_highlight()


## Efek visual: Sprite tanaman membesar halus (Tween skala 1.0 -> 1.1) saat dapat diinteraksi.
func _update_interact_highlight() -> void:
	var target_scale: Vector2 = base_scale * 1.1 if (player_in_range or mouse_hovered) else base_scale
	if scale_tween != null and scale_tween.is_running():
		scale_tween.kill()
	scale_tween = create_tween()
	scale_tween.tween_property(sprite, "scale", target_scale, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		plant_interacted.emit(self)


## Dipanggil saat tanaman benar dipilih (+25): efek kilau emas/hijau lalu tandai selesai.
func mark_as_correct() -> void:
	is_resolved = true
	last_choice_correct = true
	prompt_label.text = "[E] Lihat Hasil"
	hover_panel.visible = player_in_range
	status_badge.text = plant_name + " ✓"
	status_badge.add_theme_color_override("font_color", Color(0.55, 0.98, 0.65, 1))
	status_panel.visible = true

	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color(1.4, 1.45, 0.85, 1.0), 0.18)
	tween.tween_property(sprite, "scale", base_scale * 1.18, 0.15)
	tween.tween_property(sprite, "scale", base_scale, 0.18)
	tween.tween_property(sprite, "modulate", Color(0.75, 0.95, 0.78, 0.7), 0.25)


## Dipanggil saat tanaman pengecoh dipilih (-15): tandai sudah dicoba agar tidak kena penalti 2x.
func mark_as_tried_wrong() -> void:
	is_resolved = true
	last_choice_correct = false
	prompt_label.text = "[E] Lihat Hasil"
	hover_panel.visible = player_in_range
	status_badge.text = plant_name + " ✗"
	status_badge.add_theme_color_override("font_color", Color(1.0, 0.72, 0.48, 1))
	status_panel.visible = true

	var tween := create_tween()
	tween.tween_property(sprite, "scale", base_scale, 0.12)
	tween.tween_property(sprite, "modulate", Color(1.0, 0.65, 0.55, 0.85), 0.15)
	tween.tween_property(sprite, "modulate", Color(0.72, 0.72, 0.72, 0.65), 0.25)
