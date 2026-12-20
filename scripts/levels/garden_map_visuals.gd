extends Node2D
## Peta Level 1: Taman Istana Kerajaan Sunda (3840 x 2560 px, grid 48 x 32 sel x 80 px)
## Full Pixel Art Top-Down:
## - Zona A: Keraton Utama Kerajaan Sunda (hanya sebesar gedung keraton; area rumput kiri & kanan keraton BISA DILEWATI!)
## - Zona B: Plaza Batu Pasir & Kolam Patung Dewi Air Mancur (collision kapsul oval pas bibir batu + Y-Sort alami)
## - Zona C: Pohon Berbunga Merah Muda & Rumpun Bambu (Y-Sort + collision pangkal batang di rumput)
## - Zona D: Kolam Taman Organik bertepi batu kali berlumut & teratai + Air Terjun Batu + 2 Jembatan Kayu
## - Zona E: 6 Pendopo / Saung tradisional Sunda (seluruh jalan akses saung tersambung 100% tanpa putus!)
## - Zona F: 8 Titik Tanaman Herbal (tanpa kotak persegi; langsung tertanam di tanah taman)
## - Zona G: Gerbang Candi Bentar simetris menyatu dengan Tembok Batu Ukiran Sunda

const CELL: int = 80
const GRID_W: int = 48
const GRID_H: int = 32

# Tipe sel: 0 = rumput (walkable), 1 = jalan batu/plaza (walkable), 2 = jembatan kayu (walkable),
#           3 = tembok/gerbang (solid), 4 = istana/saung (solid), 5 = air kolam/air terjun (solid)
var cell_grid: Array = []

# 8 Titik Tanaman tersebar luas di seluruh 7 zona (100% di atas RUMPUT)
const PLANT_BEDS: Array[Vector2] = [
	Vector2(1240, 1000),
	Vector2(2600, 1000),
	Vector2(1240, 1560),
	Vector2(2600, 1560),
	Vector2(760, 280),
	Vector2(3080, 280),
	Vector2(520, 2080),
	Vector2(3320, 2080),
]

# Bangunan solid: Keraton Utama (HANYA seluas gedung Keraton gx=20..27, sehingga sayap rumput kiri-kanan BISA DILEWATI!)
const PALACE_RECT := Rect2i(20, 1, 8, 5)
const SAUNG_RECTS: Array[Rect2i] = [
	Rect2i(2, 3, 4, 3),
	Rect2i(2, 11, 4, 3),
	Rect2i(8, 24, 4, 3),
	Rect2i(42, 3, 4, 3),
	Rect2i(42, 11, 4, 3),
	Rect2i(36, 24, 4, 3),
]

# Kolam & Air Terjun Kiri-Kanan (Zona D)
const WATER_RECTS: Array[Rect2i] = [
	Rect2i(5, 8, 5, 3),
	Rect2i(8, 10, 3, 12),
	Rect2i(7, 20, 5, 3),
	Rect2i(38, 8, 5, 3),
	Rect2i(37, 10, 3, 12),
	Rect2i(36, 20, 5, 3),
]

# 2 Jembatan Kayu penyeberangan kolam kiri & kanan (WALKABLE)
const BRIDGE_RECTS: Array[Rect2i] = [
	Rect2i(8, 15, 3, 2),
	Rect2i(37, 15, 3, 2),
]

# Dasar solid Gerbang Candi Bentar di selatan
const GATE_PILLARS: Array[Rect2i] = [
	Rect2i(18, 29, 4, 3),
	Rect2i(26, 29, 4, 3),
]

