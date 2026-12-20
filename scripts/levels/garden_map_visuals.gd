extends Node2D
## Peta Level 1: Taman Istana Kerajaan Sunda (3840 x 2560 px, grid 48 x 32 sel x 80 px)
## Mengikuti 7 Zona gambar referensi (A-G) dengan sistem grid Single Source of Truth:
## - Zona A: Istana Utama beratap emas & tangga turun (Spawn Kadita di atas tengah)
## - Zona B: Plaza Batu & Kolam Patung Air Mancur di tengah taman
## - Zona C: Taman & Pohon Berbunga (kiri & kanan plaza)
## - Zona D: Air Terjun & Kolam Berkelok kiri-kanan (SOLID) + 2 Jembatan Kayu melengkung
## - Zona E: 6 Pendopo / Saung tradisional Sunda (3 kiri, 3 kanan)
## - Zona F: 14 Petak Kebun Tersebar Luas di seluruh sayap taman (untuk 10 tanaman acak)
## - Zona G: Gerbang Candi Bentar, Patung Penjaga, & Tembok Batu Keliling Istana

const CELL: int = 80
const GRID_W: int = 48
const GRID_H: int = 32

# Tipe sel: 0 = rumput (walkable), 1 = jalan batu/plaza (walkable), 2 = jembatan kayu (walkable),
#           3 = tembok/gerbang (solid), 4 = istana/saung (solid), 5 = air kolam/air terjun (solid)
var cell_grid: Array = []

# 8 Titik Petak Kebun tersebar luas di seluruh 7 zona (100% di atas RUMPUT, tidak pernah menimpa jalan batu!)
const PLANT_BEDS: Array[Vector2] = [
	# 0..3: Taman Bunga Dalam (Kiri/Kanan Atas & Tengah)
	Vector2(1240, 1000),
	Vector2(2600, 1000),
	Vector2(1240, 1560),
	Vector2(2600, 1560),
	# 4..7: Sayap Luar Dekat Saung & Seberang Jembatan Kayu
	Vector2(760, 280),
	Vector2(3080, 280),
	Vector2(520, 2080),
	Vector2(3320, 2080),
]

# Bangunan solid: Istana Utama (A) & 6 Saung/Pendopo (E)
const PALACE_RECT := Rect2i(13, 1, 22, 5)
const SAUNG_RECTS: Array[Rect2i] = [
	Rect2i(2, 3, 4, 3),   # Saung Kiri Atas
	Rect2i(2, 11, 4, 3),  # Saung Kiri Tengah
	Rect2i(8, 24, 4, 3),  # Saung Kiri Bawah
	Rect2i(42, 3, 4, 3),  # Saung Kanan Atas
	Rect2i(42, 11, 4, 3), # Saung Kanan Tengah
	Rect2i(36, 24, 4, 3), # Saung Kanan Bawah
]

# Kolam & Air Terjun solid (Zona B & D)
const WATER_RECTS: Array[Rect2i] = [
	Rect2i(21, 13, 6, 6), # Kolam Patung Air Mancur Tengah (Zona B)
	# Kolam & Air Terjun Kiri (Zona D)
	Rect2i(5, 8, 5, 3),
	Rect2i(8, 10, 3, 12),
	Rect2i(7, 20, 5, 3),
	# Kolam & Air Terjun Kanan (Zona D)
	Rect2i(38, 8, 5, 3),
	Rect2i(37, 10, 3, 12),
	Rect2i(36, 20, 5, 3),
]

# 2 Jembatan Kayu penyeberangan kolam kiri & kanan (WALKABLE)
const BRIDGE_RECTS: Array[Rect2i] = [
	Rect2i(8, 15, 3, 2),  # Jembatan Kayu Kiri
	Rect2i(37, 15, 3, 2), # Jembatan Kayu Kanan
]

# Gerbang Candi Bentar (Zona G, Bawah Tengah — pilar kiri & kanan solid)
const GATE_PILLARS: Array[Rect2i] = [
	Rect2i(17, 26, 4, 5),
	Rect2i(27, 26, 4, 5),
]

