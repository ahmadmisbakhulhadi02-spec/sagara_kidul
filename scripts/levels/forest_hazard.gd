extends Area2D
class_name ForestHazard
## Rintangan tumbuhan liar berbahaya untuk Level 2 & Level 3 dengan 3 aset Pixel Art berbeda:
## 1. "daun_jelatang" : stage2_jelatang.png (Daun bergerigi hijau-zaitun dengan bulu halus penyengat).
## 2. "pohon_rengas"  : stage2_rengas.png (Batang gelap dengan tetesan getah beracun & tajuk merah marun-hijau).
## 3. "sulur_rotan"   : stage2_rotan.png (Sulur rotan melingkar dengan duri bengkok tajam).
## Menyediakan slot custom_texture jika nanti ingin diganti file PNG langsung di Inspector.

signal hazard_hit(warning_message: String, hit_position: Vector2)

const TEX_JELATANG: Texture2D = preload("res://assets/objects/stage2_jelatang.png")
const TEX_RENGAS: Texture2D = preload("res://assets/objects/stage2_rengas.png")
const TEX_ROTAN: Texture2D = preload("res://assets/objects/stage2_rotan.png")

@export_enum("daun_jelatang", "pohon_rengas", "sulur_rotan") var hazard_type: String = "daun_jelatang"
@export var custom_texture: Texture2D
@export var warning_message: String = ""
@export var cooldown_seconds: float = 1.5
@export var pulsing_vine: bool = false
@export var pulse_speed: float = 2.4

var is_on_cooldown: bool = false
var flash_tint: Color = Color(1, 1, 1, 1)
var pill_tween: Tween = null
var pulse_time: float = 0.0

@onready var custom_sprite: Sprite2D = $CustomSprite
@onready var proximity_area: Area2D = $ProximityArea
@onready var name_pill: PanelContainer = $NamePill
@onready var name_label: Label = $NamePill/Margin/Label


func _ready() -> void:
	custom_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_sprite.visible = true

	match hazard_type:
		"daun_jelatang":
			name_label.text = "Daun Jelatang"
			custom_sprite.texture = custom_texture if custom_texture != null else TEX_JELATANG
			custom_sprite.scale = Vector2(0.84, 0.84)
			custom_sprite.position = Vector2(0, -4)
			name_pill.position = Vector2(-74, -64)
			if warning_message == "":
				warning_message = "Awas Daun Jelatang (-10)! Bulu halusnya bisa membuat kulit gatal dan perih."
		"pohon_rengas":
			name_label.text = "Pohon Rengas"
			custom_sprite.texture = custom_texture if custom_texture != null else TEX_RENGAS
			custom_sprite.scale = Vector2(0.86, 0.86)
			custom_sprite.position = Vector2(0, -30)
			name_pill.position = Vector2(-74, -96)
			if warning_message == "":
				warning_message = "Awas Pohon Rengas (-10)! Getah hitamnya beracun dan mengiritasi kulit."
		"sulur_rotan":
			name_label.text = "Sulur Rotan Berduri"
			custom_sprite.texture = custom_texture if custom_texture != null else TEX_ROTAN
			custom_sprite.scale = Vector2(0.84, 0.84)
			custom_sprite.position = Vector2(0, -2)
			name_pill.position = Vector2(-74, -62)
			if warning_message == "":
				warning_message = "Awas Sulur Rotan Berduri (-10)! Duri bengkoknya sangat tajam."

	if custom_texture != null and custom_texture.get_width() > 300:
		var s: float = 76.0 / float(custom_texture.get_width())
		custom_sprite.scale = Vector2(s, s)

	if pulsing_vine and hazard_type == "sulur_rotan":
		name_label.text = "Sulur Menjalar"
	pulse_time = randf() * TAU

	name_pill.visible = false
	name_pill.modulate.a = 0.0
	proximity_area.body_entered.connect(_on_proximity_entered)
	proximity_area.body_exited.connect(_on_proximity_exited)

	body_entered.connect(_on_body_entered)
	queue_redraw()


func _process(delta: float) -> void:
	if not pulsing_vine:
		return
	pulse_time += delta * pulse_speed
	var factor: float = 1.05 + sin(pulse_time) * 0.27
	scale = Vector2(factor, factor)
	if name_pill != null:
		name_pill.scale = Vector2(1.0 / factor, 1.0 / factor)


func _on_proximity_entered(body: Node) -> void:
	if body is Player:
		name_pill.visible = true
		if pill_tween != null and pill_tween.is_running():
			pill_tween.kill()
		pill_tween = create_tween()
		pill_tween.tween_property(name_pill, "modulate:a", 1.0, 0.16)


func _on_proximity_exited(body: Node) -> void:
	if body is Player:
		if pill_tween != null and pill_tween.is_running():
			pill_tween.kill()
		pill_tween = create_tween()
		pill_tween.tween_property(name_pill, "modulate:a", 0.0, 0.16)
		pill_tween.tween_callback(func() -> void: name_pill.visible = false)


func _draw() -> void:
	# Bayangan lembut di tanah di bawah tanaman berbahaya
	draw_circle(Vector2(2, 16), 24.0, Color(0, 0, 0, 0.24))


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_on_cooldown:
		return

	is_on_cooldown = true
	body.play_hurt_blink(1.2)
	body.shake_camera(6.0, 0.2)
	hazard_hit.emit(warning_message, body.global_position + Vector2(0, -45))

	flash_tint = Color(1.0, 0.55, 0.55, 0.72)
	custom_sprite.modulate = flash_tint
	await get_tree().create_timer(cooldown_seconds).timeout
	flash_tint = Color(1, 1, 1, 1)
	custom_sprite.modulate = flash_tint
	is_on_cooldown = false