# Jalan setapak batu & Plaza Tengah (100% tersambung utuh di seluruh penjuru — ZERO celah rumput 1 sel!)
const PATH_RECTS: Array[Rect2i] = [
	Rect2i(21, 6, 6, 2),    # Tangga Keraton Utama
	Rect2i(22, 6, 4, 26),   # Poros Utama Utara-Selatan menembus Gerbang Candi Bentar
	Rect2i(17, 11, 14, 10), # Plaza Batu Tengah utuh
	Rect2i(12, 7, 24, 2),   # Jalan Taman Utara
	Rect2i(12, 6, 2, 24),   # Koridor Dalam Kiri (nyambung penuh dari gy=6 sampai gy=29!)
	Rect2i(34, 6, 2, 24),   # Koridor Dalam Kanan (nyambung penuh dari gy=6 sampai gy=29!)
	Rect2i(12, 23, 24, 2),  # Jalan Taman Selatan
	Rect2i(3, 15, 15, 2),   # Jalan Lintas Jembatan Kiri
	Rect2i(30, 15, 15, 2),  # Jalan Lintas Jembatan Kanan
	Rect2i(3, 6, 2, 24),    # Jalan Sayap Luar Kiri
	Rect2i(43, 6, 2, 24),   # Jalan Sayap Luar Kanan
	Rect2i(3, 28, 11, 2),   # Jalan Sudut Bawah Kiri
	Rect2i(34, 28, 11, 2),  # Jalan Sudut Bawah Kanan
	Rect2i(3, 6, 11, 2),    # Akses Saung Kiri Atas (tersambung utuh gx=3..13 TANPA putus!)
	Rect2i(34, 6, 11, 2),   # Akses Saung Kanan Atas (tersambung utuh gx=34..44 TANPA putus!)
	Rect2i(9, 27, 2, 2),    # Tangga Akses Saung Kiri Bawah ke Jalan Sudut Bawah Kiri
	Rect2i(37, 27, 2, 2),   # Tangga Akses Saung Kanan Bawah ke Jalan Sudut Bawah Kanan
]

# Pohon berbunga merah muda (semua di atas RUMPUT terbuka — termasuk halaman rumput samping Keraton!)
const FLOWER_TREES: Array[Vector2] = [
	Vector2(1320, 340), Vector2(2520, 340),
	Vector2(1540, 825), Vector2(2300, 825),
	Vector2(1540, 1785), Vector2(2300, 1785),
	Vector2(1160, 2100), Vector2(2680, 2100),
]

# Rumpun bambu di tepi tembok kiri & kanan
const BAMBOO_SPOTS: Array[Vector2] = [
	Vector2(122, 640), Vector2(122, 1280), Vector2(122, 1900), Vector2(122, 2300),
	Vector2(3718, 640), Vector2(3718, 1280), Vector2(3718, 1900), Vector2(3718, 2300),
]

# Lentera batu taman di tepi rumput dekat sudut persimpangan jalan batu (SOLID, TANPA lingkaran kuning!)
const LANTERNS: Array[Vector2] = [
	Vector2(1630, 515), Vector2(2210, 515),
	Vector2(920, 680), Vector2(2920, 680),
	Vector2(1325, 1168), Vector2(2515, 1168),
	Vector2(1715, 2050), Vector2(2125, 2050),
]

const FOUNTAIN_BASIN_CENTER := Vector2(1920, 1325)

const TEX_STONE_TILE := preload("res://assets/environments/stage1_stone_tile.png")
const TEX_WATER_TILE := preload("res://assets/environments/stage1_water_tile.png")
const TEX_PALACE_MAIN := preload("res://assets/environments/stage1_palace_main.png")
const TEX_SAUNG := preload("res://assets/environments/stage1_saung_pendopo.png")
const TEX_FOUNTAIN := preload("res://assets/environments/stage1_fountain_statue.png")
const TEX_BRIDGE := preload("res://assets/environments/stage1_bridge_wood.png")
const TEX_BRIDGE_FRONT := preload("res://assets/environments/stage1_bridge_front_rail.png")
const TEX_WATERFALL := preload("res://assets/environments/stage1_waterfall_rock.png")
const TEX_FLOWER_TREE := preload("res://assets/environments/stage1_flower_tree.png")
const TEX_BAMBOO := preload("res://assets/environments/stage1_bamboo_clump.png")
const TEX_LANTERN := preload("res://assets/environments/stage1_garden_lantern.png")
const TEX_CANDI_GATE := preload("res://assets/environments/stage1_candi_gate.png")
const TEX_WALL_SEG := preload("res://assets/environments/stage1_wall_segment.png")
const TEX_WALL_PILLAR := preload("res://assets/environments/stage1_wall_pillar.png")

var water_overlay: Node2D = null
var pond_bank_stones: Array[Dictionary] = []
var pond_lilies: Array[Vector2] = []


