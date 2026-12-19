extends Node2D
## Peta Labirin Tengah Hutan Level 2 (6720 x 5670 px, grid 70 px = 96 x 81 sel, koridor 140 px):
## - Fase 1 (Pra-Gua): Mini-labirin utara dari Start (3080, 385) menuju Gua Pertapaan (1120, 980)
##   dengan 3 cabang palsu buntu sebelum Gua.
## - Fase 2 (Pasca-Gua): Alur peta berliku lebih rumit dengan 5 cabang buntu panjang menuju
##   Sungai biru beriak diagonal di pojok kiri bawah (Titik 4: 1085, 5040).
## - Dekorasi hutan hidup: pepohonan berlapis, jamur hutan, pakis, akar pohon, & sunbeams.

const CELL: int = 70
const GRID_W: int = 96
const GRID_H: int = 81

var walkable_grid: Array = []

# Segmen jalur (col, row, width_cells, height_cells — koridor 2 sel = 140 px).
const CORRIDOR_CELLS: Array[Rect2i] = [
	# === FASE 1: START (44, 5.5) -> MINI-LABIRIN UTARA -> GUA (16, 14) ===
	Rect2i(43, 4, 2, 11),  # Turun dari Start (x: 3010..3150, y: 280..1050)
	# Cabang Palsu Pra-Gua 1 (Timur -> Utara -> Timur panjang!)
	Rect2i(44, 10, 14, 2), # Timur dari jalur start
	Rect2i(56, 3, 2, 9),   # Naik ke utara
	Rect2i(56, 3, 14, 2),  # Timur panjang ke barikade (4860, 280)
	# Jalur utama Pra-Gua ke Barat + RUANG LUAS 1 (6x5 sel)
	Rect2i(35, 13, 10, 2), # Barat
	Rect2i(30, 14, 6, 5),  # Ruang Hutan Luas 1 (Pra-Gua: x: 2100..2520, y: 980..1330)
	# Cabang Palsu Pra-Gua 2 (Selatan lalu Timur panjang!)
	Rect2i(35, 16, 2, 7),  # Turun palsu
	Rect2i(35, 21, 16, 2), # Timur panjang ke barikade (3530, 1540)
	# Masuk sisi timur loop kiri-atas
	Rect2i(27, 16, 6, 2),

	# Area Simpangan Lingkaran kiri-atas (Gua di sisi barat loop: 1120, 980)
	Rect2i(15, 9, 14, 2),  # Atas loop
	Rect2i(15, 9, 2, 15),  # Kiri loop (Gua di 1120, 980)
	Rect2i(27, 9, 2, 15),  # Kanan loop
	Rect2i(15, 22, 14, 2), # Bawah loop
	# Cabang Palsu Pra-Gua 3 (Utara dari atas loop lalu Barat panjang!)
	Rect2i(21, 2, 2, 8),   # Naik dari atas loop
	Rect2i(4, 2, 19, 2),   # Barat panjang ke barikade (320, 210)

	# === FASE 2: GERBANG AKAR (22, 26) -> LABIRIN SELATAN MENUJU SUNGAI ===
	Rect2i(21, 23, 2, 13), # Turun ke Simpangan Tengah-Kiri (1540, 2450)

	# Cabang Buntu 1 (Kiri-Tengah panjang!)
	Rect2i(11, 34, 12, 2),
	Rect2i(11, 34, 2, 16),
	Rect2i(2, 48, 11, 2),  # Barat panjang ke barikade (180, 3430)

	# Jalur Benar Simpangan 1 -> lengkungan besar tengah-kanan + RUANG LUAS 2 -> Simpangan Tengah-Kanan (4270, 2940)
	Rect2i(22, 34, 13, 2),
	Rect2i(33, 34, 2, 9),  # Titik 2: (2380, 2870)
	Rect2i(33, 41, 8, 2),
	Rect2i(39, 29, 2, 14),
	Rect2i(39, 29, 10, 2),
	Rect2i(46, 25, 6, 5),  # Ruang Hutan Luas 2 (Lengkungan Tengah: x: 3220..3640, y: 1750..2100)
	Rect2i(47, 26, 15, 2),
	# Cabang Buntu Tambahan 4 (Utara dari puncak lengkungan tengah + Timur panjang!)
	Rect2i(53, 18, 2, 9),
	Rect2i(53, 18, 18, 2), # Timur panjang ke barikade (4930, 1330)
	Rect2i(60, 26, 2, 17), # Turun ke Simpangan Tengah-Kanan (4270, 2940)

	# Cabang Buntu 2 (Kanan-Jauh sangat panjang + kait Selatan panjang!)
	Rect2i(61, 41, 15, 2),
	Rect2i(74, 38, 2, 5),
	Rect2i(74, 38, 16, 2),
	Rect2i(88, 38, 2, 20), # Selatan panjang ke barikade (6230, 4020)

	# Jalur Benar Simpangan 2 -> turun berliku ke Simpangan Bawah-Tengah (2870, 4340)
	Rect2i(54, 41, 8, 2),
	Rect2i(54, 41, 2, 15), # Titik 3: (3850, 3780)
	Rect2i(46, 54, 10, 2),
	Rect2i(46, 51, 2, 5),
	Rect2i(40, 51, 8, 2),
	Rect2i(40, 51, 2, 12), # Turun ke Simpangan Bawah-Tengah (2870, 4340)
	# Cabang Buntu Tambahan 5 (Barat panjang dari koridor tengah-bawah!)
	Rect2i(21, 51, 20, 2), # Barat panjang ke barikade (1510, 3640)

	# Cabang Buntu 3 (Kanan-Bawah panjang + kait Utara panjang!)
	Rect2i(41, 61, 14, 2),
	Rect2i(53, 61, 2, 5),
	Rect2i(53, 64, 16, 2),
	Rect2i(67, 49, 2, 17), # Utara panjang ke barikade (4760, 3470)

	# Jalur Benar Simpangan 3 + RUANG LUAS 3 -> menuju Sungai biru beriak di pojok kiri bawah!
	Rect2i(33, 61, 9, 2),
	Rect2i(33, 61, 2, 12),
	Rect2i(21, 69, 6, 5),  # Ruang Hutan Luas 3 (Menjelang Sungai: x: 1470..1890, y: 4830..5180)
	Rect2i(14, 71, 21, 2), # Lurus Barat menuju Tepi Sungai (Titik 4: 1085, 5040)
]

