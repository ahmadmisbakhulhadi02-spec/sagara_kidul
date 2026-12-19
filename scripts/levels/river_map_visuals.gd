extends Node2D
## Peta Level 3: Sungai Menuju Laut (6400 x 6400 px, grid 80 px = 80 x 80 sel)
## ATURAN KETAT ZERO-OVERLAP (Single Source of Truth dari cell_grid):
## - Tipe 0 = Hutan/rumput tak bisa dilewati (solid)
## - Tipe 1 = Jalan tepi sungai (walkable) — TIDAK PERNAH menimpa sel air!
## - Tipe 2 = Jembatan Batu Pijakan (walkable, 1-sel sempit) — SATU-SATUNYA cara menyeberangi air!
## - Tipe 3 = Aliran Sungai Utama biru cerah mengalir + animasi riak arus (solid, tak bisa diinjak)
## - Tipe 4 = Cabang & Danau Rawa Diam keruh hijau-biru gelap tanpa riak (solid, tak bisa diinjak)
## - Tipe 5 = Pasir Emas Pantai Selatan (walkable)
## - Tipe 6 = Ombak Samudra Selatan (solid)

const CELL: int = 80
const GRID_W: int = 80
const GRID_H: int = 80

var cell_grid: Array = []

# 1. Aliran Sungai Utama (Tipe 3 — biru cerah mengalir, SOLID)
const MAIN_RIVER_RECTS: Array[Rect2i] = [
	Rect2i(7, 0, 3, 25),   # Sungai turun dari hutan utara (col 7..9, row 0..24)
	Rect2i(7, 25, 10, 3),  # Berbelok Tenggara step 1 (col 7..16, row 25..27)
	Rect2i(14, 28, 3, 5),  # Turun step 2 (col 14..16, row 28..32)
	Rect2i(17, 30, 7, 3),  # Timur step 2 (col 17..23, row 30..32)
	Rect2i(21, 33, 3, 5),  # Turun step 3 (col 21..23, row 33..37)
	Rect2i(24, 35, 7, 3),  # Timur step 3 (col 24..30, row 35..37)
	Rect2i(28, 38, 3, 9),  # Turun ke Persimpangan 2 (col 28..30, row 38..46)
	Rect2i(31, 44, 27, 3), # Aliran utama Timur menuju Muara (col 31..57, row 44..46)
	Rect2i(55, 47, 3, 24), # Aliran Muara turun ke Laut Selatan (col 55..57, row 47..70)
]

# 2. Cabang & Danau Rawa Diam Keruh (Tipe 4 — gelap tenang tanpa riak, SOLID)
const SWAMP_RECTS: Array[Rect2i] = [
	# Rawa 1 (Timur-Atas) + Danau Rawa 1
	Rect2i(10, 16, 20, 2),
	Rect2i(30, 12, 6, 7),
	# Rawa 2 (Utara-Tengah) + Danau Rawa 2
	Rect2i(26, 20, 12, 2),
	Rect2i(38, 18, 6, 6),
	# Rawa 3 (Barat-Selatan dari Persimpangan 2) + Danau Rawa 3
	Rect2i(11, 44, 17, 2),
	Rect2i(4, 43, 7, 7),
	# Rawa 4 (Timur Muara) + Danau Rawa 4
	Rect2i(58, 44, 14, 2),
	Rect2i(72, 42, 6, 6),
	# Rawa 5 (Timur-Selatan sebelum Pantai) + Danau Rawa 5
	Rect2i(62, 55, 10, 2),
	Rect2i(72, 53, 6, 6),
]

