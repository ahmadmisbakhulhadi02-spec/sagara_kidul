extends Node2D
## Peta Level 3: Sungai Menuju Laut (6400 x 6400 px, grid 80 px = 80 x 80 sel)
## Gaya visual Pixel Art Top Down - Basic (Cainos) dengan 4 transisi bioma alami:
## 1. Hulu Hutan (meneruskan pepohonan & tanah Stage 2)
## 2. Cabang & Danau Rawa Diam keruh hijau-gelap (teratai, kayu lapuk, alang-alang, TANPA riak)
## 3. Muara Sungai (pohon bakau berakar tunjang & 3 jembatan batu kali pipih berlumut)
## 4. Pantai Selatan (pasir emas, kerang, semak pandan pantai, batu karang, pohon kelapa, & ombak zamrud)
##
## ATURAN KETAT ZERO-OVERLAP (Single Source of Truth dari cell_grid):
## - Tipe 0 = Hutan/darat tepi tak bisa dilewati (solid)
## - Tipe 1 = Jalan tepi sungai (walkable) — TIDAK PERNAH menimpa sel air!
## - Tipe 2 = Jembatan Batu Pijakan (walkable, 1-sel sempit) — SATU-SATUNYA cara menyeberangi air!
## - Tipe 3 = Aliran Sungai Utama biru cerah mengalir + animasi riak arus (solid, tak bisa diinjak)
## - Tipe 4 = Cabang & Danau Rawa Diam keruh hijau-gelap tanpa riak (solid, tak bisa diinjak)
## - Tipe 5 = Pasir Emas Pantai Selatan (walkable)
## - Tipe 6 = Ombak Samudra Selatan (solid)

const CELL: int = 80
const GRID_W: int = 80
const GRID_H: int = 80

# Aset lanjutan dari Hulu Hutan (Stage 2)
const TEX_DIRT: Texture2D = preload("res://assets/environments/stage2_dirt_tile.png")
const TEX_CANOPY: Texture2D = preload("res://assets/environments/stage2_canopy_tile.png")
const TEX_TREE_BANYAN: Texture2D = preload("res://assets/environments/stage2_tree_banyan.png")
const TEX_TREE_CANOPY: Texture2D = preload("res://assets/environments/stage2_tree_canopy.png")
const TEX_FERN_BUSH: Texture2D = preload("res://assets/environments/stage2_fern_bush.png")
const TEX_SHRINE: Texture2D = preload("res://assets/environments/stage2_forest_shrine.png")
const TEX_MOSS_STONE: Texture2D = preload("res://assets/objects/stage2_moss_stone.png")

# Aset khusus Stage 3 (Sungai, Rawa, Muara Bakau, Jembatan Batu, & Pantai Selatan)
const TEX_RIVER_FLOW: Texture2D = preload("res://assets/environments/stage3_river_flow_tile.png")
const TEX_SWAMP_WATER: Texture2D = preload("res://assets/environments/stage3_swamp_water_tile.png")
const TEX_BEACH_SAND: Texture2D = preload("res://assets/environments/stage3_beach_sand_tile.png")
const TEX_OCEAN: Texture2D = preload("res://assets/environments/stage3_ocean_tile.png")
const TEX_BRIDGE_V: Texture2D = preload("res://assets/environments/stage3_bridge_stone_v.png")
const TEX_BRIDGE_H: Texture2D = preload("res://assets/environments/stage3_bridge_stone_h.png")
const TEX_MANGROVE: Texture2D = preload("res://assets/environments/stage3_mangrove_tree.png")
const TEX_COCONUT: Texture2D = preload("res://assets/environments/stage3_coconut_palm.png")
const TEX_PANDAN: Texture2D = preload("res://assets/environments/stage3_coastal_pandan.png")
const TEX_SWAMP_DECOR: Texture2D = preload("res://assets/environments/stage3_swamp_decor.png")
const TEX_COASTAL_ROCK: Texture2D = preload("res://assets/environments/stage3_coastal_rock.png")
const TEX_BEACH_SHELLS: Texture2D = preload("res://assets/environments/stage3_beach_shells.png")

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