func _init() -> void:
	_build_grid()
	_build_organic_pond_details()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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

	for r in PATH_RECTS:
		_fill_rect(r, 1)

	_fill_rect(Rect2i(0, 0, GRID_W, 1), 3)
	_fill_rect(Rect2i(0, GRID_H - 1, 22, 1), 3)
	_fill_rect(Rect2i(26, GRID_H - 1, GRID_W - 26, 1), 3)
	_fill_rect(Rect2i(0, 0, 1, GRID_H), 3)
	_fill_rect(Rect2i(GRID_W - 1, 0, 1, GRID_H), 3)
	for gp in GATE_PILLARS:
		_fill_rect(gp, 3)

	_fill_rect(PALACE_RECT, 4)
	for sr in SAUNG_RECTS:
		_fill_rect(sr, 4)

	for wr in WATER_RECTS:
		_fill_rect(wr, 5)

	for br in BRIDGE_RECTS:
		_fill_rect(br, 2)


## Menyusun batu-batu kali organik & daun teratai di sepanjang tepian kolam agar kolam TIDAK berbentuk kotak kaku!
func _build_organic_pond_details() -> void:
	pond_bank_stones.clear()
	pond_lilies.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 471201

	for gy in range(1, GRID_H - 1):
		for gx in range(1, GRID_W - 1):
			var v: int = cell_grid[gy][gx]
			if v != 5:
				continue
			var cx := (gx + 0.5) * CELL
			var cy := (gy + 0.5) * CELL

			# Cek sisi mana yang berbatasan dengan daratan (rumput / jalan batu)
			var dirs := [
				Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)
			]
			for d in dirs:
				var nv: int = cell_grid[gy + d.y][gx + d.x]
				if nv != 5 and nv != 2:
					# Tempatkan gugusan 3 batu kali alami membulat di sepanjang bibir pantai tersebut
					for s_idx in range(3):
						var along: float = -26.0 + float(s_idx) * 26.0 + rng.randf_range(-5.0, 5.0)
						var perp := Vector2(float(d.x), float(d.y))
						var tang := Vector2(-perp.y, perp.x)
						var pos := Vector2(cx, cy) + perp * (38.0 + rng.randf_range(-3.0, 4.0)) + tang * along
						var rad := rng.randf_range(12.0, 18.5)
						var shade := rng.randf_range(0.42, 0.58)
						var mossy := rng.randf() < 0.45
						pond_bank_stones.append({
							"pos": pos,
							"r": rad,
							"shade": shade,
							"mossy": mossy,
						})

			# Daun teratai mengapung di sel air tenang (jauh dari jembatan & air terjun)
			if gy >= 11 and gy <= 21 and gy != 14 and gy != 17 and rng.randf() < 0.34:
				pond_lilies.append(Vector2(cx + rng.randf_range(-18.0, 18.0), cy + rng.randf_range(-18.0, 18.0)))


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

	var south_bound := RectangleShape2D.new()
	south_bound.size = Vector2(4 * CELL, 24)
	var sb_col := CollisionShape2D.new()
	sb_col.shape = south_bound
	sb_col.position = Vector2(24 * CELL, GRID_H * CELL - 10)
	walls_body.add_child(sb_col)

	var f_shape := CapsuleShape2D.new()
	f_shape.radius = 128.0
	f_shape.height = 400.0
	var f_col := CollisionShape2D.new()
	f_col.shape = f_shape
	f_col.rotation = PI * 0.5
	f_col.position = FOUNTAIN_BASIN_CENTER + Vector2(0, 4)
	walls_body.add_child(f_col)

	for br in BRIDGE_RECTS:
		var px := Rect2(br.position.x * CELL, br.position.y * CELL, br.size.x * CELL, br.size.y * CELL)
		for rail_y in [px.position.y + 8.0, px.end.y - 8.0]:
			var r_shape := RectangleShape2D.new()
			r_shape.size = Vector2(px.size.x + 8.0, 20.0)
			var r_col := CollisionShape2D.new()
			r_col.shape = r_shape
			r_col.position = Vector2(px.get_center().x, rail_y)
			walls_body.add_child(r_col)

	for fp in FLOWER_TREES:
		var t_shape := CircleShape2D.new()
		t_shape.radius = 28.0
		var t_col := CollisionShape2D.new()
		t_col.shape = t_shape
		t_col.position = fp + Vector2(0, -6)
		walls_body.add_child(t_col)

	for bp in BAMBOO_SPOTS:
		var b_shape := CircleShape2D.new()
		b_shape.radius = 26.0
		var b_col := CollisionShape2D.new()
		b_col.shape = b_shape
		b_col.position = bp + Vector2(0, -8)
		walls_body.add_child(b_col)

	for lp in LANTERNS:
		var l_shape := CircleShape2D.new()
		l_shape.radius = 20.0
		var l_col := CollisionShape2D.new()
		l_col.shape = l_shape
		l_col.position = lp + Vector2(0, -4)
		walls_body.add_child(l_col)


