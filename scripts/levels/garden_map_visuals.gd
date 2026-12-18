extends Node2D
## Visual Taman Istana Level 1 (2560 x 1600):
## - 10 petak kebun berbingkai batu/kayu (koordinat dipakai level_1 untuk mengacak posisi 10 tanaman!)
## - Jalan setapak batu tersambung utuh dengan cabang berliku ke tiap petak
## - 2 kolam hias bertepian batu dengan riak air animasi & daun teratai
## - Lentera taman istana bercahaya hangat, sinar matahari lembut (sunbeams), pagar, pohon, & bunga.

var anim_time: float = 0.0

# 10 koordinat petak kebun (diacak ke 10 PlantSpot setiap kali mulai/ulang Level 1).
const PLANT_BEDS: Array[Vector2] = [
	Vector2(420, 390),   # Petak 1 (Kiri Atas)
	Vector2(1010, 390),  # Petak 2 (Tengah-Kiri Atas)
	Vector2(1550, 390),  # Petak 3 (Tengah-Kanan Atas)
	Vector2(2140, 390),  # Petak 4 (Kanan Atas)
	Vector2(420, 1210),  # Petak 5 (Kiri Bawah)
	Vector2(1010, 1210), # Petak 6 (Tengah-Kiri Bawah)
	Vector2(1550, 1210), # Petak 7 (Tengah-Kanan Bawah)
	Vector2(2140, 1210), # Petak 8 (Kanan Bawah)
	Vector2(760, 660),   # Petak 9 (Dekat Plaza Barat)
	Vector2(1800, 940),  # Petak 10 (Dekat Plaza Timur)
]

const LANTERN_SPOTS: Array[Vector2] = [
	Vector2(1145, 705), Vector2(1415, 705),
	Vector2(1145, 895), Vector2(1415, 895),
	Vector2(340, 710), Vector2(2220, 710),
	Vector2(1195, 165), Vector2(1365, 165),
]

const FLOWER_SPOTS: Array[Vector2] = [
	Vector2(150, 160), Vector2(160, 560), Vector2(150, 980), Vector2(160, 1460),
	Vector2(2410, 160), Vector2(2420, 620), Vector2(2410, 980), Vector2(2400, 1460),
	Vector2(620, 150), Vector2(920, 150), Vector2(1640, 150), Vector2(1940, 150),
	Vector2(620, 1460), Vector2(920, 1460), Vector2(1640, 1460), Vector2(1940, 1460),
	Vector2(560, 660), Vector2(980, 940), Vector2(1580, 660), Vector2(2020, 940),
]

const TREE_SPOTS: Array[Vector2] = [
	Vector2(125, 320), Vector2(125, 1280),
	Vector2(2435, 320), Vector2(2435, 1280),
	Vector2(500, 125), Vector2(2060, 125),
	Vector2(500, 1485), Vector2(2060, 1485),
]


func _process(delta: float) -> void:
	anim_time += delta * 2.0
	queue_redraw()


func _draw() -> void:
	_draw_connected_stone_paths()
	_draw_garden_beds()
	_draw_ornamental_ponds()
	_draw_lawn_hedges()
	_draw_perimeter_fence_and_gate()
	_draw_flowers_and_trees()
	_draw_lanterns_and_sunbeams()