# Titik pusat 5 Danau Rawa (untuk dekorasi teratai, kayu lapuk, & alang-alang)
const SWAMP_LAKES: Array[Rect2i] = [
	Rect2i(30, 12, 6, 7),
	Rect2i(38, 18, 6, 6),
	Rect2i(4, 43, 7, 7),
	Rect2i(72, 42, 6, 6),
	Rect2i(72, 53, 6, 6),
]

# Pohon Bakau di tepi solid sekitar Muara (Persimpangan 3 -> 4, seluruhnya di sel solid = 0!)
const MANGROVE_SPOTS: Array[Vector2] = [
	Vector2(4870, 4040), Vector2(4870, 4320), Vector2(4890, 4790), Vector2(4880, 4980),
	Vector2(4350, 4080), Vector2(4350, 4440), Vector2(4350, 4800), Vector2(4350, 5140),
	Vector2(4160, 4080), Vector2(4180, 4620),
]

# Pohon Kelapa di tepi solid Pantai Selatan (sel solid = 0 di batas utara & barat pantai, tidak menghalangi pasir jalan!)
const COCONUT_SPOTS: Array[Vector2] = [
	Vector2(4920, 5095), Vector2(5200, 5090), Vector2(5480, 5095), Vector2(5760, 5100),
	Vector2(4340, 5420), Vector2(4180, 5580), Vector2(5980, 5085),
]

# Semak Pandan Pantai & Batu Karang di tepi Pantai Selatan (sel solid = 0 atau karang tepi laut)
const COASTAL_PANDAN_SPOTS: Array[Vector2] = [
	Vector2(4845, 5110), Vector2(5065, 5105), Vector2(5345, 5108), Vector2(5625, 5105),
	Vector2(5865, 5112), Vector2(4320, 5520), Vector2(4355, 5260),
]

const COASTAL_ROCK_SPOTS: Array[Vector2] = [
	Vector2(4310, 5620), Vector2(4090, 5690), Vector2(5975, 5240),
	Vector2(6010, 5490), Vector2(5980, 5675), Vector2(6160, 5740),
]

# Kerang & Bintang Laut rata pasir pantai (digambar di layer tanah agar Kadita melangkah DI ATASNYA!)
const BEACH_SHELL_SPOTS: Array[Vector2] = [
	Vector2(4760, 5240), Vector2(5020, 5480), Vector2(5360, 5220),
	Vector2(5580, 5510), Vector2(5810, 5340), Vector2(5160, 5595),
]