# 3. Jalan Tepi Sungai (Tipe 1 — walkable, ZERO OVERLAP dengan air/rawa!)
const WALK_RECTS: Array[Rect2i] = [
	# Segmen 1: Start (col 10..11, row 2..15)
	Rect2i(10, 2, 2, 14),
	# Jalur tepi utara Rawa 1 menuju tepi Danau Rawa 1
	Rect2i(12, 14, 18, 2),

	# Segmen 2: Setelah Jembatan Batu 1 -> menyusuri sisi Timur-Laut sungai ke Persimpangan 2
	Rect2i(10, 18, 2, 7),
	Rect2i(12, 23, 7, 2),
	Rect2i(17, 25, 2, 5),
	Rect2i(19, 28, 7, 2),
	# Cabang menuju tepi Danau Rawa 2 (Utara-Tengah)
	Rect2i(24, 22, 2, 6),
	Rect2i(26, 22, 12, 2),
	# Lanjutan Segmen 2 ke Persimpangan 2 (Utara Jembatan Batu 2)
	Rect2i(24, 30, 2, 5),
	Rect2i(26, 33, 7, 2),
	Rect2i(31, 35, 2, 9),

	# Segmen 3: Setelah Jembatan Batu 2 (Selatan Sungai Utama)
	# Cabang Barat menuju tepi Danau Rawa 3
	Rect2i(11, 47, 20, 2),
	# Jalur Utama Timur menuju Persimpangan 3 (Muara)
	Rect2i(31, 47, 24, 2),

	# Segmen 4: Setelah Jembatan Batu 3 (Sisi Timur Muara)
	Rect2i(58, 46, 2, 18),
	# Cabang Timur menuju tepi Danau Rawa 4
	Rect2i(60, 46, 12, 2),
	# Cabang Timur menuju tepi Danau Rawa 5
	Rect2i(60, 57, 12, 2),
]

# 4. Pasir Emas Pantai Selatan (Tipe 5 — walkable)
const BEACH_RECTS: Array[Rect2i] = [
	Rect2i(58, 64, 16, 7),
]

# 5. Ombak Samudra Selatan (Tipe 6 — SOLID)
const OCEAN_RECTS: Array[Rect2i] = [
	Rect2i(50, 71, 30, 9),
	Rect2i(74, 64, 6, 7),
]

# 6. Jembatan Batu Pijakan Penyeberangan Air (Tipe 2 — walkable, SATU-SATUNYA lintasan di atas air!)
const BRIDGE_RECTS: Array[Rect2i] = [
	Rect2i(10, 16, 1, 2), # Jembatan Batu 1: menyeberangi Rawa 1 ke Selatan (col 10, row 16..17)
	Rect2i(31, 44, 1, 3), # Jembatan Batu 2: menyeberangi Sungai Utama ke Selatan (col 31, row 44..46)
	Rect2i(55, 47, 3, 1), # Jembatan Batu 3: menyeberangi Muara Sungai ke Timur (col 55..57, row 47)
]

# Titik pusat 5 Danau Rawa (untuk dekorasi teratai, alang-alang kering, & air tenang)
const SWAMP_LAKES: Array[Rect2i] = [
	Rect2i(30, 12, 6, 7),
	Rect2i(38, 18, 6, 6),
	Rect2i(4, 43, 7, 7),
	Rect2i(72, 42, 6, 6),
	Rect2i(72, 53, 6, 6),
]

# Pohon Bakau di sekitar Muara (Persimpangan 3 -> 4)
const MANGROVE_SPOTS: Array[Vector2] = [
	Vector2(4860, 4040), Vector2(4860, 4340), Vector2(4860, 4640),
	Vector2(4360, 4120), Vector2(4360, 4480), Vector2(4360, 4880),
	Vector2(4860, 4960),
]

# Pohon Kelapa di Pantai Selatan (Persimpangan 4 -> Finis)
const COCONUT_SPOTS: Array[Vector2] = [
	Vector2(4920, 5200), Vector2(5440, 5220), Vector2(5780, 5320),
	Vector2(4780, 5580), Vector2(5620, 5600),
]

# Riak arus bergerak HANYA pada Aliran Sungai Utama (Tipe 3)
const FLOW_RIPPLES: Array[Dictionary] = [
	{"pos": Vector2(680, 520), "dir": Vector2(0, 1)},
	{"pos": Vector2(680, 1180), "dir": Vector2(0, 1)},
	{"pos": Vector2(680, 1800), "dir": Vector2(0, 1)},
	{"pos": Vector2(960, 2120), "dir": Vector2(1, 0)},
	{"pos": Vector2(1520, 2520), "dir": Vector2(1, 0)},
	{"pos": Vector2(2080, 2920), "dir": Vector2(1, 0)},
	{"pos": Vector2(2360, 3320), "dir": Vector2(0, 1)},
	{"pos": Vector2(3120, 3640), "dir": Vector2(1, 0)},
	{"pos": Vector2(3760, 3640), "dir": Vector2(1, 0)},
	{"pos": Vector2(4320, 3640), "dir": Vector2(1, 0)},
	{"pos": Vector2(4520, 4120), "dir": Vector2(0, 1)},
	{"pos": Vector2(4520, 4760), "dir": Vector2(0, 1)},
	{"pos": Vector2(4520, 5360), "dir": Vector2(0, 1)},
]

