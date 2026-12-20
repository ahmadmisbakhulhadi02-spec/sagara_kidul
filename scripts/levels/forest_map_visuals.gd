extends Node2D
## Peta Labirin Tengah Hutan Level 2 (6720 x 5670 px, grid 70 px = 96 x 81 sel, koridor 140 px):
## - Gaya visual Pixel Art selaras dengan Pixel Art Top Down - Basic (Cainos) bertema Hutan Sunda.
## - Fase 1 (Pra-Gua): Mini-labirin utara dari Start (3080, 385) menuju Gua Pertapaan
##   dengan 3 cabang palsu buntu sebelum Gua.
## - Fase 2 (Pasca-Gua): Labirin berliku dengan 5 cabang buntu panjang menuju
##   Sungai beriak diagonal di pojok kiri bawah (Titik 4: 1085, 5040).
## - Pepohonan beringin, pohon kanopi hutan, semak pakis, tugu batu lumut Sunda, dan barikade
##   ditempatkan di dalam WorldYSort agar urutan depan-belakang (Y-Sort) terhadap Kadita masuk akal.

const CELL: int = 70
const GRID_W: int = 96
const GRID_H: int = 81

const TEX_DIRT: Texture2D = preload("res://assets/environments/stage2_dirt_tile.png")
const TEX_CANOPY: Texture2D = preload("res://assets/environments/stage2_canopy_tile.png")
const TEX_RIVER: Texture2D = preload("res://assets/environments/stage2_river_tile.png")
const TEX_TREE_BANYAN: Texture2D = preload("res://assets/environments/stage2_tree_banyan.png")
const TEX_TREE_CANOPY: Texture2D = preload("res://assets/environments/stage2_tree_canopy.png")
const TEX_FERN_BUSH: Texture2D = preload("res://assets/environments/stage2_fern_bush.png")
const TEX_SHRINE: Texture2D = preload("res://assets/environments/stage2_forest_shrine.png")
const TEX_BARRICADE: Texture2D = preload("res://assets/environments/stage2_dead_end_barricade.png")
const TEX_MOSS_STONE: Texture2D = preload("res://assets/objects/stage2_moss_stone.png")

var walkable_grid: Array = []

# Segmen jalur (col, row, width_cells, height_cells — koridor 2 sel = 140 px).
const CORRIDOR_CELLS: Array[Rect2i] = [
	# === FASE 1: START (44, 5.5) -> MINI-LABIRIN UTARA -> GUA ===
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

	# Area Simpangan Lingkaran kiri-atas + Pelataran Gua Pertapaan yang lapang
	Rect2i(16, 9, 13, 2),  # Atas loop (x: 1120..2030)
	Rect2i(17, 9, 2, 15),  # Koridor kiri loop (x: 1190..1330, lewat bersih di sisi timur tebing Gua!)
	Rect2i(14, 14, 5, 4),  # Pelataran depan mulut Gua Pertapaan (x: 980..1330, y: 980..1260)
	Rect2i(15, 17, 4, 7),  # Sambungan pelataran Gua ke bawah loop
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

	# === VARIASI LEBAR, KELOKAN ORGANIK, & KANTONG HUTAN ===
	Rect2i(42, 6, 4, 3),   # Kantong rindang dekat Start
	Rect2i(38, 12, 4, 4),  # Kelokan lebar Pra-Gua
	Rect2i(20, 27, 4, 4),  # Kantong akar setelah Gerbang Akar
	Rect2i(26, 33, 4, 4),  # Lekukan batu berlumut Simpangan 1
	Rect2i(38, 34, 4, 4),  # Pelataran reruntuhan lumut tengah
	Rect2i(59, 31, 4, 5),  # Kantong rindang kanan tengah
	Rect2i(53, 46, 4, 4),  # Pelataran pakis setelah Simpangan 2
	Rect2i(39, 55, 4, 4),  # Kelokan hutan bawah tengah
	Rect2i(32, 65, 4, 4),  # Kantong batu kali menjelang Ruang Luas 3
]

# Batu berlumut HANYA di pintu masuk 3 jalur benar (+25) — tidak pernah di jalan buntu!
const MOSS_CLUE_SPOTS: Array[Vector2] = [
	Vector2(1740, 2450), Vector2(1940, 2450), # Pintu masuk Jalur Benar 2
	Vector2(3850, 3120), Vector2(3850, 3310), # Pintu masuk Jalur Benar 3
	Vector2(2380, 4490), Vector2(2380, 4740), # Pintu masuk Jalur Benar 4 (menuju Sungai)
]