# Tugu Batu Lumut Sunda di hulu & jembatan (seluruhnya di darat solid = 0, tidak pernah di atas air!)
const RIVER_SHRINE_SPOTS: Array[Vector2] = [
	Vector2(985, 225),   # Dekat gerbang keluar hutan Stage 2 (cell 12, 2)
	Vector2(995, 1085),  # Dekat Jembatan Batu 1 (cell 12, 13)
	Vector2(2675, 3495), # Dekat Jembatan Batu 2 (cell 33, 43)
	Vector2(4360, 3960), # Dekat Jembatan Batu 3 / Muara (cell 54, 49)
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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

	ripple_node = _RiverRipplesOverlay.new()
	ripple_node.ripples = FLOW_RIPPLES
	ripple_node.z_index = 1
	ripple_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(ripple_node)
	queue_redraw()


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


## Menempatkan pepohonan lanjutan hutan Stage 2, pohon bakau muara, pohon kelapa pantai,
## semak pandan pantai, batu karang, dan tugu batu Sunda ke WorldYSort secara masuk akal.
func populate_ysort_props(world_ysort: Node2D) -> void:
	var props_root := Node2D.new()
	props_root.name = "RiverCoastProps"
	props_root.y_sort_enabled = true
	props_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world_ysort.add_child(props_root)

	# 1. Tugu Batu Lumut Sunda di hulu hutan & dekat jembatan
	for sp_pos in RIVER_SHRINE_SPOTS:
		var shr := Sprite2D.new()
		shr.texture = TEX_SHRINE
		shr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shr.position = sp_pos
		shr.offset = Vector2(0, -38)
		shr.scale = Vector2(0.95, 0.95)
		props_root.add_child(shr)

	# 2. Pohon Bakau Muara (akar tunjang ikonik di sekitar Muara Persimpangan 3 -> 4)
	for i in range(MANGROVE_SPOTS.size()):
		var mp: Vector2 = MANGROVE_SPOTS[i]
		var mg := Sprite2D.new()
		mg.texture = TEX_MANGROVE
		mg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mg.position = mp
		mg.offset = Vector2(0, -96)
		var sc: float = 0.88 if (i % 2 == 0) else 0.78
		mg.scale = Vector2(sc, sc)
		mg.flip_h = (i % 2 == 1)
		props_root.add_child(mg)

	# 3. Pohon Kelapa Pantai Selatan (di tepi bukit pasir solid utara & barat pantai)
	for i in range(COCONUT_SPOTS.size()):
		var cp: Vector2 = COCONUT_SPOTS[i]
		var palm := Sprite2D.new()
		palm.texture = TEX_COCONUT
		palm.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		palm.position = cp
		palm.offset = Vector2(0, -104)
		var sc_p: float = 0.92 if (i % 2 == 0) else 0.82
		palm.scale = Vector2(sc_p, sc_p)
		palm.flip_h = (i % 2 == 1)
		props_root.add_child(palm)

	# 4. Semak Pandan Pantai di batas pasir utara Pantai Selatan
	for i in range(COASTAL_PANDAN_SPOTS.size()):
		var pp: Vector2 = COASTAL_PANDAN_SPOTS[i]
		var pan := Sprite2D.new()
		pan.texture = TEX_PANDAN
		pan.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pan.position = pp
		pan.offset = Vector2(0, -42)
		pan.scale = Vector2(0.76, 0.76)
		pan.flip_h = (i % 2 == 1)
		props_root.add_child(pan)

	# 5. Batu Karang Pantai Selatan di tepi ombak timur & barat
	for i in range(COASTAL_ROCK_SPOTS.size()):
		var rp: Vector2 = COASTAL_ROCK_SPOTS[i]
		var rk := Sprite2D.new()
		rk.texture = TEX_COASTAL_ROCK
		rk.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rk.position = rp
		rk.offset = Vector2(0, -42)
		var sc_r: float = 0.88 if (i % 2 == 0) else 0.74
		rk.scale = Vector2(sc_r, sc_r)
		rk.flip_h = (i % 2 == 1)
		props_root.add_child(rk)

	# 6. Pepohonan Hutan Lanjutan Stage 2 di sel solid (cell == 0) area hulu & tengah sungai
	#    Menerapkan aturan 3/4 Top-Down yang sama persis dengan Stage 2:
	#    batang pohon HANYA muncul jika sel tepat di selatannya terbuka (jalan/air/pasir),
	#    sedangkan tepi selatan & lapis kedua memakai tajuk daun rimbun tanpa batang!
	for gy in range(0, 62):
		for gx in range(0, GRID_W):
			if cell_grid[gy][gx] != 0:
				continue
			# Jangan taruh pohon hutan di zona pantai selatan & muara bakau padat
			if gx >= 52 and gy >= 50:
				continue
			if gx >= 50 and gy >= 62:
				continue

			var world_cx: float = (gx + 0.5) * CELL
			var world_cy: float = (gy + 0.5) * CELL
			if _is_near_point_list(Vector2(world_cx, world_cy), MANGROVE_SPOTS, 130.0):
				continue
			if _is_near_point_list(Vector2(world_cx, world_cy), COCONUT_SPOTS, 130.0):
				continue
			if _is_near_point_list(Vector2(world_cx, world_cy), RIVER_SHRINE_SPOTS, 95.0):
				continue

			var adj_1: bool = _is_near_non_forest(gx, gy, 1)
			var adj_2: bool = (not adj_1) and _is_near_non_forest(gx, gy, 2)
			if not adj_1 and not adj_2:
				continue

			var h_hash: int = (gx * 31 + gy * 17) % 100
			var has_open_south: bool = (gy + 1 < GRID_H and cell_grid[gy + 1][gx] != 0)
			var has_open_north: bool = (gy > 0 and cell_grid[gy - 1][gx] != 0)

			if adj_1 and has_open_south:
				# Dinding utara jalur/sungai: pohon beringin/kanopi berbatang menapak tanah
				if (gx * 3 + gy) % 2 == 0:
					var ntree := Sprite2D.new()
					var use_banyan: bool = (h_hash % 5 < 3)
					ntree.texture = TEX_TREE_BANYAN if use_banyan else TEX_TREE_CANOPY
					ntree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					ntree.position = Vector2(world_cx + float((h_hash % 15) - 7), gy * CELL + 66.0)
					ntree.offset = Vector2(0, -110)
					var sc: float = 0.68 if use_banyan else 0.70
					ntree.scale = Vector2(sc, sc)
					ntree.flip_h = (h_hash % 2 == 1)
					props_root.add_child(ntree)
				elif h_hash < 58:
					var sbush := Sprite2D.new()
					sbush.texture = TEX_FERN_BUSH
					sbush.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					sbush.position = Vector2(world_cx + float((h_hash % 11) - 5), gy * CELL + 60.0)
					sbush.offset = Vector2(0, -58)
					sbush.scale = Vector2(0.56, 0.56)
					props_root.add_child(sbush)
			elif adj_1 and has_open_north:
				# Dinding selatan jalur/sungai: tajuk rimbun tanpa batang mengambang!
				var scrown := Sprite2D.new()
				scrown.texture = TEX_FERN_BUSH
				scrown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				scrown.position = Vector2(world_cx + float((h_hash % 13) - 6), gy * CELL + 66.0)
				scrown.offset = Vector2(0, -58)
				var sc_s: float = 0.68 if ((gx + gy) % 2 == 0) else 0.80
				scrown.scale = Vector2(sc_s, sc_s)
				scrown.flip_h = (h_hash % 2 == 1)
				scrown.modulate = Color(0.95, 0.98, 0.92, 1.0) if (h_hash % 3 == 0) else Color(0.86, 0.91, 0.84, 1.0)
				props_root.add_child(scrown)
			elif adj_1:
				var side_crown := Sprite2D.new()
				side_crown.texture = TEX_FERN_BUSH
				side_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				side_crown.position = Vector2(world_cx + float((h_hash % 13) - 6), gy * CELL + 64.0)
				side_crown.offset = Vector2(0, -60)
				var sc_side: float = 0.76 if (h_hash % 2 == 0) else 0.88
				side_crown.scale = Vector2(sc_side, sc_side)
				side_crown.flip_h = (h_hash % 2 == 1)
				side_crown.modulate = Color(0.92, 0.96, 0.88, 1.0) if (h_hash % 2 == 0) else Color(0.84, 0.89, 0.82, 1.0)
				props_root.add_child(side_crown)
			elif adj_2 and ((gx + gy) % 2 == 0):
				var b_crown := Sprite2D.new()
				b_crown.texture = TEX_FERN_BUSH
				b_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				b_crown.position = Vector2(world_cx + float((h_hash % 17) - 8), gy * CELL + 66.0)
				b_crown.offset = Vector2(0, -60)
				b_crown.scale = Vector2(0.90, 0.90)
				b_crown.flip_h = (h_hash % 3 == 0)
				b_crown.modulate = Color(0.84, 0.90, 0.82, 1.0)
				props_root.add_child(b_crown)


func _is_near_non_forest(gx: int, gy: int, radius: int) -> bool:
	for dy in range(-radius, radius + 1):
		var ny: int = gy + dy
		if ny < 0 or ny >= GRID_H:
			continue
		for dx in range(-radius, radius + 1):
			var nx: int = gx + dx
			if nx >= 0 and nx < GRID_W and cell_grid[ny][nx] != 0:
				return true
	return false


func _is_near_point_list(pt: Vector2, list_pts: Array[Vector2], dist: float) -> bool:
	var d2: float = dist * dist
	for item in list_pts:
		if pt.distance_squared_to(item) <= d2:
			return true
	return false


func _make_circle_poly(center: Vector2, radius: float, sides: int = 14) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(sides)
	for i in range(sides):
		var ang: float = TAU * float(i) / float(sides)
		pts[i] = center + Vector2(cos(ang), sin(ang)) * radius
	return pts


func _make_world_uvs(pts: PackedVector2Array, tile_px: float = 256.0) -> PackedVector2Array:
	var uvs := PackedVector2Array()
	uvs.resize(pts.size())
	for i in range(pts.size()):
		uvs[i] = pts[i] / tile_px
	return uvs


func _draw() -> void:
	_draw_deep_forest_canopy()
	_draw_organic_terrain()
	_draw_swamp_lake_details()
	_draw_stepping_stone_bridges()
	_draw_beach_shells_ground()


func _draw_deep_forest_canopy() -> void:
	# Ubin tajuk hutan seamless di bagian dalam area hutan (cell == 0) agar menyatu mulus dengan Stage 2
	var shadow_col := Color(0.14, 0.19, 0.07, 0.88)
	for gy in range(0, 62):
		for gx in range(0, GRID_W):
			if cell_grid[gy][gx] != 0:
				continue
			if gx >= 50 and gy >= 50:
				continue
			if _is_near_non_forest(gx, gy, 1):
				var cp := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL)
				draw_circle(cp, 48.0, Color(0.15, 0.21, 0.08, 0.45))
				continue

			var x0: float = gx * CELL
			var y0: float = gy * CELL
			if _is_near_non_forest(gx, gy, 2):
				var cp2 := Vector2(x0 + CELL * 0.5, y0 + CELL * 0.5)
				draw_circle(cp2, 58.0, shadow_col)
				var cpoly := _make_circle_poly(cp2, 52.0, 12)
				draw_colored_polygon(cpoly, Color(0.92, 0.95, 0.88, 1.0), _make_world_uvs(cpoly, 256.0), TEX_CANOPY)
			else:
				var rpoly := PackedVector2Array([
					Vector2(x0, y0),
					Vector2(x0 + CELL, y0),
					Vector2(x0 + CELL, y0 + CELL),
					Vector2(x0, y0 + CELL),
				])
				draw_colored_polygon(rpoly, Color(0.90, 0.94, 0.86, 1.0), _make_world_uvs(rpoly, 256.0), TEX_CANOPY)