var ripple_node: Node2D = null


func _init() -> void:
	_build_grid()


func _ready() -> void:
	ripple_node = _RiverRipplesOverlay.new()
	ripple_node.ripples = FLOW_RIPPLES
	ripple_node.z_index = 1
	add_child(ripple_node)


func _build_grid() -> void:
	cell_grid.clear()
	for _y in range(GRID_H):
		var row: Array[int] = []
		row.resize(GRID_W)
		row.fill(0)
		cell_grid.append(row)

	for r in SWAMP_RECTS:
		_fill_rect(r, 4)
	for r in MAIN_RIVER_RECTS:
		_fill_rect(r, 3)
	for r in OCEAN_RECTS:
		_fill_rect(r, 6)
	for r in WALK_RECTS:
		_fill_rect(r, 1)
	for r in BEACH_RECTS:
		_fill_rect(r, 5)
	for r in BRIDGE_RECTS:
		_fill_rect(r, 2)


func _fill_rect(rect: Rect2i, val: int) -> void:
	for gy in range(rect.position.y, rect.position.y + rect.size.y):
		for gx in range(rect.position.x, rect.position.x + rect.size.x):
			if gx >= 0 and gx < GRID_W and gy >= 0 and gy < GRID_H:
				cell_grid[gy][gx] = val


func is_cell_walkable(gx: int, gy: int) -> bool:
	if gx < 0 or gx >= GRID_W or gy < 0 or gy >= GRID_H:
		return false
	var v: int = cell_grid[gy][gx]
	return v == 1 or v == 2 or v == 5


func populate_wall_collisions(walls_body: StaticBody2D) -> void:
	for gy in range(GRID_H):
		var run_start: int = -1
		for gx in range(GRID_W + 1):
			var is_solid: bool = true if gx == GRID_W else (not is_cell_walkable(gx, gy))
			if is_solid and gx < GRID_W and run_start == -1:
				run_start = gx
			elif (not is_solid or gx == GRID_W) and run_start != -1:
				var run_len: int = gx - run_start
				var shape := RectangleShape2D.new()
				shape.size = Vector2(run_len * CELL, CELL)
				var col := CollisionShape2D.new()
				col.shape = shape
				col.position = Vector2((run_start + run_len * 0.5) * CELL, (gy + 0.5) * CELL)
				walls_body.add_child(col)
				run_start = -1


func _draw() -> void:
	_draw_organic_terrain()
	_draw_swamp_lake_details()
	_draw_stepping_stone_bridges()
	_draw_ocean_foam()
	_draw_stage2_continuation_forest()
	_draw_mangroves_and_coconuts()


