extends Control
class_name WorldMapCanvas
## Peta Petualangan Full Layar Sagara Kidul (Taman Istana -> Labirin Hutan -> Sungai & Laut Selatan).
## Digambar prosedural bergaya peta ilustrasi Nusantara + garis rute bertitik emas yang menghubungkan 3 titik level.

var level2_unlocked: bool = false
var level3_unlocked: bool = false


func set_unlock_state(lv2: bool, lv3: bool) -> void:
	level2_unlocked = lv2
	level3_unlocked = lv3
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y

	# 1. Laut Samudra Selatan (latar dasar biru-toska hangat di sisi selatan & kanan bawah)
	draw_rect(Rect2(0, 0, w, h), Color(0.10, 0.42, 0.56, 1.0), true)
	# Riak ombak halus di Samudra Selatan
	for y_off in range(int(h * 0.52), int(h), 42):
		for x_off in range(int(w * 0.55), int(w), 130):
			draw_line(Vector2(x_off, y_off), Vector2(x_off + 58, y_off), Color(0.75, 0.94, 1.0, 0.22), 3.0, true)

	# 2. Daratan Tanah Sunda (pulau / semenanjung hijau-emas melengkung dari kiri-atas ke tengah-kanan)
	var shore_poly := PackedVector2Array([
		Vector2(0, 0), Vector2(w * 0.86, 0),
		Vector2(w * 0.90, h * 0.24), Vector2(w * 0.84, h * 0.48),
		Vector2(w * 0.78, h * 0.68), Vector2(w * 0.62, h * 0.84),
		Vector2(w * 0.36, h * 0.90), Vector2(w * 0.14, h * 0.86),
		Vector2(0, h * 0.78)
	])
	draw_colored_polygon(shore_poly, Color(0.86, 0.79, 0.56, 1.0))

	var land_poly := PackedVector2Array([
		Vector2(0, 0), Vector2(w * 0.83, 0),
		Vector2(w * 0.86, h * 0.22), Vector2(w * 0.80, h * 0.46),
		Vector2(w * 0.72, h * 0.64), Vector2(w * 0.56, h * 0.79),
		Vector2(w * 0.32, h * 0.84), Vector2(w * 0.12, h * 0.80),
		Vector2(0, h * 0.72)
	])
	draw_colored_polygon(land_poly, Color(0.32, 0.56, 0.30, 1.0))

	# 3. Wilayah Istana Pakuan (Kiri-Atas — teras taman hijau terang & miniatur atap emas)
	var p1 := Vector2(w * 0.21, h * 0.38)
	draw_circle(p1, 130.0, Color(0.40, 0.66, 0.34, 0.85))
	var roof := PackedVector2Array([
		p1 + Vector2(-58, -56), p1 + Vector2(0, -104), p1 + Vector2(58, -56)
	])
	draw_colored_polygon(roof, Color(0.84, 0.64, 0.20, 1.0))
	draw_polyline(roof + PackedVector2Array([roof[0]]), Color(0.98, 0.88, 0.44, 1.0), 3.0, true)

	# 4. Wilayah Hutan Belantara (Tengah — kanopi hutan lebat berlapis)
	var p2 := Vector2(w * 0.50, h * 0.50)
	var tree_offsets: Array[Vector2] = [
		Vector2(-120, -65), Vector2(-75, -90), Vector2(65, -85), Vector2(115, -40),
		Vector2(-110, 45), Vector2(95, 58), Vector2(-45, 85), Vector2(40, 92)
	]
	for off in tree_offsets:
		draw_circle(p2 + off, 38.0, Color(0.12, 0.32, 0.16, 0.92))
		draw_circle(p2 + off + Vector2(-6, -6), 24.0, Color(0.19, 0.44, 0.22, 0.92))

	# 5. Aliran Sungai dari Hutan menuju Pantai & Laut Selatan (Tengah -> Kanan Bawah)
	var river_pts := PackedVector2Array([
		Vector2(w * 0.48, h * 0.54),
		Vector2(w * 0.58, h * 0.58),
		Vector2(w * 0.66, h * 0.62),
		Vector2(w * 0.74, h * 0.69),
		Vector2(w * 0.82, h * 0.78),
	])
	draw_polyline(river_pts, Color(0.18, 0.64, 0.86, 0.95), 22.0, true)
	draw_polyline(river_pts, Color(0.55, 0.88, 0.98, 0.65), 8.0, true)

	# 6. Garis Rute Bertitik Emas menghubungkan Level 1 -> Level 2 -> Level 3
	var p3 := Vector2(w * 0.79, h * 0.62)
	_draw_dotted_route(p1, p2, Color(0.98, 0.86, 0.36, 0.95) if level2_unlocked else Color(0.85, 0.82, 0.70, 0.45))
	_draw_dotted_route(p2, p3, Color(0.98, 0.86, 0.36, 0.95) if level3_unlocked else Color(0.85, 0.82, 0.70, 0.45))

	# 7. Bingkai Peta Nusantara lembut di tepi layar
	draw_rect(Rect2(10, 10, w - 20, h - 20), Color(0.90, 0.78, 0.36, 0.45), false, 3.0)


func _draw_dotted_route(a: Vector2, b: Vector2, col: Color) -> void:
	var steps: int = 12
	for i in range(1, steps):
		var t: float = float(i) / float(steps)
		var mid: Vector2 = a.lerp(b, t)
		# Lengkungan halus agar rute tidak lurus kaku
		mid.y += sin(t * PI) * 28.0
		draw_circle(mid, 6.5, Color(0.05, 0.12, 0.16, 0.5))
		draw_circle(mid, 5.0, col)