func populate_ysort_props(world_ysort: Node2D) -> void:
	# 1. Keraton Utama Kerajaan Sunda (berdiri megah di atas rumput; sayap kiri & kanan keraton terbuka bisa dilewati!)
	var p := Rect2(PALACE_RECT.position.x * CELL, PALACE_RECT.position.y * CELL, PALACE_RECT.size.x * CELL, PALACE_RECT.size.y * CELL)
	_spawn_ysort_sprite(world_ysort, TEX_PALACE_MAIN, Vector2(1920, p.end.y + 4), Vector2(656, 444))

	# 2. 6 Saung / Pendopo Tradisional
	for sr in SAUNG_RECTS:
		var s := Rect2(sr.position.x * CELL, sr.position.y * CELL, sr.size.x * CELL, sr.size.y * CELL)
		_spawn_ysort_sprite(world_ysort, TEX_SAUNG, Vector2(s.get_center().x, s.end.y), Vector2(s.size.x + 28, s.size.y + 62))

	# 3. Kolam Patung Dewi Air Mancur Tengah
	_spawn_ysort_sprite_pivot(world_ysort, TEX_FOUNTAIN, FOUNTAIN_BASIN_CENTER + Vector2(0, 10), Vector2(400, 444), 0.72)

	# 4. Tebing Batu Air Terjun Berlumut Kiri & Kanan (menyatu tepat di tebing batu utara kolam!)
	for wx in [600.0, 3240.0]:
		_spawn_ysort_sprite(world_ysort, TEX_WATERFALL, Vector2(wx, 772), Vector2(184, 190))

	# 5. Pagar Depan Jembatan Kayu
	for br in BRIDGE_RECTS:
		var px := Rect2(br.position.x * CELL, br.position.y * CELL, br.size.x * CELL, br.size.y * CELL).grow_individual(18, 12, 18, 12)
		_spawn_ysort_sprite(world_ysort, TEX_BRIDGE_FRONT, Vector2(px.get_center().x, px.end.y), px.size)

	# 6. Pohon Berbunga Merah Muda (termasuk 2 pohon di halaman rumput kiri & kanan Keraton!)
	for fp in FLOWER_TREES:
		_spawn_ysort_sprite(world_ysort, TEX_FLOWER_TREE, fp, Vector2(188, 178))

	# 7. Rumpun Bambu Hias
	for bp in BAMBOO_SPOTS:
		_spawn_ysort_sprite(world_ysort, TEX_BAMBOO, bp, Vector2(142, 162))

	# 8. Lentera Batu Taman
	for lp in LANTERNS:
		_spawn_ysort_sprite(world_ysort, TEX_LANTERN, lp, Vector2(54, 96))

	# 9. Gerbang Candi Bentar Selatan (sisi dalam rata menghadap poros jalan tengah!)
	_spawn_ysort_sprite(world_ysort, TEX_CANDI_GATE, Vector2(1670, 2548), Vector2(176, 436), false)
	_spawn_ysort_sprite(world_ysort, TEX_CANDI_GATE, Vector2(2170, 2548), Vector2(176, 436), true)


func _spawn_ysort_sprite(parent: Node2D, tex: Texture2D, bottom_center: Vector2, target_size: Vector2, flip_horiz: bool = false) -> Sprite2D:
	return _spawn_ysort_sprite_pivot(parent, tex, bottom_center, target_size, 1.0, flip_horiz)