func _draw_organic_terrain() -> void:
	# Render 100% organik & melengkung menggunakan ubin Pixel Art seamless (world-space UV)
	var verge_shadow := Color(0.24, 0.29, 0.11, 0.65)
	var verge_moss := Color(0.36, 0.43, 0.18, 0.84)
	var tint_forest_soil := Color(1.02, 0.97, 0.89, 1.0) # Melanjutkan tanah akhir Stage 2
	var tint_estuary_soil := Color(1.10, 1.04, 0.88, 1.0) # Tanah muara makin hangat menuju pasir
	var beach_rim := Color(0.76, 0.68, 0.46, 0.90)
	var swamp_rim := Color(0.18, 0.24, 0.15, 0.92)
	var river_rim := Color(0.32, 0.38, 0.26, 0.88)

	# 1. Ombak Samudra Laut Selatan (Tipe 6 — ubin laut zamrud dalam)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 6:
				var p := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL + sin(float(gx) * 0.45) * 10.0)
				var opoly := _make_circle_poly(p, 60.0, 12)
				draw_colored_polygon(opoly, Color(1.0, 1.0, 1.0, 1.0), _make_world_uvs(opoly, 256.0), TEX_OCEAN)

	# 2. Pasir Emas Pantai Selatan (Tipe 5 — ubin pasir emas)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 5:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.4) * 8.0, (gy + 0.5) * CELL + cos(float(gx) * 0.4) * 8.0)
				draw_circle(p, 62.0, beach_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 5:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.4) * 8.0, (gy + 0.5) * CELL + cos(float(gx) * 0.4) * 8.0)
				var spoly := _make_circle_poly(p, 55.0, 14)
				draw_colored_polygon(spoly, Color(1.0, 1.0, 1.0, 1.0), _make_world_uvs(spoly, 256.0), TEX_BEACH_SAND)

	# 3. Jalan Tepi Sungai (Tipe 1 — ubin tanah hutan seamless dengan transisi bioma)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.5) * 10.0, (gy + 0.5) * CELL + cos(float(gx) * 0.5) * 10.0)
				draw_circle(p, 60.0, verge_shadow)
				draw_circle(p, 56.0, verge_moss)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 1:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.5) * 10.0, (gy + 0.5) * CELL + cos(float(gx) * 0.5) * 10.0)
				var dpoly := _make_circle_poly(p, 51.0, 14)
				var bcol: Color = tint_forest_soil if gy < 46 else tint_estuary_soil
				draw_colored_polygon(dpoly, bcol, _make_world_uvs(dpoly, 256.0), TEX_DIRT)

	# 4. Cabang & Danau Rawa Diam Keruh (Tipe 4 — ubin air rawa gelap tenang, TANPA riak!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 4:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.55) * 12.0, (gy + 0.5) * CELL + cos(float(gx) * 0.55) * 12.0)
				draw_circle(p, 58.0, swamp_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if cell_grid[gy][gx] == 4:
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.55) * 12.0, (gy + 0.5) * CELL + cos(float(gx) * 0.55) * 12.0)
				var swpoly := _make_circle_poly(p, 51.0, 14)
				draw_colored_polygon(swpoly, Color(1.0, 1.0, 1.0, 1.0), _make_world_uvs(swpoly, 256.0), TEX_SWAMP_WATER)

	# 5. Aliran Sungai Utama Biru Cerah (Tipe 3 & bawah Jembatan Tipe 2 — ubin air mengalir jernih!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 3 or v == 2:
				var wob: float = 0.0 if v == 2 else 12.0
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.48) * wob, (gy + 0.5) * CELL + cos(float(gx) * 0.48) * wob)
				draw_circle(p, 60.0, river_rim)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			var v: int = cell_grid[gy][gx]
			if v == 3 or v == 2:
				var wob: float = 0.0 if v == 2 else 12.0
				var p := Vector2((gx + 0.5) * CELL + sin(float(gy) * 0.48) * wob, (gy + 0.5) * CELL + cos(float(gx) * 0.48) * wob)
				var rvpoly := _make_circle_poly(p, 53.0, 14)
				draw_colored_polygon(rvpoly, Color(1.0, 1.0, 1.0, 1.0), _make_world_uvs(rvpoly, 256.0), TEX_RIVER_FLOW)