func _draw_organic_terrain() -> void:
	# Render 100% organik & melengkung (bukan kotak draw_rect!) langsung dari cell_grid
	# agar transisi dari hutan Stage 2 -> sungai berkelok -> danau rawa -> Pantai Selatan mulus & rapi.
	var verge_col := Color(0.54, 0.50, 0.35, 0.90)
	var bank_forest := Color(0.49, 0.43, 0.31, 1.0) # Sama persis dengan warna tanah akhir Stage 2!
	var bank_estuary := Color(0.56, 0.50, 0.37, 1.0)
	var river_rim := Color(0.45, 0.49, 0.41, 0.92)
	var river_deep := Color(0.11, 0.47, 0.75, 1.0)
	var river_bright := Color(0.19, 0.61, 0.86, 0.86)
	var swamp_rim := Color(0.22, 0.28, 0.19, 0.92)
	var swamp_deep := Color(0.12, 0.26, 0.21, 1.0)
	var swamp_mid := Color(0.16, 0.31, 0.24, 0.86)
	var beach_rim := Color(0.84, 0.76, 0.52, 0.94)
	var beach_fill := Color(0.92, 0.84, 0.59, 1.0)
	var ocean_fill := Color(0.07, 0.41, 0.60, 1.0)
	var ocean_deep := Color(0.05, 0.33, 0.51, 1.0)

	# 1. Laut & Pasir Pantai (dasar melengkung organik di kanan-bawah)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 6:
				var p := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL + sin(float(gx) * 0.45) * 10.0)
				draw_circle(p, 58.0, ocean_fill)
				if gy >= 73:
					draw_circle(p, 54.0, ocean_deep)
			elif v == 5:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.4) * 8.0, (gy + 0.5) * CELL + cos(float(gx) * 0.4) * 8.0)
				draw_circle(p, 62.0, beach_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 5:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.4) * 8.0, (gy + 0.5) * CELL + cos(float(gx) * 0.4) * 8.0)
				draw_circle(p, 54.0, beach_fill)

	# 2. Jalan Tepi Sungai (melengkung organik, meneruskan tanah hutan Stage 2!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.5) * 10.0, (gy + 0.5) * CELL + cos(float(gx) * 0.5) * 10.0)
				draw_circle(p, 58.0, verge_col)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.5) * 10.0, (gy + 0.5) * CELL + cos(float(gx) * 0.5) * 10.0)
				var bcol: Color = bank_forest if gy < 46 else bank_estuary
				draw_circle(p, 50.0, bcol)
				var h: int = (gx * 29 + gy * 17) % 19
				if h == 4 or h == 13:
					draw_circle(p + Vector2(12, -8), 5.5, Color(0.56, 0.54, 0.48, 0.82))
					draw_circle(p + Vector2(18, -3), 3.5, Color(0.48, 0.47, 0.42, 0.82))
				elif h == 9:
					draw_circle(p + Vector2(-14, 12), 12.0, Color(0.32, 0.46, 0.25, 0.45))

	# 3. Cabang & Danau Rawa Diam Keruh (berkelok organik, TIDAK kotak!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 4:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.55) * 12.0, (gy + 0.5) * CELL + cos(float(gx) * 0.55) * 12.0)
				draw_circle(p, 56.0, swamp_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 4:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.55) * 12.0, (gy + 0.5) * CELL + cos(float(gx) * 0.55) * 12.0)
				draw_circle(p, 49.0, swamp_deep)
				draw_circle(p + Vector2(-4, -4), 35.0, swamp_mid)

	# 4. Aliran Sungai Utama Biru Cerah (berkelok alami seperti sungai sungguhan!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 3 or v == 2:
				var wob: float = 0.0 if v == 2 else 12.0
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.48) * wob, (gy + 0.5) * CELL + cos(float(gx) * 0.48) * wob)
				draw_circle(p, 58.0, river_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 3 or v == 2:
				var wob: float = 0.0 if v == 2 else 12.0
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.48) * wob, (gy + 0.5) * CELL + cos(float(gx) * 0.48) * wob)
				draw_circle(p, 51.0, river_deep)
				draw_circle(p + Vector2(-3, -3), 38.0, river_bright)


func _draw_swamp_lake_details() -> void:
	# Perhalus bentuk 5 Danau Rawa menjadi kolam bulat/oval alami + teratai & kayu mati
	for lk in SWAMP_LAKES:
		var px := Rect2(lk.position.x * CELL, lk.position.y * CELL, lk.size.x * CELL, lk.size.y * CELL)
		var center: Vector2 = px.get_center()
		var rad: float = minf(px.size.x, px.size.y) * 0.52
		draw_circle(center, rad, Color(0.11, 0.25, 0.20, 0.96))
		draw_circle(center + Vector2(-48, 22), rad * 0.68, Color(0.11, 0.25, 0.20, 0.94))
		draw_circle(center + Vector2(52, -24), rad * 0.65, Color(0.11, 0.25, 0.20, 0.94))
		draw_circle(center, rad * 0.72, Color(0.08, 0.19, 0.16, 0.92))
		var offsets: Array[Vector2] = [
			Vector2(-95, -50), Vector2(80, -68), Vector2(-62, 74),
			Vector2(92, 54), Vector2(12, -16), Vector2(-118, 16)
		]
		for off in offsets:
			var lp: Vector2 = center + off
			draw_circle(lp, 17.0, Color(0.22, 0.42, 0.20, 0.94))
			draw_circle(lp + Vector2(4, -3), 10.5, Color(0.29, 0.50, 0.24, 0.88))
			draw_line(lp, lp + Vector2(16, 4), Color(0.08, 0.19, 0.16, 1.0), 4.0)
		draw_line(center + Vector2(-45, 35), center + Vector2(34, 52), Color(0.32, 0.23, 0.15, 0.96), 8.5, true)