func _draw_connected_stone_paths() -> void:
	var border_col := Color(0.51, 0.44, 0.35, 1.0)
	var path_col := Color(0.73, 0.67, 0.56, 1.0)
	var paver_col := Color(0.67, 0.61, 0.50, 0.65)

	var segments: Array[Rect2] = [
		Rect2(210, 745, 2140, 110),
		Rect2(1225, 110, 110, 1340),
		Rect2(210, 210, 100, 1180),
		Rect2(2250, 210, 100, 1180),
		Rect2(210, 210, 2140, 96),
		Rect2(210, 1294, 2140, 96),
	]

	for seg in segments:
		draw_rect(seg.grow(8.0), border_col, true)
	draw_circle(Vector2(1280, 800), 124.0, border_col)

	for seg in segments:
		draw_rect(seg, path_col, true)
	draw_circle(Vector2(1280, 800), 116.0, path_col)
	draw_arc(Vector2(1280, 800), 92.0, 0.0, TAU, 48, Color(0.62, 0.55, 0.44, 0.8), 3.0, true)

	for x in range(280, 2280, 72):
		draw_rect(Rect2(x, 772, 42, 24), paver_col, true)
		draw_rect(Rect2(x + 24, 806, 42, 24), paver_col, true)
	for y in range(160, 1400, 72):
		draw_rect(Rect2(1248, y, 26, 40), paver_col, true)
		draw_rect(Rect2(1284, y + 24, 26, 40), paver_col, true)

	for pos in PLANT_BEDS:
		var path_dir_y: float = -1.0 if pos.y < 800.0 else 1.0
		var connector := Rect2(pos.x - 28, pos.y + (path_dir_y * 28.0) - 48.0, 56, 96)
		draw_rect(connector.grow(5.0), border_col, true)
		draw_rect(connector, path_col, true)


func _draw_garden_beds() -> void:
	var frame_outer := Color(0.45, 0.34, 0.24, 1.0)
	var frame_inner := Color(0.60, 0.48, 0.35, 1.0)
	var soil_dark := Color(0.35, 0.26, 0.19, 1.0)
	var soil_soft := Color(0.42, 0.31, 0.23, 1.0)

	for pos in PLANT_BEDS:
		var bed := Rect2(pos.x - 68, pos.y - 50, 136, 104)
		draw_rect(bed.grow(9.0), frame_outer, true)
		draw_rect(bed.grow(5.0), frame_inner, true)
		draw_rect(bed, soil_dark, true)
		draw_rect(bed.grow(-8.0), soil_soft, true)
		for corner in [
			Vector2(bed.position.x - 5, bed.position.y - 5),
			Vector2(bed.end.x + 5, bed.position.y - 5),
			Vector2(bed.position.x - 5, bed.end.y + 5),
			Vector2(bed.end.x + 5, bed.end.y + 5),
		]:
			draw_circle(corner, 8.0, Color(0.68, 0.63, 0.55, 1.0))


func _draw_ornamental_ponds() -> void:
	var ponds: Array[Rect2] = [
		Rect2(650, 420, 230, 140),
		Rect2(1680, 1040, 230, 140),
	]
	var drift: float = sin(anim_time) * 5.0
	for p in ponds:
		draw_rect(p.grow(14.0), Color(0.47, 0.45, 0.40, 1.0), true)
		draw_rect(p.grow(8.0), Color(0.64, 0.61, 0.55, 1.0), true)
		draw_rect(p, Color(0.20, 0.44, 0.50, 1.0), true)
		draw_rect(p.grow(-10.0), Color(0.26, 0.52, 0.58, 1.0), true)

		var c: Vector2 = p.get_center()
		# Daun teratai mengapung halus + riak air animasi
		draw_arc(c + Vector2(-42 + drift * 0.5, -14), 17.0, 0.2, 5.8, 20, Color(0.32, 0.56, 0.35, 1.0), 11.0, true)
		draw_arc(c + Vector2(46 - drift * 0.5, 20), 15.0, 0.6, 6.0, 20, Color(0.32, 0.56, 0.35, 1.0), 10.0, true)
		draw_circle(c + Vector2(-42 + drift * 0.5, -14), 5.0, Color(0.95, 0.78, 0.82, 1.0))
		draw_line(c + Vector2(-12 + drift, 18), c + Vector2(24 + drift, 18), Color(0.80, 0.94, 0.96, 0.52), 2.5)
		draw_line(c + Vector2(4 - drift, -22), c + Vector2(42 - drift, -22), Color(0.80, 0.94, 0.96, 0.48), 2.5)


func _draw_lawn_hedges() -> void:
	var hedges: Array[Rect2] = [
		Rect2(600, 1040, 320, 48),
		Rect2(1640, 512, 320, 48),
	]
	for h in hedges:
		draw_rect(Rect2(h.position + Vector2(4, 10), h.size), Color(0.0, 0.0, 0.0, 0.2), true)
		draw_rect(h, Color(0.16, 0.33, 0.19, 1.0), true)
		draw_rect(h.grow(-6.0), Color(0.23, 0.43, 0.25, 1.0), true)
		for bx in range(int(h.position.x + 24), int(h.end.x - 16), 44):
			draw_circle(Vector2(bx, h.get_center().y - 4), 16.0, Color(0.27, 0.48, 0.28, 1.0))