# Barikade kayu tumbang & batu besar di ujung semua 8 jalan buntu (terlihat jelas dari jarak pandang trigger!).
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

# Tugu Batu Lumut Sunda di tepi dinding pelataran hutan sebagai penanda suasana kerajaan Sunda kuno.
const FOREST_SHRINE_SPOTS: Array[Vector2] = [
	Vector2(2965, 355),  # Dekat titik awal masuk hutan
	Vector2(2240, 955),  # Tepi utara Ruang Luas 1
	Vector2(1295, 960),  # Sisi kanan pelataran Gua Pertapaan (rapi di tepi pohon)
	Vector2(1435, 1795), # Sisi barat Gerbang Akar
	Vector2(3395, 1725), # Tepi utara Ruang Luas 2
	Vector2(4165, 2905), # Dekat Simpangan Tengah-Kanan
	Vector2(2765, 4305), # Dekat Simpangan Bawah-Tengah
	Vector2(1645, 4805), # Tepi utara Ruang Luas 3 menjelang Sungai
]


func _init() -> void:
	_build_walkable_grid()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	queue_redraw()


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

	# Collision padat untuk bangunan Gua Pertapaan (mencegah Kadita menembus dinding/pintu batu gua,
	# sambil menyisakan pelataran tangga di y >= 993 agar trigger CaveZone di (1075, 1020) tetap mudah aktif)
	var cave_shape := RectangleShape2D.new()
	cave_shape.size = Vector2(218, 176)
	var cave_col := CollisionShape2D.new()
	cave_col.name = "CaveSolidCollider"
	cave_col.shape = cave_shape
	cave_col.position = Vector2(1075, 905)
	walls_body.add_child(cave_col)

	# Collision padat pada alas 8 Tugu Batu Lumut Sunda agar tidak bisa ditembus karakter
	for i in range(FOREST_SHRINE_SPOTS.size()):
		var sp_pos: Vector2 = FOREST_SHRINE_SPOTS[i]
		var shrine_shape := RectangleShape2D.new()
		shrine_shape.size = Vector2(44, 30)
		var shrine_col := CollisionShape2D.new()
		shrine_col.name = "ShrineCollider_%d" % i
		shrine_col.shape = shrine_shape
		shrine_col.position = sp_pos + Vector2(0, -11)
		walls_body.add_child(shrine_col)

	# Collision padat pada 8 Barikade Kayu Tumbang di ujung jalan buntu
	for i in range(DEAD_END_BARRICADES.size()):
		var dp: Vector2 = DEAD_END_BARRICADES[i]
		var bar_shape := RectangleShape2D.new()
		bar_shape.size = Vector2(118, 42)
		var bar_col := CollisionShape2D.new()
		bar_col.name = "BarricadeCollider_%d" % i
		bar_col.shape = bar_shape
		bar_col.position = dp + Vector2(0, 2)
		walls_body.add_child(bar_col)