func _draw_stepping_stone_bridges() -> void:
	# Gambar jembatan batu pijakan yang SANGAT JELAS dengan tepian batu & bayangan di atas air
	for r in BRIDGE_RECTS:
		var px := Rect2(r.position.x * CELL, r.position.y * CELL, r.size.x * CELL, r.size.y * CELL)
		# Pijakan papan/penyangga tepi jembatan
		if r.size.x >= r.size.y:
			# Jembatan horizontal
			draw_line(Vector2(px.position.x, px.position.y + 8), Vector2(px.end.x, px.position.y + 8), Color(0.42, 0.31, 0.20, 0.9), 6.0)
			draw_line(Vector2(px.position.x, px.end.y - 8), Vector2(px.end.x, px.end.y - 8), Color(0.42, 0.31, 0.20, 0.9), 6.0)
			for sx in range(int(px.position.x + 28), int(px.end.x - 10), 48):
				var cy: float = px.get_center().y
				draw_circle(Vector2(sx + 3, cy + 5), 27.0, Color(0, 0, 0, 0.28))
				draw_circle(Vector2(sx, cy), 26.0, Color(0.56, 0.56, 0.53, 1.0))
				draw_circle(Vector2(sx - 4, cy - 4), 19.0, Color(0.76, 0.75, 0.70, 1.0))
		else:
			# Jembatan vertikal
			draw_line(Vector2(px.position.x + 8, px.position.y), Vector2(px.position.x + 8, px.end.y), Color(0.42, 0.31, 0.20, 0.9), 6.0)
			draw_line(Vector2(px.end.x - 8, px.position.y), Vector2(px.end.x - 8, px.end.y), Color(0.42, 0.31, 0.20, 0.9), 6.0)
			for sy in range(int(px.position.y + 28), int(px.end.y - 10), 48):
				var cx: float = px.get_center().x
				draw_circle(Vector2(cx + 3, sy + 5), 27.0, Color(0, 0, 0, 0.28))
				draw_circle(Vector2(cx, sy), 26.0, Color(0.56, 0.56, 0.53, 1.0))
				draw_circle(Vector2(cx - 4, sy - 4), 19.0, Color(0.76, 0.75, 0.70, 1.0))


func _draw_ocean_foam() -> void:
	# Buih ombak putih di bibir Pantai Selatan (row 71)
	for x in range(4600, 6320, 110):
		draw_line(Vector2(x, 5684), Vector2(x + 70, 5684), Color(0.92, 0.98, 1.0, 0.78), 6.0, true)
		draw_line(Vector2(x + 25, 5740), Vector2(x + 85, 5740), Color(0.84, 0.96, 1.0, 0.45), 4.0, true)