# Batu berlumut HANYA di pintu masuk 3 jalur benar (+25) — tidak pernah di jalan buntu!
const MOSS_CLUE_SPOTS: Array[Vector2] = [
	Vector2(1740, 2450), Vector2(1940, 2450), # Pintu masuk Jalur Benar 2
	Vector2(3850, 3120), Vector2(3850, 3310), # Pintu masuk Jalur Benar 3
	Vector2(2380, 4490), Vector2(2380, 4740), # Pintu masuk Jalur Benar 4 (menuju Sungai)
]

# Barikade kayu tumbang & batu besar di ujung semua 8 jalan buntu (terlihat jelas ~220px sebelum trigger!).
const DEAD_END_BARRICADES: Array[Vector2] = [
	Vector2(4860, 280),  # Pra-Gua 1
	Vector2(3530, 1540), # Pra-Gua 2
	Vector2(320, 210),   # Pra-Gua 3
	Vector2(180, 3430),  # Buntu 1 (kiri tengah)
	Vector2(6230, 4020), # Buntu 2 (kanan jauh)
	Vector2(4760, 3470), # Buntu 3 (kanan bawah)
	Vector2(4930, 1330), # Buntu 4 (utara lengkungan)
	Vector2(1510, 3640), # Buntu 5 (barat tengah)
]


func _init() -> void:
	_build_walkable_grid()


func _build_walkable_grid() -> void:
	walkable_grid.clear()
	for _y in range(GRID_H):
		var row: Array[bool] = []
		row.resize(GRID_W)
		row.fill(false)
		walkable_grid.append(row)

	for rect in CORRIDOR_CELLS:
		for gy in range(rect.position.y, rect.position.y + rect.size.y):
			for gx in range(rect.position.x, rect.position.x + rect.size.x):
				if gx >= 0 and gx < GRID_W and gy >= 0 and gy < GRID_H:
					walkable_grid[gy][gx] = true


