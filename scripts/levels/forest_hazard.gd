extends Area2D
class_name ForestHazard
## Rintangan tumbuhan liar berbahaya untuk Level 2 & Level 3 dengan 3 visual berbeda:
## 1. "daun_jelatang" : Daun bergerigi hijau-kuning dengan bulu halus putih penyebab gatal.
## 2. "pohon_rengas"  : Batang gelap + tajuk hijau-merah marun + tetesan getah beracun.
## 3. "sulur_rotan"   : Sulur rotan cokelat-kuning melingkar dengan duri bengkok tajam.
## Menyediakan slot custom_texture jika nanti ingin diganti file PNG langsung di Inspector.

signal hazard_hit(warning_message: String, hit_position: Vector2)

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
	if custom_texture != null:
		custom_sprite.texture = custom_texture
		custom_sprite.visible = true
	else:
		custom_sprite.visible = false

	match hazard_type:
		"daun_jelatang":
			name_label.text = "Daun Jelatang"
			if warning_message == "":
				warning_message = "Awas Daun Jelatang (-10)! Bulu halusnya bisa membuat kulit gatal dan perih."
		"pohon_rengas":
			name_label.text = "Pohon Rengas"
			if warning_message == "":
				warning_message = "Awas Pohon Rengas (-10)! Getah hitamnya beracun dan mengiritasi kulit."
		"sulur_rotan":
			name_label.text = "Sulur Rotan Berduri"
			if warning_message == "":
				warning_message = "Awas Sulur Rotan Berduri (-10)! Duri bengkoknya sangat tajam."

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
	if custom_texture != null:
		return

	# Bayangan bawah
	draw_circle(Vector2(2, 18), 26.0, Color(0, 0, 0, 0.24))

	match hazard_type:
		"daun_jelatang":
			_draw_daun_jelatang()
		"pohon_rengas":
			_draw_pohon_rengas()
		"sulur_rotan":
			_draw_sulur_rotan()


func _draw_daun_jelatang() -> void:
	# Rumpun daun hijau-kekuningan lebar bergerigi + bulu-bulu halus putih-krem di tepi.
	var leaf_dark := Color(0.28, 0.48, 0.17, 1.0) * flash_tint
	var leaf_bright := Color(0.50, 0.72, 0.24, 1.0) * flash_tint
	var hair_col := Color(0.96, 0.96, 0.84, 0.95) * flash_tint

	var angles: Array[float] = [-2.4, -1.5, -0.6, 0.4, 1.5, 2.5]
	for ang in angles:
		var tip := Vector2(cos(ang), sin(ang)) * 32.0
		var side := Vector2(-sin(ang), cos(ang)) * 13.0
		var poly := PackedVector2Array([
			Vector2.ZERO,
			tip * 0.45 + side,
			tip,
			tip * 0.45 - side,
		])
		draw_colored_polygon(poly, leaf_dark)
		draw_colored_polygon(PackedVector2Array([
			Vector2.ZERO,
			tip * 0.42 + side * 0.7,
			tip * 0.88,
			tip * 0.42 - side * 0.7,
		]), leaf_bright)
		# Bulu halus penyengat di tepi daun
		draw_line(tip * 0.75 + side * 0.45, tip * 0.85 + side * 0.85, hair_col, 1.8)
		draw_line(tip * 0.75 - side * 0.45, tip * 0.85 - side * 0.85, hair_col, 1.8)
	draw_circle(Vector2.ZERO, 6.0, Color(0.75, 0.82, 0.30, 1.0) * flash_tint)


func _draw_pohon_rengas() -> void:
	# Batang pohon gelap + tetesan getah cokelat-hitam/amber + tajuk daun marun-gelap.
	var bark := Color(0.28, 0.18, 0.14, 1.0) * flash_tint
	var sap := Color(0.88, 0.42, 0.12, 1.0) * flash_tint
	var canopy_dark := Color(0.32, 0.16, 0.18, 1.0) * flash_tint
	var canopy_red := Color(0.56, 0.24, 0.22, 1.0) * flash_tint
	var canopy_green := Color(0.24, 0.36, 0.20, 1.0) * flash_tint

	# Batang
	draw_rect(Rect2(-9, -6, 18, 30), bark, true)
	# Tetesan getah beracun di batang
	draw_circle(Vector2(-4, 8), 3.6, sap)
	draw_circle(Vector2(5, 14), 3.2, sap)
	# Tajuk berlapis merah marun & hijau tua (khas peringatan Pohon Rengas)
	draw_circle(Vector2(0, -18), 26.0, canopy_dark)
	draw_circle(Vector2(-15, -12), 18.0, canopy_green)
	draw_circle(Vector2(15, -12), 18.0, canopy_green)
	draw_circle(Vector2(0, -24), 20.0, canopy_red)
	draw_circle(Vector2(-8, -26), 10.0, Color(0.72, 0.34, 0.26, 0.9) * flash_tint)


func _draw_sulur_rotan() -> void:
	# Sulur rotan panjang kuning-cokelat melingkar + duri bengkok merah-cokelat.
	var vine_outer := Color(0.46, 0.31, 0.16, 1.0) * flash_tint
	var vine_inner := Color(0.76, 0.58, 0.30, 1.0) * flash_tint
	var thorn_col := Color(0.76, 0.24, 0.16, 1.0) * flash_tint

	var pts := PackedVector2Array([
		Vector2(-32, 12), Vector2(-20, -14), Vector2(0, -22),
		Vector2(22, -10), Vector2(32, 10), Vector2(14, 22),
		Vector2(-12, 18), Vector2(-24, 2), Vector2(-4, -6), Vector2(16, 4),
	])
	draw_polyline(pts, vine_outer, 9.0, true)
	draw_polyline(pts, vine_inner, 5.0, true)

	# Duri-duri tajam di sepanjang sulur rotan
	for i in range(0, pts.size() - 1):
		var mid: Vector2 = (pts[i] + pts[i + 1]) * 0.5
		var dir: Vector2 = (pts[i + 1] - pts[i]).normalized()
		var normal := Vector2(-dir.y, dir.x)
		var thorn := PackedVector2Array([
			mid - dir * 3.5,
			mid + dir * 3.5,
			mid + normal * 12.0,
		])
		draw_colored_polygon(thorn, thorn_col)


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_on_cooldown:
		return

	is_on_cooldown = true
	body.play_hurt_blink(1.2)
	body.shake_camera(6.0, 0.2)
	hazard_hit.emit(warning_message, body.global_position + Vector2(0, -45))

	flash_tint = Color(1.0, 0.55, 0.55, 0.7)
	custom_sprite.modulate = flash_tint
	queue_redraw()
	await get_tree().create_timer(cooldown_seconds).timeout
	flash_tint = Color(1, 1, 1, 1)
	custom_sprite.modulate = flash_tint
	queue_redraw()
	is_on_cooldown = false