# Jalan setapak batu & Plaza Tengah (WALKABLE)
const PATH_RECTS: Array[Rect2i] = [
	Rect2i(21, 6, 6, 2),   # Tangga Istana Utama
	Rect2i(22, 6, 4, 25),  # Poros Utama Utara-Selatan (Istana -> Plaza -> Gerbang Candi Bentar)
	Rect2i(17, 11, 14, 10),# Plaza Batu Tengah (mengelilingi Kolam Patung)
	Rect2i(12, 7, 24, 2),  # Jalan Taman Utara
	Rect2i(12, 7, 2, 18),  # Koridor Dalam Kiri
	Rect2i(34, 7, 2, 18),  # Koridor Dalam Kanan
	Rect2i(12, 23, 24, 2), # Jalan Taman Selatan
	Rect2i(3, 15, 15, 2),  # Jalan Lintas Jembatan Kiri
	Rect2i(30, 15, 15, 2), # Jalan Lintas Jembatan Kanan
	Rect2i(3, 6, 2, 23),   # Jalan Sayap Luar Kiri
	Rect2i(43, 6, 2, 23),  # Jalan Sayap Luar Kanan
	Rect2i(3, 28, 14, 2),  # Jalan Sudut Bawah Kiri
	Rect2i(31, 28, 14, 2), # Jalan Sudut Bawah Kanan
	Rect2i(6, 6, 6, 2),    # Akses Saung Kiri Atas
	Rect2i(36, 6, 6, 2),   # Akses Saung Kanan Atas
]

# Pohon berbunga merah muda (100% di atas rumput taman, tidak menimpa jalan atau petak kebun)
const FLOWER_TREES: Array[Vector2] = [
	Vector2(1540, 800), Vector2(2300, 800),
	Vector2(1540, 1760), Vector2(2300, 1760),
	Vector2(1160, 2080), Vector2(2680, 2080),
]

# Lentera taman di sudut-sudut jalan batu (rapi & tidak menimpa petak kebun)
const LANTERNS: Array[Vector2] = [
	Vector2(1740, 620), Vector2(2100, 620),
	Vector2(1420, 1140), Vector2(2420, 1140),
	Vector2(1420, 1420), Vector2(2420, 1420),
	Vector2(1740, 2020), Vector2(2100, 2020),
]

var water_overlay: Node2D = null


func _init() -> void:
	_build_grid()


func _ready() -> void:
	water_overlay = _GardenWaterOverlay.new()
	water_overlay.z_index = 1
	add_child(water_overlay)


func _build_grid() -> void:
	cell_grid.clear()
	for _y in range(GRID_H):
		var row: Array[int] = []
		row.resize(GRID_W)
		row.fill(0)
		cell_grid.append(row)

	# 1. Jalan setapak batu & plaza
	for r in PATH_RECTS:
		_fill_rect(r, 1)

	# 2. Tembok batu keliling istana (row 0, row 31, col 0, col 47)
	_fill_rect(Rect2i(0, 0, GRID_W, 1), 3)
	_fill_rect(Rect2i(0, GRID_H - 1, GRID_W, 1), 3)
	_fill_rect(Rect2i(0, 0, 1, GRID_H), 3)
	_fill_rect(Rect2i(GRID_W - 1, 0, 1, GRID_H), 3)
	for gp in GATE_PILLARS:
		_fill_rect(gp, 3)

	# 3. Istana Utama & 6 Saung (solid)
	_fill_rect(PALACE_RECT, 4)
	for sr in SAUNG_RECTS:
		_fill_rect(sr, 4)

	# 4. Kolam Patung Tengah & Kolam Air Terjun Kiri-Kanan (solid)
	for wr in WATER_RECTS:
		_fill_rect(wr, 5)

	# 5. 2 Jembatan Kayu menimpa air agar bisa diseberangi!
	for br in BRIDGE_RECTS:
		_fill_rect(br, 2)


func _fill_rect(rect: Rect2i, val: int) -> void:
	for gy in range(rect.position.y, rect.position.y + rect.size.y):
		for gx in range(rect.position.x, rect.position.x + rect.size.x):
			if gx >= 0 and gx < GRID_W and gy >= 0 and gy < GRID_H:
				cell_grid[gy][gx] = val