func populate_wall_collisions(walls_body: StaticBody2D) -> void:
	for gy in range(GRID_H):
		var run_start: int = -1
		for gx in range(GRID_W + 1):
			var is_wall: bool = true if gx == GRID_W else (not walkable_grid[gy][gx])
			if is_wall and gx < GRID_W and run_start == -1:
				run_start = gx
			elif (not is_wall or gx == GRID_W) and run_start != -1:
				var run_len: int = gx - run_start
				var shape := RectangleShape2D.new()
				shape.size = Vector2(run_len * CELL, CELL)
				var col := CollisionShape2D.new()
				col.shape = shape
				col.position = Vector2((run_start + run_len * 0.5) * CELL, (gy + 0.5) * CELL)
				walls_body.add_child(col)
				run_start = -1


func _draw() -> void:
	_draw_trails()
	_draw_forest_canopy_and_props()
	_draw_bottom_left_river()
	_draw_moss_clues()
	_draw_dead_end_barricades()
	_draw_sunbeams()


func _draw_trails() -> void:
	var border_col := Color(0.70, 0.63, 0.43, 1.0)
	var dirt_col := Color(0.43, 0.37, 0.27, 1.0)
	var center_col := Color(0.49, 0.42, 0.31, 0.65)

	for rect in CORRIDOR_CELLS:
		var px := Rect2(rect.position.x * CELL, rect.position.y * CELL, rect.size.x * CELL, rect.size.y * CELL)
		draw_rect(px.grow(8.0), border_col, true)
	for rect in CORRIDOR_CELLS:
		var px := Rect2(rect.position.x * CELL, rect.position.y * CELL, rect.size.x * CELL, rect.size.y * CELL)
		draw_rect(px, dirt_col, true)
	for rect in CORRIDOR_CELLS:
		var px := Rect2(rect.position.x * CELL, rect.position.y * CELL, rect.size.x * CELL, rect.size.y * CELL)
		draw_rect(px.grow(-20.0), center_col, true)


func _draw_forest_canopy_and_props() -> void:
	var tree_dark := Color(0.10, 0.23, 0.12, 1.0)
	var tree_mid := Color(0.16, 0.34, 0.18, 1.0)
	var tree_light := Color(0.23, 0.44, 0.23, 1.0)

	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if walkable_grid[gy][gx]:
				continue
			if gx <= 15 and gy >= 62:
				continue
			var near_trail: bool = _is_near_walkable(gx, gy, 2)
			if not near_trail and ((gx + gy) % 2 != 0):
				continue

			var cx: float = (gx + 0.5) * CELL
			var cy: float = (gy + 0.5) * CELL
			var jx: float = float(((gx * 17 + gy * 11) % 15) - 7)
			var jy: float = float(((gx * 7 + gy * 19) % 15) - 7)
			var p := Vector2(cx + jx, cy + jy)
			var r: float = 34.0 + float((gx + gy) % 11)

			# Akar pohon & bayangan lembut di tepi jalur
			draw_circle(p + Vector2(5, 8), r, Color(0, 0, 0, 0.20))
			if near_trail and ((gx + gy) % 4 == 0):
				draw_line(p, p + Vector2(22, 18), Color(0.30, 0.21, 0.14, 0.85), 5.0)
			draw_circle(p, r, tree_dark)
			draw_circle(p + Vector2(-6, -6), r * 0.74, tree_mid)
			draw_circle(p + Vector2(4, -8), r * 0.44, tree_light)

			# Jamur hutan & pakis dekoratif di tepi pepohonan
			if near_trail and ((gx * 3 + gy * 5) % 9 == 0):
				var mp := p + Vector2(18, 24)
				draw_rect(Rect2(mp.x - 2, mp.y, 4, 8), Color(0.92, 0.88, 0.78, 1.0), true)
				draw_circle(mp, 6.5, Color(0.84, 0.36, 0.26, 0.95))
				draw_circle(mp + Vector2(-2, -1), 1.6, Color(1, 0.96, 0.88, 0.95))
			elif near_trail and ((gx * 5 + gy * 3) % 7 == 0):
				var fp := p + Vector2(-18, 22)
				for ang in [-2.2, -1.2, -0.3, 0.6]:
					draw_line(fp, fp + Vector2(cos(ang), sin(ang)) * 13.0, Color(0.28, 0.56, 0.26, 0.9), 2.5)