func _spawn_ysort_sprite_pivot(parent: Node2D, tex: Texture2D, anchor_pos: Vector2, target_size: Vector2, pivot_y_ratio: float, flip_horiz: bool = false) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.flip_h = flip_horiz
	var ts: Vector2 = tex.get_size()
	sp.scale = Vector2(target_size.x / maxf(1.0, ts.x), target_size.y / maxf(1.0, ts.y))
	sp.centered = false
	sp.offset = Vector2(-ts.x * 0.5, -ts.y * pivot_y_ratio)
	sp.position = anchor_pos
	parent.add_child(sp)
	return sp


func _draw() -> void:
	_draw_stone_paths_and_plaza()
	_draw_water_ponds()
	_draw_wooden_bridges_base()
	_draw_ground_shadows_and_glows()
	_draw_perimeter_walls()


func _draw_stone_paths_and_plaza() -> void:
	var stone_outline := Color(0.21, 0.16, 0.12, 1.0)
	var stone_rim := Color(0.38, 0.36, 0.31, 1.0)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				draw_rect(r.grow(5.0), stone_outline, true)
				draw_rect(r.grow(3.0), stone_rim, true)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				var u := float((gx % 2) * 128)
				var v := float((gy % 2) * 128)
				draw_texture_rect_region(TEX_STONE_TILE, r, Rect2(u, v, 128, 128))


func _draw_water_ponds() -> void:
	# 1. Tepian tanah/lumut gelap organik membulat di bawah batu kali
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 5 or v == 2:
				var c := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL)
				draw_circle(c, 58.0, Color(0.18, 0.28, 0.20, 1.0))

	# 2. Dasar air dangkal & tekstur air pixel-art lembut
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 5 or v == 2:
				var c := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL)
				draw_circle(c, 50.0, Color(0.18, 0.48, 0.56, 1.0))
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 5 or v == 2:
				var r := Rect2(gx * CELL, gy * CELL, CELL, CELL)
				var u := float((gx % 2) * 128)
				var v_off := float((gy % 2) * 128)
				draw_texture_rect_region(TEX_WATER_TILE, r, Rect2(u, v_off, 128, 128))

	# 3. Gugusan Batu Kali Berlumut di sepanjang seluruh garis pantai (menghilangkan bentuk sudut kotak kaku!)
	for st in pond_bank_stones:
		var pos: Vector2 = st["pos"]
		var rad: float = st["r"]
		var sh: float = st["shade"]
		draw_circle(pos + Vector2(1, 3), rad + 2.0, Color(0.12, 0.14, 0.12, 0.65))
		draw_circle(pos, rad + 1.5, Color(0.20, 0.19, 0.17, 1.0))
		draw_circle(pos, rad - 1.0, Color(sh, sh * 0.98, sh * 0.92, 1.0))
		draw_circle(pos + Vector2(-rad * 0.25, -rad * 0.25), rad * 0.45, Color(sh + 0.12, sh + 0.11, sh + 0.08, 0.85))
		if st["mossy"]:
			draw_circle(pos + Vector2(rad * 0.18, -rad * 0.22), rad * 0.42, Color(0.28, 0.50, 0.24, 0.88))

	# 4. Tebing batu pengapit Air Terjun Kiri & Kanan agar air terjun menyatu alami dengan tepian batu
	for wx in [600.0, 3240.0]:
		for off_x in [-78.0, -52.0, 52.0, 78.0]:
			var bpos := Vector2(wx + off_x, 654.0 + absf(off_x) * 0.18)
			draw_circle(bpos + Vector2(0, 3), 24.0, Color(0.16, 0.16, 0.14, 0.85))
			draw_circle(bpos, 21.0, Color(0.42, 0.41, 0.37, 1.0))
			draw_circle(bpos + Vector2(-4, -5), 11.0, Color(0.32, 0.52, 0.24, 0.9))

	# 5. Daun teratai & bunga lotus merah muda mengapung di permukaan kolam
	for lp in pond_lilies:
		draw_circle(lp + Vector2(1, 2), 14.0, Color(0.08, 0.24, 0.28, 0.45))
		draw_circle(lp, 13.0, Color(0.22, 0.56, 0.28, 0.95))
		draw_circle(lp + Vector2(-3, -2), 8.0, Color(0.32, 0.68, 0.34, 0.9))
		draw_circle(lp + Vector2(2, -1), 4.5, Color(0.96, 0.62, 0.74, 0.95))
		draw_circle(lp + Vector2(2, -1), 2.0, Color(1.0, 0.90, 0.52, 1.0))