## Menempatkan pepohonan hutan, semak pakis, tugu batu lumut, batu penunjuk jalur benar,
## dan barikade jalan buntu ke dalam WorldYSort agar urutan depan-belakang (Y-Sort) akurat.
func populate_ysort_props(world_ysort: Node2D) -> void:
	var props_root := Node2D.new()
	props_root.name = "ForestProps"
	props_root.y_sort_enabled = true
	props_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	world_ysort.add_child(props_root)

	# 1. Barikade Kayu Tumbang & Batu Besar di 8 Jalan Buntu
	# (Catatan: Batu Berlumut MOSS_CLUE_SPOTS digambar rata tanah di _draw() agar tidak menimpa Kadita!)
	for i in range(DEAD_END_BARRICADES.size()):
		var dp: Vector2 = DEAD_END_BARRICADES[i]
		var bar := Sprite2D.new()
		bar.texture = TEX_BARRICADE
		bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bar.position = dp + Vector2(0, 18)
		bar.offset = Vector2(0, -38)
		bar.scale = Vector2(1.06, 1.15)
		bar.flip_h = (i % 2 == 1)
		props_root.add_child(bar)

	# 3. Tugu Batu Lumut Sunda di titik-titik suasana hutan
	for sp_pos in FOREST_SHRINE_SPOTS:
		var shr := Sprite2D.new()
		shr.texture = TEX_SHRINE
		shr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shr.position = sp_pos
		shr.offset = Vector2(0, -38)
		shr.scale = Vector2(0.95, 0.95)
		props_root.add_child(shr)

	# 4. Batu Berlumut & Semak Pakis di sepanjang tepian Sungai pojok kiri bawah
	for i in range(11):
		var t: float = float(i) / 10.0
		var bp := Vector2(lerpf(350.0, 1025.0, t), lerpf(4325.0, 5610.0, t))
		var rock := Sprite2D.new()
		rock.texture = TEX_MOSS_STONE if (i % 2 == 0) else TEX_FERN_BUSH
		rock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rock.position = bp
		if i % 2 == 0:
			rock.scale = Vector2(0.82, 0.82)
			rock.offset = Vector2(0, -14)
		else:
			rock.scale = Vector2(0.48, 0.48)
			rock.offset = Vector2(0, -42)
		rock.flip_h = (i % 3 == 0)
		props_root.add_child(rock)

	# 5. Pepohonan Beringin, Pohon Kanopi Hutan, & Semak Pakis di sel dinding tepi jalur (Y-Sorted!)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if walkable_grid[gy][gx]:
				continue
			# Jangan taruh pohon di atas aliran Sungai pojok kiri bawah
			if gx <= 15 and gy >= 61:
				continue
			var world_cx: float = (gx + 0.5) * CELL
			var world_cy: float = (gy + 0.5) * CELL
			# Sisakan ruang bersih untuk tebing Gua Pertapaan (1070, 965) & Gerbang Akar (1540, 1820)
			if Rect2(900.0, 740.0, 290.0, 260.0).has_point(Vector2(world_cx, world_cy)):
				continue
			if world_cx > 1420.0 and world_cx < 1660.0 and world_cy > 1745.0 and world_cy < 1885.0:
				continue
			if _is_near_point_list(Vector2(world_cx, world_cy), DEAD_END_BARRICADES, 115.0):
				continue

			var adj_1: bool = _is_near_walkable(gx, gy, 1)
			var adj_2: bool = (not adj_1) and _is_near_walkable(gx, gy, 2)
			if not adj_1 and not adj_2:
				continue

			var h_hash: int = (gx * 31 + gy * 17) % 100
			# Aturan perspektif 3/4 Top-Down yang masuk akal:
			# - Batang pohon HANYA terlihat jika sel tepat di SELATAN pohon adalah tanah/jalur terbuka
			#   (has_walkable_south == true), karena kakinya menapak lantai hutan.
			# - Jika sel di selatan pohon masih berupa hutan/kanopi lebat (has_walkable_south == false),
			#   batangnya tertutup kanopi di depannya -> tampilkan tajuk daun rimbun tanpa batang!
			var has_walkable_north: bool = (gy > 0 and walkable_grid[gy - 1][gx])
			var has_walkable_south: bool = (gy + 1 < GRID_H and walkable_grid[gy + 1][gx])

			if adj_1 and has_walkable_south:
				# Dinding UTARA koridor: batang & akar gantung menapak langsung di tepi tanah!
				if (gx * 3 + gy) % 2 == 0:
					var ntree := Sprite2D.new()
					var use_banyan: bool = (h_hash % 5 < 3)
					ntree.texture = TEX_TREE_BANYAN if use_banyan else TEX_TREE_CANOPY
					ntree.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					ntree.position = Vector2(world_cx + float((h_hash % 15) - 7), gy * CELL + 58.0)
					ntree.offset = Vector2(0, -110)
					var sc: float = 0.66 if use_banyan else 0.68
					ntree.scale = Vector2(sc, sc)
					ntree.flip_h = (h_hash % 2 == 1)
					props_root.add_child(ntree)
				elif h_hash < 60:
					var sbush := Sprite2D.new()
					sbush.texture = TEX_FERN_BUSH
					sbush.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					sbush.position = Vector2(world_cx + float((h_hash % 11) - 5), gy * CELL + 52.0)
					sbush.offset = Vector2(0, -58)
					sbush.scale = Vector2(0.56, 0.56)
					props_root.add_child(sbush)
			elif adj_1 and has_walkable_north:
				# Dinding SELATAN koridor: hanya tajuk daun rimbun (tanpa batang mengambang di atas kanopi!)
				# Jangkar sedikit mundur agar puncak daun hanya menyentuh bibir bawah jalur (~22 px)
				var crown := Sprite2D.new()
				crown.texture = TEX_FERN_BUSH
				crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				crown.position = Vector2(world_cx + float((h_hash % 13) - 6), gy * CELL + 62.0)
				crown.offset = Vector2(0, -58)
				var sc_s: float = 0.66 if ((gx + gy) % 2 == 0) else 0.78
				crown.scale = Vector2(sc_s, sc_s)
				crown.flip_h = (h_hash % 2 == 1)
				crown.modulate = Color(0.95, 0.98, 0.92, 1.0) if (h_hash % 3 == 0) else Color(0.86, 0.91, 0.84, 1.0)
				props_root.add_child(crown)
			elif adj_1:
				# Dinding Barat / Timur koridor yang di selatannya masih hutan lebat: tajuk rimbun tanpa batang
				var side_crown := Sprite2D.new()
				side_crown.texture = TEX_FERN_BUSH
				side_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				side_crown.position = Vector2(world_cx + float((h_hash % 13) - 6), gy * CELL + 58.0)
				side_crown.offset = Vector2(0, -60)
				var sc_side: float = 0.74 if (h_hash % 2 == 0) else 0.86
				side_crown.scale = Vector2(sc_side, sc_side)
				side_crown.flip_h = (h_hash % 2 == 1)
				side_crown.modulate = Color(0.92, 0.96, 0.88, 1.0) if (h_hash % 2 == 0) else Color(0.84, 0.89, 0.82, 1.0)
				props_root.add_child(side_crown)
			elif adj_2 and ((gx + gy) % 2 == 0):
				# Lapis kedua kanopi hutan: tajuk rimbun tanpa batang agar menyatu halus ke ubin kanopi dalam
				var b_crown := Sprite2D.new()
				b_crown.texture = TEX_FERN_BUSH
				b_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				b_crown.position = Vector2(world_cx + float((h_hash % 17) - 8), gy * CELL + 60.0)
				b_crown.offset = Vector2(0, -60)
				b_crown.scale = Vector2(0.88, 0.88)
				b_crown.flip_h = (h_hash % 3 == 0)
				b_crown.modulate = Color(0.84, 0.90, 0.82, 1.0)
				props_root.add_child(b_crown)