func is_cell_walkable(gx: int, gy: int) -> bool:
	if gx < 0 or gx >= GRID_W or gy < 0 or gy >= GRID_H:
		return false
	var v: int = cell_grid[gy][gx]
	return v == 0 or v == 1 or v == 2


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

	# Kolisi solid untuk semua pohon berbunga & rumpun bambu agar tidak bisa ditembus!
	for fp in FLOWER_TREES:
		var t_shape := CircleShape2D.new()
		t_shape.radius = 36.0
		var t_col := CollisionShape2D.new()
		t_col.shape = t_shape
		t_col.position = fp + Vector2(0, 6)
		walls_body.add_child(t_col)

	for bx in [115.0, 3725.0]:
		for by in [620.0, 1260.0, 1880.0, 2280.0]:
			var b_shape := CircleShape2D.new()
			b_shape.radius = 30.0
			var b_col := CollisionShape2D.new()
			b_col.shape = b_shape
			b_col.position = Vector2(bx, by)
			walls_body.add_child(b_col)


func _draw() -> void:
	_draw_stone_paths_and_plaza()
	_draw_water_ponds_and_waterfalls()
	_draw_wooden_bridges()
	_draw_plant_beds()
	_draw_palace_and_saungs()
	_draw_central_fountain_statue()
	_draw_perimeter_walls_and_gate()
	_draw_flora_and_lanterns()


func _draw_stone_paths_and_plaza() -> void:
	var stone_border := Color(0.56, 0.52, 0.44, 1.0)
	var stone_fill := Color(0.75, 0.71, 0.61, 1.0)
	var stone_tile := Color(0.68, 0.64, 0.55, 0.65)

	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r.grow(5.0), stone_border, true)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r, stone_fill, true)
				draw_rect(r.grow(-5.0), stone_tile, false, 1.5)


func _draw_water_ponds_and_waterfalls() -> void:
	var rim_col := Color(0.46, 0.48, 0.44, 1.0)
	var water_outer := Color(0.10, 0.45, 0.68, 1.0)
	var water_inner := Color(0.18, 0.59, 0.80, 0.90)

	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 5 or v == 2:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r.grow(6.0), rim_col, true)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 5 or v == 2:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r, water_outer, true)
				draw_rect(r.grow(-10.0), water_inner, true)

	# Visual tebing batu & air terjun di atas kolam kiri & kanan (Zona D)
	for wx in [580.0, 3260.0]:
		draw_circle(Vector2(wx - 48, 660), 42.0, Color(0.36, 0.37, 0.35, 1.0))
		draw_circle(Vector2(wx + 48, 660), 42.0, Color(0.36, 0.37, 0.35, 1.0))
		draw_rect(Rect2(wx - 28, 630, 56, 86), Color(0.68, 0.92, 1.0, 0.92), true)
		draw_circle(Vector2(wx, 720), 34.0, Color(0.84, 0.97, 1.0, 0.72))


func _draw_wooden_bridges() -> void:
	for br in BRIDGE_RECTS:
		var px := Rect2(br.position.x * CELL, br.position.y * CELL, br.size.x * CELL, br.size.y * CELL)
		# Bayangan di atas air
		draw_rect(Rect2(px.position.x, px.position.y + 8, px.size.x, px.size.y), Color(0, 0, 0, 0.25), true)
		# Papan kayu hangat
		draw_rect(px, Color(0.56, 0.37, 0.20, 1.0), true)
		for sx in range(int(px.position.x + 12), int(px.end.x - 4), 22):
			draw_line(Vector2(sx, px.position.y + 6), Vector2(sx, px.end.y - 6), Color(0.38, 0.24, 0.12, 0.9), 2.5)
		# Pegangan jembatan kayu atas & bawah + tiang emas
		draw_rect(Rect2(px.position.x, px.position.y, px.size.x, 12), Color(0.42, 0.26, 0.13, 1.0), true)
		draw_rect(Rect2(px.position.x, px.end.y - 12, px.size.x, 12), Color(0.42, 0.26, 0.13, 1.0), true)
		for corner in [px.position, Vector2(px.end.x, px.position.y), Vector2(px.position.x, px.end.y), px.end]:
			draw_circle(corner, 7.0, Color(0.92, 0.78, 0.32, 1.0))


