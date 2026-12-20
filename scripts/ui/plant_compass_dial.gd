extends Control
class_name PlantCompassDial
## Kompas Pencari Tanaman (Spoiler-Free) untuk Level 1 (Taman Istana):
## Bergaya flat-vector tropis senada dengan pin Peta Level (ring krem hangat + dial toska gelap).
## Menunjuk arah tanaman terdekat yang belum selesai TANPA membocorkan herbal asli/pengecoh.

var target_angle: float = 0.0
var current_angle: float = 0.0
var has_target: bool = false
var is_very_close: bool = false


func set_target_vector(delta_vec: Vector2, active: bool) -> void:
	has_target = active
	if active and delta_vec.length_squared() > 1.0:
		# Konvensi sudut: 0 = Utara (atas), PI/2 = Timur (kanan), PI = Selatan (bawah)
		target_angle = atan2(delta_vec.x, -delta_vec.y)
		is_very_close = delta_vec.length() < 190.0
	queue_redraw()


func _process(delta: float) -> void:
	if not has_target:
		return
	var diff: float = wrapf(target_angle - current_angle, -PI, PI)
	if absf(diff) > 0.002:
		current_angle = wrapf(current_angle + diff * minf(1.0, delta * 10.0), -PI, PI)
		queue_redraw()


func _draw() -> void:
	var c := Vector2(size.x * 0.5, 54.0)
	var r: float = 45.0

	# Bayangan lembut + bingkai dark-teal + ring krem hangat + dial toska gelap (gaya pin Peta Level)
	draw_circle(c + Vector2(0, 3.0), r + 7.0, Color(0.03, 0.10, 0.12, 0.42))
	draw_circle(c, r + 6.5, Color(0.09, 0.23, 0.26, 1.0))
	draw_circle(c, r + 3.5, Color(0.96, 0.93, 0.84, 1.0))
	draw_circle(c, r - 1.5, Color(0.11, 0.30, 0.34, 0.98))
	draw_arc(c, r - 5.5, 0.0, TAU, 48, Color(0.95, 0.84, 0.48, 0.42), 2.0, true)

	# 8 garis penanda mata angin lembut
	for i in range(8):
		var a: float = float(i) * (TAU / 8.0)
		var dir := Vector2(cos(a), sin(a))
		var inner_len: float = r - (11.0 if i % 2 == 0 else 7.0)
		var tick_col := Color(0.98, 0.89, 0.58, 0.72) if i % 2 == 0 else Color(0.76, 0.90, 0.88, 0.42)
		draw_line(c + dir * inner_len, c + dir * (r - 2.5), tick_col, 2.0, true)

	if has_target:
		var tip_dir := Vector2(sin(current_angle), -cos(current_angle))
		var side_dir := Vector2(cos(current_angle), sin(current_angle))

		var tail_poly := PackedVector2Array([
			c - tip_dir * (r - 20.0),
			c + side_dir * 5.5,
			c + tip_dir * 2.0,
			c - side_dir * 5.5,
		])
		var head_poly := PackedVector2Array([
			c + tip_dir * (r - 10.0),
			c + side_dir * 8.5,
			c - tip_dir * 4.0,
			c - side_dir * 8.5,
		])
		draw_colored_polygon(tail_poly, Color(0.82, 0.88, 0.86, 0.68))
		var needle_col := Color(0.98, 0.84, 0.36, 1.0) if is_very_close else Color(0.42, 0.88, 0.68, 1.0)
		draw_colored_polygon(head_poly, needle_col)
		draw_polyline(head_poly + PackedVector2Array([head_poly[0]]), Color(0.99, 0.95, 0.84, 0.9), 1.5, true)

	# Poros emas hangat di tengah kompas
	draw_circle(c, 7.0, Color(0.10, 0.24, 0.26, 1.0))
	draw_circle(c, 5.4, Color(0.97, 0.80, 0.32, 1.0))
	draw_circle(c, 2.4, Color(1.0, 0.95, 0.76, 1.0))