func _is_near_point_list(pt: Vector2, list_pts: Array[Vector2], dist: float) -> bool:
	var d2: float = dist * dist
	for item in list_pts:
		if pt.distance_squared_to(item) <= d2:
			return true
	return false


func _draw() -> void:
	_draw_deep_forest_canopy()
	_draw_trails()
	_draw_moss_clues()
	_draw_bottom_left_river()
	_draw_sunbeams()


func _draw_moss_clues() -> void:
	# Batu Berlumut digambar rata tanah di layer bawah (z_index = -10) agar Kadita selalu melangkah DI ATASNYA!
	var sz := Vector2(78.0, 65.0)
	for i in range(MOSS_CLUE_SPOTS.size()):
		var mp: Vector2 = MOSS_CLUE_SPOTS[i]
		var rect := Rect2(mp - sz * 0.5, sz)
		if i % 2 == 1:
			rect = Rect2(mp.x + sz.x * 0.5, mp.y - sz.y * 0.5, -sz.x, sz.y)
		draw_texture_rect(TEX_MOSS_STONE, rect, false)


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


func _draw_deep_forest_canopy() -> void:
	# Sel hutan bagian dalam menggunakan tekstur tajuk daun Pixel Art seamless (stage2_canopy_tile.png)
	# sehingga seluruh hamparan hutan lebat penuh detail piksel tanpa kotak/lingkaran polos.
	var shadow_col := Color(0.14, 0.19, 0.07, 0.88)
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if walkable_grid[gy][gx]:
				continue
			if gx <= 15 and gy >= 61:
				continue
			if _is_near_walkable(gx, gy, 1):
				# Bayangan lantai hutan di bawah pepohonan tepi jalur
				var cp := Vector2((gx + 0.5) * CELL, (gy + 0.5) * CELL)
				draw_circle(cp, 44.0, Color(0.15, 0.21, 0.08, 0.48))
				continue

			var x0: float = gx * CELL
			var y0: float = gy * CELL
			if _is_near_walkable(gx, gy, 2):
				var cp2 := Vector2(x0 + CELL * 0.5, y0 + CELL * 0.5)
				draw_circle(cp2, 54.0, shadow_col)
				var cpoly := _make_circle_poly(cp2, 48.0, 12)
				draw_colored_polygon(cpoly, Color(0.92, 0.95, 0.88, 1.0), _make_world_uvs(cpoly, 256.0), TEX_CANOPY)
			else:
				var rpoly := PackedVector2Array([
					Vector2(x0, y0),
					Vector2(x0 + CELL, y0),
					Vector2(x0 + CELL, y0 + CELL),
					Vector2(x0, y0 + CELL),
				])
				draw_colored_polygon(rpoly, Color(0.90, 0.94, 0.86, 1.0), _make_world_uvs(rpoly, 256.0), TEX_CANOPY)


