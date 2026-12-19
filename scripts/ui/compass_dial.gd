extends Control
class_name CompassDial
## Dial kompas prosedural bersih (tanpa jarum ganda bertumpuk):
## Lingkaran kompas gelap-emas + mata angin U/T/S/B jelas + 1 jarum besar berputar halus.

var needle_angle: float = PI


func set_needle_angle(angle_rad: float) -> void:
	needle_angle = angle_rad
	queue_redraw()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.46

	# Lingkaran dasar kompas
	draw_circle(c, r + 4.0, Color(0.88, 0.75, 0.34, 0.95))
	draw_circle(c, r, Color(0.05, 0.14, 0.19, 1.0))
	draw_arc(c, r - 6.0, 0.0, TAU, 48, Color(0.42, 0.72, 0.74, 0.35), 2.0)

	# Garis tanda 8 mata angin kecil
	for i in range(8):
		var a: float = float(i) * (TAU / 8.0)
		var dir := Vector2(cos(a), sin(a))
		var inner_len: float = r - (12.0 if i % 2 == 0 else 7.0)
		draw_line(c + dir * inner_len, c + dir * (r - 2.0), Color(0.75, 0.88, 0.86, 0.55), 2.0)

	# 1 Jarum kompas tunggal yang besar, tegas, dan mudah dibaca!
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
		c + side_dir * 6.5,
		c + tip_dir * 2.0,
		c - side_dir * 6.5,
	])
	draw_colored_polygon(tail_poly, Color(0.68, 0.76, 0.78, 0.75))
	draw_colored_polygon(head_poly, Color(1.0, 0.34, 0.22, 1.0))
	draw_circle(c, 6.5, Color(0.98, 0.86, 0.36, 1.0))