func _draw_perimeter_fence_and_gate() -> void:
	var wall_dark := Color(0.36, 0.31, 0.26, 1.0)
	var wall_top := Color(0.55, 0.49, 0.42, 1.0)
	var gold_trim := Color(0.80, 0.67, 0.35, 1.0)

	draw_rect(Rect2(0, 0, 1140, 56), wall_dark, true)
	draw_rect(Rect2(1420, 0, 1140, 56), wall_dark, true)
	draw_rect(Rect2(0, 0, 1140, 40), wall_top, true)
	draw_rect(Rect2(1420, 0, 1140, 40), wall_top, true)

	draw_rect(Rect2(0, 1544, 2560, 56), wall_dark, true)
	draw_rect(Rect2(0, 1544, 2560, 36), wall_top, true)
	draw_rect(Rect2(0, 0, 52, 1600), wall_dark, true)
	draw_rect(Rect2(0, 0, 36, 1600), wall_top, true)
	draw_rect(Rect2(2508, 0, 52, 1600), wall_dark, true)
	draw_rect(Rect2(2524, 0, 36, 1600), wall_top, true)

	for px in [1155.0, 1405.0]:
		draw_rect(Rect2(px - 34, 14, 68, 92), wall_dark, true)
		draw_rect(Rect2(px - 26, 22, 52, 74), wall_top, true)
		draw_rect(Rect2(px - 20, 28, 40, 12), gold_trim, true)


func _draw_flowers_and_trees() -> void:
	var flower_colors: Array[Color] = [
		Color(0.95, 0.84, 0.44, 0.92),
		Color(0.96, 0.94, 0.86, 0.92),
		Color(0.92, 0.65, 0.68, 0.90),
	]
	for i in range(FLOWER_SPOTS.size()):
		var fp: Vector2 = FLOWER_SPOTS[i]
		draw_circle(fp, 14.0, Color(0.24, 0.45, 0.25, 0.85))
		var col: Color = flower_colors[i % flower_colors.size()]
		draw_circle(fp + Vector2(-5, -4), 4.0, col)
		draw_circle(fp + Vector2(6, -2), 3.8, col)
		draw_circle(fp + Vector2(0, 5), 4.2, col)

	for tp in TREE_SPOTS:
		draw_circle(tp + Vector2(8, 22), 48.0, Color(0.0, 0.0, 0.0, 0.2))
		draw_circle(tp, 48.0, Color(0.18, 0.36, 0.20, 1.0))
		draw_circle(tp + Vector2(-12, -10), 34.0, Color(0.25, 0.47, 0.26, 1.0))
		draw_circle(tp + Vector2(14, -6), 30.0, Color(0.30, 0.53, 0.29, 1.0))


func _draw_lanterns_and_sunbeams() -> void:
	# Lentera taman istana dengan halo cahaya hangat berdenyut lembut.
	var glow_alpha: float = 0.20 + sin(anim_time * 1.4) * 0.05
	for lp in LANTERN_SPOTS:
		draw_circle(lp, 34.0, Color(1.0, 0.86, 0.45, glow_alpha))
		draw_rect(Rect2(lp.x - 10, lp.y - 10, 20, 20), Color(0.36, 0.30, 0.24, 1.0), true)
		draw_circle(lp, 6.5, Color(1.0, 0.92, 0.58, 0.96))

	# Sinar matahari diagonal (sunbeams) lembut menembus taman istana.
	var beam_col := Color(1.0, 0.96, 0.78, 0.07)
	for bx in [360.0, 1080.0, 1840.0]:
		var poly := PackedVector2Array([
			Vector2(bx, 0),
			Vector2(bx + 190, 0),
			Vector2(bx + 540, 1600),
			Vector2(bx + 340, 1600),
		])
		draw_colored_polygon(poly, beam_col)