func _draw_swamp_lake_details() -> void:
	# Bentuk 5 Danau Rawa menjadi kolam oval keruh + dekorasi Pixel Art teratai, kayu lapuk, & alang-alang
	for i in range(SWAMP_LAKES.size()):
		var lk: Rect2i = SWAMP_LAKES[i]
		var px := Rect2(lk.position.x * CELL, lk.position.y * CELL, lk.size.x * CELL, lk.size.y * CELL)
		var center: Vector2 = px.get_center()
		var rad: float = minf(px.size.x, px.size.y) * 0.52
		var lkpoly := _make_circle_poly(center, rad, 18)
		draw_colored_polygon(lkpoly, Color(0.92, 0.96, 0.92, 1.0), _make_world_uvs(lkpoly, 256.0), TEX_SWAMP_WATER)

		# Pasang 2 cluster dekorasi Pixel Art teratai + kayu lapuk + alang-alang di atas danau rawa
		var sz1 := Vector2(168.0, 142.0)
		var sz2 := Vector2(132.0, 112.0)
		draw_texture_rect(TEX_SWAMP_DECOR, Rect2(center - Vector2(115, 95), sz1), false)
		draw_texture_rect(TEX_SWAMP_DECOR, Rect2(center + Vector2(95, -20), Vector2(-sz2.x, sz2.y)), false)