func _draw_trails() -> void:
	# Jalur tanah hutan Pixel Art berkelok organik (sine-wave wobble) menggunakan stage2_dirt_tile.png seamless!
	var verge_shadow := Color(0.24, 0.29, 0.11, 0.68)
	var verge_moss := Color(0.35, 0.42, 0.16, 0.85)
	var tint_north := Color(0.92, 0.90, 0.86, 1.0) # Bioma Utara: tanah hutan lembap
	var tint_mid := Color(0.95, 0.98, 0.88, 1.0)   # Bioma Tengah: tanah berlumut
	var tint_south := Color(1.04, 0.99, 0.90, 1.0) # Bioma Selatan: tanah berpasir dekat sungai

	# Pass 1: Tepian rumput-lumut organik membulat
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if not walkable_grid[gy][gx]:
				continue
			var wob_x: float = sin(float(gy) * 0.55) * 13.0
			var wob_y: float = cos(float(gx) * 0.55) * 13.0
			var p := Vector2((gx + 0.5) * CELL + wob_x, (gy + 0.5) * CELL + wob_y)
			draw_circle(p, 56.0, verge_shadow)
			draw_circle(p, 52.0, verge_moss)

	# Pass 2: Isi jalur menggunakan tekstur Pixel Art stage2_dirt_tile.png dengan world-space UV seamless
	for gy in range(GRID_H):
		for gx in range(GRID_W):
			if not walkable_grid[gy][gx]:
				continue
			var wob_x: float = sin(float(gy) * 0.55) * 13.0
			var wob_y: float = cos(float(gx) * 0.55) * 13.0
			var p := Vector2((gx + 0.5) * CELL + wob_x, (gy + 0.5) * CELL + wob_y)
			var mod_col: Color = tint_north if gy < 25 else (tint_mid if gy < 54 else tint_south)
			var dpoly := _make_circle_poly(p, 47.0, 14)
			draw_colored_polygon(dpoly, mod_col, _make_world_uvs(dpoly, 256.0), TEX_DIRT)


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
	# Tepian tanah-batu sungai + air sungai Pixel Art stage2_river_tile.png di pojok kiri bawah
	var outer_verge := PackedVector2Array([
		Vector2(0, 4240),
		Vector2(415, 4240),
		Vector2(1115, 5670),
		Vector2(0, 5670),
	])
	var bank_poly := PackedVector2Array([
		Vector2(0, 4270),
		Vector2(385, 4270),
		Vector2(1085, 5670),
		Vector2(0, 5670),
	])
	var wet_rim := PackedVector2Array([
		Vector2(0, 4332),
		Vector2(325, 4332),
		Vector2(1012, 5670),
		Vector2(0, 5670),
	])
	var river_poly := PackedVector2Array([
		Vector2(0, 4352),
		Vector2(308, 4352),
		Vector2(992, 5670),
		Vector2(0, 5670),
	])
	draw_colored_polygon(outer_verge, Color(0.24, 0.28, 0.12, 0.85))
	draw_colored_polygon(bank_poly, Color(1.02, 0.96, 0.86, 1.0), _make_world_uvs(bank_poly, 256.0), TEX_DIRT)
	draw_colored_polygon(wet_rim, Color(0.20, 0.26, 0.24, 0.92))
	draw_colored_polygon(river_poly, Color(1.0, 1.0, 1.0, 1.0), _make_world_uvs(river_poly, 256.0), TEX_RIVER)


func _draw_sunbeams() -> void:
	# Sinar matahari lembut menembus celah kanopi hutan.
	var beam_col := Color(0.95, 0.96, 0.72, 0.045)
	for bx in [1100.0, 2650.0, 4200.0, 5600.0]:
		var poly := PackedVector2Array([
			Vector2(bx, 0),
			Vector2(bx + 210, 0),
			Vector2(bx + 900, 5670),
			Vector2(bx + 660, 5670),
		])
		draw_colored_polygon(poly, beam_col)
