extends Control
class_name CompassDial
## Dial kompas bergaya flat-vector tropis (senada dengan pin Peta Level):
## Bayangan lembut + bingkai dark-teal + ring krem hangat + dial toska gelap + jarum emas-karang tegas.

var needle_angle: float = PI


func set_needle_angle(angle_rad: float) -> void:
	needle_angle = angle_rad
	queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.45

	# Bayangan lembut + bingkai luar dark-teal + ring krem hangat (identik gaya pin Peta Level)
	draw_circle(c + Vector2(0, 3.0), r + 7.0, Color(0.03, 0.10, 0.12, 0.42))
	draw_circle(c, r + 6.5, Color(0.09, 0.23, 0.26, 1.0))
	draw_circle(c, r + 3.5, Color(0.96, 0.93, 0.84, 1.0))
	draw_circle(c, r - 1.5, Color(0.11, 0.30, 0.34, 0.98))
	draw_arc(c, r - 6.0, 0.0, TAU, 48, Color(0.95, 0.84, 0.48, 0.42), 2.0, true)

	# 8 garis tanda mata angin emas-krem lembut
	for i in range(8):
		var a: float = float(i) * (TAU / 8.0)
		var dir := Vector2(cos(a), sin(a))
		var inner_len: float = r - (12.5 if i % 2 == 0 else 7.5)
		var tick_col := Color(0.98, 0.89, 0.58, 0.78) if i % 2 == 0 else Color(0.76, 0.90, 0.88, 0.45)
		draw_line(c + dir * inner_len, c + dir * (r - 2.5), tick_col, 2.0, true)

	# 1 Jarum kompas tunggal yang tegas dan mudah dibaca anak SD
	var tip_dir := Vector2(sin(needle_angle), -cos(needle_angle))
	var side_dir := Vector2(cos(needle_angle), sin(needle_angle))

	var head_poly := PackedVector2Array([
		c + tip_dir * (r - 14.0),
		c + side_dir * 9.0,
		c - tip_dir * 4.0,
		c - side_dir * 9.0,
	])
	var tail_poly := PackedVector2Array([
		c - tip_dir * (r - 22.0),
		c + side_dir * 6.0,
		c + tip_dir * 2.0,
		c - side_dir * 6.0,
	])
	draw_colored_polygon(tail_poly, Color(0.82, 0.88, 0.86, 0.72))
	draw_colored_polygon(head_poly, Color(0.96, 0.44, 0.28, 1.0))
	draw_polyline(head_poly + PackedVector2Array([head_poly[0]]), Color(0.99, 0.95, 0.84, 0.85), 1.4, true)

	# Poros emas hangat di tengah
	draw_circle(c, 7.5, Color(0.10, 0.24, 0.26, 1.0))
	draw_circle(c, 5.8, Color(0.97, 0.80, 0.32, 1.0))
	draw_circle(c, 2.5, Color(1.0, 0.95, 0.76, 1.0))