func _draw_plant_beds() -> void:
	for bed in PLANT_BEDS:
		var r := Rect2(bed - Vector2(64, 52), Vector2(128, 104))
		draw_rect(r.grow(6.0), Color(0.44, 0.31, 0.19, 1.0), true)
		draw_rect(r, Color(0.34, 0.24, 0.15, 1.0), true)
		draw_rect(r.grow(-8.0), Color(0.28, 0.38, 0.20, 0.72), true)
		# Sudut batu hias petak kebun
		for c in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
			draw_circle(c, 5.5, Color(0.68, 0.64, 0.55, 1.0))


func _draw_palace_and_saungs() -> void:
	# Zona A: Istana Utama Kerajaan Sunda (beratap emas bertingkat!)
	var p := Rect2(PALACE_RECT.position.x * CELL, PALACE_RECT.position.y * CELL, PALACE_RECT.size.x * CELL, PALACE_RECT.size.y * CELL)
	draw_rect(p.grow(10.0), Color(0, 0, 0, 0.22), true)
	# Lantai & dinding istana
	draw_rect(p, Color(0.46, 0.28, 0.14, 1.0), true)
	draw_rect(Rect2(p.position.x + 24, p.position.y + 30, p.size.x - 48, p.size.y - 46), Color(0.62, 0.36, 0.16, 1.0), true)
	# Atap bertingkat emas khas Sunda
	var roof1 := PackedVector2Array([
		Vector2(p.position.x - 24, p.end.y - 70),
		Vector2(p.position.x + 120, p.position.y + 40),
		Vector2(p.end.x - 120, p.position.y + 40),
		Vector2(p.end.x + 24, p.end.y - 70),
	])
	var roof2 := PackedVector2Array([
		Vector2(p.get_center().x - 320, p.position.y + 130),
		Vector2(p.get_center().x, p.position.y - 16),
		Vector2(p.get_center().x + 320, p.position.y + 130),
	])
	draw_colored_polygon(roof1, Color(0.56, 0.32, 0.12, 1.0))
	draw_polyline(roof1 + PackedVector2Array([roof1[0]]), Color(0.95, 0.80, 0.28, 1.0), 6.0, true)
	draw_colored_polygon(roof2, Color(0.76, 0.54, 0.16, 1.0))
	draw_polyline(roof2 + PackedVector2Array([roof2[0]]), Color(0.98, 0.86, 0.36, 1.0), 6.0, true)
	# Payung kebesaran emas di kiri-kanan tangga istana
	for ux in [1640.0, 2200.0]:
		draw_circle(Vector2(ux, 460), 34.0, Color(0.96, 0.80, 0.24, 1.0))
		draw_arc(Vector2(ux, 460), 34.0, 0.0, TAU, 24, Color(0.68, 0.42, 0.10, 1.0), 3.5)
		draw_circle(Vector2(ux, 460), 8.0, Color(1.0, 0.95, 0.65, 1.0))

	# Zona E: 6 Pendopo / Saung Tradisional
	for sr in SAUNG_RECTS:
		var s := Rect2(sr.position.x * CELL, sr.position.y * CELL, sr.size.x * CELL, sr.size.y * CELL)
		draw_rect(Rect2(s.position.x + 8, s.position.y + 12, s.size.x, s.size.y), Color(0, 0, 0, 0.22), true)
		draw_rect(s, Color(0.52, 0.35, 0.18, 1.0), true)
		var sc: Vector2 = s.get_center()
		var sroof := PackedVector2Array([
			Vector2(s.position.x - 10, s.end.y - 10),
			Vector2(s.position.x - 10, s.position.y + 20),
			Vector2(sc.x, s.position.y - 18),
			Vector2(s.end.x + 10, s.position.y + 20),
			Vector2(s.end.x + 10, s.end.y - 10),
		])
		draw_colored_polygon(sroof, Color(0.58, 0.42, 0.22, 1.0))
		draw_polyline(sroof + PackedVector2Array([sroof[0]]), Color(0.90, 0.76, 0.32, 1.0), 4.0, true)
		draw_circle(Vector2(sc.x, s.position.y - 16), 7.0, Color(0.98, 0.86, 0.34, 1.0))