func _draw_wooden_bridges_base() -> void:
	for br in BRIDGE_RECTS:
		var px := Rect2(br.position.x * CELL, br.position.y * CELL, br.size.x * CELL, br.size.y * CELL).grow_individual(18, 12, 18, 12)
		draw_rect(Rect2(px.position.x + 8, px.position.y + 18, px.size.x - 16, px.size.y - 10), Color(0, 0, 0, 0.28), true)
		draw_texture_rect(TEX_BRIDGE, px, false)


func _draw_ground_shadows_and_glows() -> void:
	# Bayangan oval tipis Kolam Patung Air Mancur Tengah
	draw_set_transform(FOUNTAIN_BASIN_CENTER + Vector2(0, 14), 0.0, Vector2(1.0, 0.64))
	draw_circle(Vector2.ZERO, 204.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for fp in FLOWER_TREES:
		draw_circle(fp + Vector2(4, -4), 56.0, Color(0, 0, 0, 0.22))
	for bp in BAMBOO_SPOTS:
		draw_circle(bp + Vector2(2, -4), 40.0, Color(0, 0, 0, 0.20))
	for bed in PLANT_BEDS:
		draw_set_transform(bed + Vector2(0, 26), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 44.0, Color(0.08, 0.14, 0.06, 0.26))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Lentera Batu: HANYA bayangan gelap kecil di bawah dudukan batu (TANPA lingkaran kuning!)
	for lp in LANTERNS:
		draw_set_transform(lp + Vector2(0, -2), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 22.0, Color(0, 0, 0, 0.24))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_perimeter_walls() -> void:
	for x in range(0, GRID_W * CELL, 320):
		var w := minf(324.0, float(GRID_W * CELL - x))
		draw_texture_rect(TEX_WALL_SEG, Rect2(x, -124, w, 208), false)

	for side_x in [0.0, float((GRID_W - 1) * CELL)]:
		# Dinding batu samping abu-taupe hangat selaras dengan Tembok Utara & Selatan
		draw_rect(Rect2(side_x, 76, CELL, (GRID_H - 2) * CELL + 8), Color(0.21, 0.16, 0.12, 1.0), true)
		draw_rect(Rect2(side_x + 4, 76, CELL - 8, (GRID_H - 2) * CELL + 8), Color(0.49, 0.47, 0.42, 1.0), true)
		draw_rect(Rect2(side_x + 12, 76, CELL - 24, (GRID_H - 2) * CELL + 8), Color(0.60, 0.58, 0.52, 1.0), true)
		draw_rect(Rect2(side_x + 16, 76, 4, (GRID_H - 2) * CELL + 8), Color(0.64, 0.58, 0.36, 0.88), true)
		draw_rect(Rect2(side_x + CELL - 20, 76, 4, (GRID_H - 2) * CELL + 8), Color(0.64, 0.58, 0.36, 0.88), true)
		for py in range(160, (GRID_H - 1) * CELL, 240):
			draw_texture_rect(TEX_WALL_PILLAR, Rect2(side_x + 4, py - 84, CELL - 8, 172), false)

	for x in range(0, 1480, 296):
		draw_texture_rect(TEX_WALL_SEG, Rect2(x, (GRID_H - 1) * CELL - 118, 300, 198), false)
	for x in range(2360, GRID_W * CELL, 296):
		var w := minf(300.0, float(GRID_W * CELL - x))
		draw_texture_rect(TEX_WALL_SEG, Rect2(x, (GRID_H - 1) * CELL - 118, w, 198), false)


class _GardenWaterOverlay extends Node2D:
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta * 2.4
		queue_redraw()

	func _draw() -> void:
		var wf_r: float = 16.0 + fmod(t * 16.0, 28.0)
		var wf_a: float = clampf(1.0 - (wf_r - 16.0) / 28.0, 0.0, 1.0)
		for wx in [600.0, 3240.0]:
			draw_arc(Vector2(wx, 760), wf_r, 0.0, TAU, 24, Color(0.88, 0.99, 1.0, wf_a * 0.62), 2.5)