func _draw_stepping_stone_bridges() -> void:
	# Jembatan Batu Pijakan Pixel Art digambar rata air (z_index = -10) agar Kadita SELALU berjalan DI ATAS batu!
	for r in BRIDGE_RECTS:
		var px := Rect2(r.position.x * CELL, r.position.y * CELL, r.size.x * CELL, r.size.y * CELL)
		if r.size.x >= r.size.y:
			# Jembatan Horizontal (Bridge 3: Muara Sungai 240x80)
			draw_rect(Rect2(px.position.x - 4, px.position.y + 12, px.size.x + 8, px.size.y - 24), Color(0.05, 0.24, 0.34, 0.36), true)
			draw_texture_rect(TEX_BRIDGE_H, Rect2(px.position.x - 8, px.position.y + 7, px.size.x + 16, 66), false)
		else:
			# Jembatan Vertikal (Bridge 1: 80x160 & Bridge 2: 80x240)
			draw_rect(Rect2(px.position.x + 6, px.position.y - 4, px.size.x - 12, px.size.y + 8), Color(0.05, 0.24, 0.34, 0.36), true)
			draw_texture_rect(TEX_BRIDGE_V, Rect2(px.position.x + 2, px.position.y - 6, 76, px.size.y + 12), false)


func _draw_beach_shells_ground() -> void:
	# Kerang & bintang laut rata pasir pantai (z_index = -10) agar Kadita melangkah DI ATASNYA!
	var sz := Vector2(68.0, 58.0)
	for i in range(BEACH_SHELL_SPOTS.size()):
		var bp: Vector2 = BEACH_SHELL_SPOTS[i]
		if i % 2 == 0:
			draw_texture_rect(TEX_BEACH_SHELLS, Rect2(bp - sz * 0.5, sz), false)
		else:
			draw_texture_rect(TEX_BEACH_SHELLS, Rect2(bp.x + sz.x * 0.5, bp.y - sz.y * 0.5, -sz.x, sz.y), false)