func _draw_stage2_continuation_forest() -> void:
	# Hutan lebat meneruskan nuansa akhir Stage 2 (kanopi berlapis, jamur merah, pakis, & akar)
	# di area hulu (utara-barat & tepi awal jalan) lalu berangsur terbuka saat mendekati muara & pantai!
	var tree_dark := Color(0.10, 0.23, 0.12, 1.0)
	var tree_mid := Color(0.16, 0.34, 0.18, 1.0)
	var tree_light := Color(0.23, 0.44, 0.23, 1.0)

	for gy in range(0, 62):
		for gx in range(0, GRID_W):
			if cell_grid[gy][gx] != 0:
				continue
			# Hulu hutan sangat lebat (meneruskan Stage 2), makin ke selatan-timur makin jarang menuju pantai
			var in_upper_forest: bool = (gy < 22 and gx < 28) or (gy < 44 and gx < 24)
			if not in_upper_forest and ((gx + gy) % 3 != 0 or gy > 54):
				continue
			if in_upper_forest and ((gx + gy) % 2 != 0):
				continue

			var jx: float = float(((gx * 17 + gy * 11) % 15) - 7)
			var jy: float = float(((gx * 7 + gy * 19) % 15) - 7)
			var p := Vector2((gx + 0.5) * CELL + jx, (gy + 0.5) * CELL + jy)
			var r: float = 38.0 + float((gx + gy) % 10)
			draw_circle(p + Vector2(6, 10), r, Color(0, 0, 0, 0.18))
			draw_circle(p, r, tree_dark)
			draw_circle(p + Vector2(-8, -8), r * 0.74, tree_mid)
			draw_circle(p + Vector2(6, -10), r * 0.44, tree_light)

			# Jamur merah & pakis khas hutan Stage 2 di area hulu
			if in_upper_forest and ((gx * 3 + gy * 5) % 11 == 0):
				var mp := p + Vector2(18, 26)
				draw_rect(Rect2(mp.x - 2, mp.y, 4, 8), Color(0.92, 0.88, 0.78, 1.0), true)
				draw_circle(mp, 6.5, Color(0.84, 0.36, 0.26, 0.95))
				draw_circle(mp + Vector2(-2, -1), 1.6, Color(1, 0.96, 0.88, 0.95))
			elif in_upper_forest and ((gx * 5 + gy * 3) % 9 == 0):
				var fp := p + Vector2(-18, 22)
				for ang in [-2.2, -1.2, -0.3, 0.6]:
					draw_line(fp, fp + Vector2(cos(ang), sin(ang)) * 14.0, Color(0.28, 0.56, 0.26, 0.9), 2.5)


func _draw_mangroves_and_coconuts() -> void:
	for mp in MANGROVE_SPOTS:
		for root_end in [Vector2(-24, 34), Vector2(-10, 38), Vector2(10, 38), Vector2(24, 34)]:
			draw_line(mp, mp + root_end, Color(0.42, 0.29, 0.18, 1.0), 5.0)
		draw_circle(mp + Vector2(-16, -12), 24.0, Color(0.16, 0.46, 0.26, 1.0))
		draw_circle(mp + Vector2(16, -12), 24.0, Color(0.16, 0.46, 0.26, 1.0))
		draw_circle(mp + Vector2(0, -24), 28.0, Color(0.22, 0.56, 0.32, 1.0))

	for cp in COCONUT_SPOTS:
		draw_circle(cp + Vector2(12, 30), 34.0, Color(0, 0, 0, 0.16))
		draw_line(cp + Vector2(-8, 36), cp + Vector2(6, -24), Color(0.54, 0.38, 0.22, 1.0), 11.0, true)
		var top: Vector2 = cp + Vector2(6, -26)
		for ang in [-2.6, -1.9, -1.1, -0.3, 0.4, 2.5]:
			var leaf_end: Vector2 = top + Vector2(cos(ang), sin(ang)) * 42.0
			draw_line(top, leaf_end, Color(0.24, 0.58, 0.26, 1.0), 8.0, true)
		draw_circle(top + Vector2(-4, 6), 6.0, Color(0.32, 0.22, 0.12, 1.0))
		draw_circle(top + Vector2(5, 7), 6.0, Color(0.32, 0.22, 0.12, 1.0))


class _RiverRipplesOverlay extends Node2D:
	var ripples: Array[Dictionary] = []
	var phase: float = 0.0

	func _process(delta: float) -> void:
		phase += delta * 2.8
		queue_redraw()

	func _draw() -> void:
		var offset_val: float = fmod(phase * 28.0, 56.0)
		for r in ripples:
			var base_pos: Vector2 = r["pos"]
			var dir: Vector2 = r["dir"]
			var p: Vector2 = base_pos + dir * offset_val
			var perp := Vector2(-dir.y, dir.x)
			draw_line(p - dir * 16.0 - perp * 12.0, p + dir * 16.0, Color(0.88, 0.98, 1.0, 0.82), 3.4, true)
			draw_line(p - dir * 16.0 + perp * 12.0, p + dir * 16.0, Color(0.88, 0.98, 1.0, 0.82), 3.4, true)