func _draw_central_fountain_statue() -> void:
	# Zona B: Patung Kerajaan & Air Mancur di pusat kolam tengah (1920, 1280)
	var c := Vector2(1920, 1280)
	draw_circle(c, 165.0, Color(0.14, 0.54, 0.76, 0.95))
	draw_arc(c, 168.0, 0.0, TAU, 48, Color(0.76, 0.72, 0.62, 1.0), 14.0)
	# Pedestal batu bertingkat
	draw_circle(c, 74.0, Color(0.62, 0.58, 0.50, 1.0))
	draw_circle(c, 52.0, Color(0.76, 0.72, 0.62, 1.0))
	# Siluet Patung Kerajaan Emas
	draw_circle(c + Vector2(0, -10), 28.0, Color(0.86, 0.72, 0.32, 1.0))
	draw_circle(c + Vector2(0, -40), 16.0, Color(0.94, 0.80, 0.38, 1.0))
	# Pancuran air ke bawah
	draw_rect(Rect2(c.x - 10, c.y + 38, 20, 62), Color(0.74, 0.94, 1.0, 0.88), true)
	draw_circle(c + Vector2(0, 102), 24.0, Color(0.88, 0.98, 1.0, 0.75))


func _draw_perimeter_walls_and_gate() -> void:
	var wall_col := Color(0.45, 0.44, 0.41, 1.0)
	var wall_top := Color(0.62, 0.60, 0.56, 1.0)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 3:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r, wall_col, true)
				draw_rect(r.grow(-8.0), wall_top, true)

	# Dekorasi emas & patung penjaga Gerbang Candi Bentar (Zona G)
	for gx_pos in [1560.0, 2280.0]:
		draw_rect(Rect2(gx_pos - 26, 2120, 52, 240), Color(0.56, 0.52, 0.46, 1.0), true)
		draw_rect(Rect2(gx_pos - 14, 2150, 28, 180), Color(0.88, 0.74, 0.28, 0.92), true)
		draw_circle(Vector2(gx_pos, 2420), 26.0, Color(0.72, 0.68, 0.58, 1.0))


func _draw_flora_and_lanterns() -> void:
	# Pohon berbunga merah muda (Zona C)
	for fp in FLOWER_TREES:
		draw_circle(fp + Vector2(8, 12), 54.0, Color(0, 0, 0, 0.18))
		draw_circle(fp, 52.0, Color(0.20, 0.46, 0.22, 1.0))
		draw_circle(fp + Vector2(-18, -14), 30.0, Color(0.92, 0.52, 0.66, 0.92))
		draw_circle(fp + Vector2(20, -10), 28.0, Color(0.96, 0.64, 0.76, 0.92))
		draw_circle(fp + Vector2(0, 14), 24.0, Color(0.94, 0.58, 0.70, 0.92))

	# Rumpun bambu di tepi tembok kiri & kanan
	for bx in [115.0, 3725.0]:
		for by in [620.0, 1260.0, 1880.0, 2280.0]:
			draw_circle(Vector2(bx, by), 36.0, Color(0.18, 0.48, 0.22, 0.92))
			draw_circle(Vector2(bx - 12, by - 10), 22.0, Color(0.32, 0.66, 0.28, 0.92))
			draw_circle(Vector2(bx + 12, by + 8), 20.0, Color(0.38, 0.72, 0.30, 0.92))

	# Lentera taman bercahaya hangat
	for lp in LANTERNS:
		draw_circle(lp, 26.0, Color(1.0, 0.88, 0.44, 0.20))
		draw_circle(lp, 10.0, Color(0.32, 0.24, 0.16, 1.0))
		draw_circle(lp, 6.0, Color(1.0, 0.92, 0.55, 0.95))


class _GardenWaterOverlay extends Node2D:
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta * 2.5
		queue_redraw()

	func _draw() -> void:
		# Riak melingkar pada kolam patung tengah & buih air terjun kiri-kanan
		var r1: float = 80.0 + fmod(t * 24.0, 75.0)
		var a1: float = clampf(1.0 - (r1 - 80.0) / 75.0, 0.0, 1.0)
		draw_arc(Vector2(1920, 1280), r1, 0.0, TAU, 36, Color(0.84, 0.97, 1.0, a1 * 0.55), 3.0)
		var wf_r: float = 18.0 + fmod(t * 16.0, 28.0)
		var wf_a: float = clampf(1.0 - (wf_r - 18.0) / 28.0, 0.0, 1.0)
		for wx in [580.0, 3260.0]:
			draw_arc(Vector2(wx, 720), wf_r, 0.0, TAU, 24, Color(0.90, 0.98, 1.0, wf_a * 0.72), 3.0)