class _RiverRipplesOverlay extends Node2D:
	var ripples: Array[Dictionary] = []
	var phase: float = 0.0

	func _process(delta: float) -> void:
		phase += delta * 2.6
		queue_redraw()

	func _draw() -> void:
		# 1. Riak arus Pixel Art bergerak HANYA di Aliran Sungai Utama (Tipe 3)
		var offset_val: float = fmod(phase * 28.0, 56.0)
		for r in ripples:
			var base_pos: Vector2 = r["pos"]
			var dir: Vector2 = r["dir"]
			var p: Vector2 = base_pos + dir * offset_val
			var perp := Vector2(-dir.y, dir.x)
			draw_line(p - dir * 16.0 - perp * 12.0, p + dir * 16.0, Color(0.90, 0.99, 1.0, 0.84), 4.0, false)
			draw_line(p - dir * 16.0 + perp * 12.0, p + dir * 16.0, Color(0.90, 0.99, 1.0, 0.84), 4.0, false)
			# Kilau piksel sekunder
			var p2: Vector2 = base_pos + dir * fmod(offset_val + 28.0, 56.0)
			draw_rect(Rect2(p2 - Vector2(4, 4), Vector2(8, 4)), Color(0.94, 1.0, 1.0, 0.68), true)

		# 2. Buih ombak Pantai Selatan bergerak maju-mundur halus di bibir pantai (row 71, y = 5680)
		var wave_shift: float = sin(phase * 1.1) * 10.0
		var foam_a: float = 0.65 + 0.25 * cos(phase * 1.1)
		for x in range(4580, 6280, 96):
			var wx: float = float(x) + sin(float(x) * 0.02 + phase) * 6.0
			draw_rect(Rect2(wx, 5682.0 + wave_shift, 64.0, 6.0), Color(0.92, 0.99, 1.0, foam_a), true)
			draw_rect(Rect2(wx + 12.0, 5690.0 + wave_shift, 40.0, 4.0), Color(0.76, 0.96, 0.96, foam_a * 0.7), true)
			draw_rect(Rect2(wx + 24.0, 5742.0 - wave_shift * 0.6, 54.0, 4.0), Color(0.84, 0.98, 0.98, 0.42), true)