func _is_near_walkable(gx: int, gy: int, radius: int) -> bool:
	for dy in range(-radius, radius + 1):
		var ny: int = gy + dy
		if ny < 0 or ny >= GRID_H:
			continue
		for dx in range(-radius, radius + 1):
			var nx: int = gx + dx
			if nx >= 0 and nx < GRID_W and walkable_grid[ny][nx]:
				return true
	return false


func _draw_bottom_left_river() -> void:
	var bank_poly := PackedVector2Array([
		Vector2(0, 4270),
		Vector2(390, 4270),
		Vector2(1090, 5670),
		Vector2(0, 5670),
	])
	var river_poly := PackedVector2Array([
		Vector2(0, 4350),
		Vector2(310, 4350),
		Vector2(995, 5670),
		Vector2(0, 5670),
	])
	var inner_river := PackedVector2Array([
		Vector2(0, 4490),
		Vector2(225, 4490),
		Vector2(870, 5670),
		Vector2(0, 5670),
	])
	draw_colored_polygon(bank_poly, Color(0.55, 0.51, 0.41, 1.0))
	draw_colored_polygon(river_poly, Color(0.11, 0.44, 0.72, 1.0))
	draw_colored_polygon(inner_river, Color(0.18, 0.56, 0.84, 0.88))

	for i in range(12):
		var t: float = float(i) / 11.0
		var bp := Vector2(lerpf(335.0, 1020.0, t), lerpf(4340.0, 5620.0, t))
		draw_circle(bp, 18.0, Color(0.42, 0.44, 0.44, 1.0))
		draw_circle(bp + Vector2(-3, -3), 11.0, Color(0.58, 0.60, 0.59, 1.0))


func _draw_moss_clues() -> void:
	for mp in MOSS_CLUE_SPOTS:
		draw_circle(mp + Vector2(3, 7), 22.0, Color(0, 0, 0, 0.22))
		draw_circle(mp, 20.0, Color(0.46, 0.49, 0.50, 1.0))
		draw_circle(mp + Vector2(-4, -5), 14.0, Color(0.25, 0.64, 0.30, 1.0))
		draw_circle(mp + Vector2(6, -3), 10.0, Color(0.38, 0.78, 0.38, 1.0))


func _draw_dead_end_barricades() -> void:
	# Barikade batang kayu tumbang & batu besar (sangat jelas terlihat dari jarak ~220px!)
	for dp in DEAD_END_BARRICADES:
		draw_circle(dp + Vector2(4, 10), 50.0, Color(0, 0, 0, 0.25))
		draw_circle(dp, 46.0, Color(0.24, 0.18, 0.12, 0.96))
		draw_circle(dp + Vector2(-22, -12), 28.0, Color(0.36, 0.34, 0.30, 0.98))
		draw_circle(dp + Vector2(22, 12), 26.0, Color(0.32, 0.30, 0.27, 0.98))
		draw_line(dp + Vector2(-42, -22), dp + Vector2(42, 22), Color(0.46, 0.32, 0.18, 1.0), 12.0, true)
		draw_line(dp + Vector2(-38, 24), dp + Vector2(38, -24), Color(0.54, 0.38, 0.22, 1.0), 10.0, true)
		draw_circle(dp + Vector2(-18, -14), 12.0, Color(0.52, 0.49, 0.44, 0.9))


func _draw_sunbeams() -> void:
	# Sinar matahari lembut menembus celah kanopi hutan.
	var beam_col := Color(0.95, 0.96, 0.72, 0.055)
	for bx in [1100.0, 2650.0, 4200.0, 5600.0]:
		var poly := PackedVector2Array([
			Vector2(bx, 0),
			Vector2(bx + 210, 0),
			Vector2(bx + 900, 5670),
			Vector2(bx + 660, 5670),
		])
		draw_colored_polygon(poly, beam_col)
