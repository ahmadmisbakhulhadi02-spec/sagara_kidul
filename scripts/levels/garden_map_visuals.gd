extends Node2D
## Menggambar detail visual lembut untuk peta Level 1 (Taman Istana):
## - Jalan setapak batu tersambung utuh dengan tepian rapi & batu pijakan
## - 7 petak kebun berbingkai batu/kayu untuk masing-masing tanaman
## - 2 kolam hias bertepian batu + daun teratai
## - Pagar taman istana, pilar gerbang utara, pagar semak rapi, dan taburan bunga taman.
## Catatan: Layer ini murni visual (di bawah karakter) dan dapat disembunyikan jika nanti diganti PNG map final.

# Koordinat 7 petak kebun tanaman (sama persis dengan posisi node PlantSpot di Level 1).
const PLANT_BEDS: Array[Vector2] = [
	Vector2(420, 390),   # Lidah Buaya (Kiri Atas)
	Vector2(2140, 1210), # Daun Jarak (Kanan Bawah)
	Vector2(420, 1210),  # Kunyit (Kiri Bawah)
	Vector2(2140, 390),  # Daun Binahong (Kanan Atas)
	Vector2(1010, 390),  # Jahe (Tengah-Kiri Atas)
	Vector2(1550, 390),  # Serai (Tengah-Kanan Atas)
	Vector2(1010, 1210), # Daun Pandan (Tengah-Kiri Bawah)
]

# Posisi rumpun bunga hias taman (pengisi ruang kosong agar natural).
const FLOWER_SPOTS: Array[Vector2] = [
	Vector2(150, 160), Vector2(160, 560), Vector2(150, 980), Vector2(160, 1460),
	Vector2(2410, 160), Vector2(2420, 620), Vector2(2410, 980), Vector2(2400, 1460),
	Vector2(620, 150), Vector2(920, 150), Vector2(1640, 150), Vector2(1940, 150),
	Vector2(620, 1460), Vector2(920, 1460), Vector2(1640, 1460), Vector2(1940, 1460),
	Vector2(620, 650), Vector2(960, 650), Vector2(1580, 940), Vector2(1940, 940),
	Vector2(1550, 1210), Vector2(1560, 1170), Vector2(1100, 950), Vector2(1460, 640),
]

# Posisi pohon taman dekoratif di tepi/sudut rumput (jauh dari jalan setapak).
const TREE_SPOTS: Array[Vector2] = [
	Vector2(125, 320), Vector2(125, 1280),
	Vector2(2435, 320), Vector2(2435, 1280),
	Vector2(500, 125), Vector2(2060, 125),
	Vector2(500, 1485), Vector2(2060, 1485),
]


func _draw() -> void:
	_draw_connected_stone_paths()
	_draw_garden_beds()
	_draw_ornamental_ponds()
	_draw_lawn_hedges()
	_draw_perimeter_fence_and_gate()
	_draw_flowers_and_trees()


func _draw_connected_stone_paths() -> void:
	var border_col := Color(0.51, 0.44, 0.35, 1.0) # Tepian batu/tanah lembut
	var path_col := Color(0.73, 0.67, 0.56, 1.0)   # Batu pasir hangat (tidak menyilaukan)
	var paver_col := Color(0.67, 0.61, 0.50, 0.65) # Aksen batu pijakan

	# Semua segmen jalan tersambung utuh membentuk jaringan jalan taman istana.
	var segments: Array[Rect2] = [
		Rect2(210, 745, 2140, 110), # Jalan utama Timur-Barat
		Rect2(1225, 110, 110, 1340), # Jalan utama Utara-Selatan (dari gerbang utara ke selatan)
		Rect2(210, 210, 100, 1180),  # Jalan lingkar Barat
		Rect2(2250, 210, 100, 1180), # Jalan lingkar Timur
		Rect2(210, 210, 2140, 96),   # Jalan lingkar Utara
		Rect2(210, 1294, 2140, 96),  # Jalan lingkar Selatan
	]

	# 1. Gambar tepian luar semua segmen dulu agar sambungan mulus tanpa garis potong.
	for seg in segments:
		draw_rect(seg.grow(8.0), border_col, true)
	draw_circle(Vector2(1280, 800), 124.0, border_col)

	# 2. Gambar permukaan batu utama di atasnya.
	for seg in segments:
		draw_rect(seg, path_col, true)
	draw_circle(Vector2(1280, 800), 116.0, path_col)
	draw_arc(Vector2(1280, 800), 92.0, 0.0, TAU, 48, Color(0.62, 0.55, 0.44, 0.8), 3.0, true)

	# 3. Gambar batu pijakan halus sepanjang poros utama.
	for x in range(280, 2280, 72):
		draw_rect(Rect2(x, 772, 42, 24), paver_col, true)
		draw_rect(Rect2(x + 24, 806, 42, 24), paver_col, true)
	for y in range(160, 1400, 72):
		draw_rect(Rect2(1248, y, 26, 40), paver_col, true)
		draw_rect(Rect2(1284, y + 24, 26, 40), paver_col, true)

	# Jalur pendek penghubung dari jalan utama ke masing-masing 7 petak kebun.
	for pos in PLANT_BEDS:
		var path_dir_y: float = -1.0 if pos.y < 800.0 else 1.0
		var connector := Rect2(pos.x - 30, pos.y + (path_dir_y * 30.0) - 50.0, 60, 100)
		draw_rect(connector.grow(5.0), border_col, true)
		draw_rect(connector, path_col, true)


func _draw_garden_beds() -> void:
	var frame_outer := Color(0.45, 0.34, 0.24, 1.0) # Bingkai kayu/batu gelap
	var frame_inner := Color(0.60, 0.48, 0.35, 1.0) # Bingkai kayu hangat
	var soil_dark := Color(0.35, 0.26, 0.19, 1.0)   # Tanah kebun subur
	var soil_soft := Color(0.42, 0.31, 0.23, 1.0)

	for pos in PLANT_BEDS:
		var bed := Rect2(pos.x - 74, pos.y - 54, 148, 114)
		draw_rect(bed.grow(10.0), frame_outer, true)
		draw_rect(bed.grow(6.0), frame_inner, true)
		draw_rect(bed, soil_dark, true)
		draw_rect(bed.grow(-8.0), soil_soft, true)
		# Batu sudut bingkai kebun.
		for corner in [
			Vector2(bed.position.x - 6, bed.position.y - 6),
			Vector2(bed.end.x + 6, bed.position.y - 6),
			Vector2(bed.position.x - 6, bed.end.y + 6),
			Vector2(bed.end.x + 6, bed.end.y + 6),
		]:
			draw_circle(corner, 9.0, Color(0.68, 0.63, 0.55, 1.0))


func _draw_ornamental_ponds() -> void:
	var ponds: Array[Rect2] = [
		Rect2(650, 445, 240, 150),  # Kolam Hias Barat
		Rect2(1670, 1005, 240, 150), # Kolam Hias Timur
	]
	for p in ponds:
		# Tepian batu kolam yang lembut (bukan kotak biru polos)
		draw_rect(p.grow(14.0), Color(0.47, 0.45, 0.40, 1.0), true)
		draw_rect(p.grow(8.0), Color(0.64, 0.61, 0.55, 1.0), true)
		draw_rect(p, Color(0.20, 0.44, 0.50, 1.0), true)
		draw_rect(p.grow(-10.0), Color(0.26, 0.52, 0.58, 1.0), true)
		# Riak air & daun teratai
		var c: Vector2 = p.get_center()
		draw_arc(c + Vector2(-42, -16), 18.0, 0.2, 5.8, 20, Color(0.32, 0.56, 0.35, 1.0), 12.0, true)
		draw_arc(c + Vector2(48, 22), 16.0, 0.6, 6.0, 20, Color(0.32, 0.56, 0.35, 1.0), 10.0, true)
		draw_circle(c + Vector2(-42, -16), 5.0, Color(0.95, 0.78, 0.82, 1.0)) # Bunga teratai lembut
		draw_line(c + Vector2(-10, 18), c + Vector2(22, 18), Color(0.75, 0.90, 0.92, 0.45), 2.5)
		draw_line(c + Vector2(6, -24), c + Vector2(42, -24), Color(0.75, 0.90, 0.92, 0.45), 2.5)


func _draw_lawn_hedges() -> void:
	# Pagar semak hias di dalam petak rumput (tidak memotong jalan setapak!)
	var hedges: Array[Rect2] = [
		Rect2(600, 1040, 320, 48),  # Semak hias Selatan-Barat
		Rect2(1640, 512, 320, 48),  # Semak hias Utara-Timur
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

	# Tembok/pagar batu istana di 4 sisi peta.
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

	# Gerbang & pilar istana di sisi utara (terbuka lebar di jalur jalan utama).
	for px in [1155.0, 1405.0]:
		draw_rect(Rect2(px - 34, 14, 68, 92), wall_dark, true)
		draw_rect(Rect2(px - 26, 22, 52, 74), wall_top, true)
		draw_rect(Rect2(px - 20, 28, 40, 12), gold_trim, true)


func _draw_flowers_and_trees() -> void:
	# Rumpun bunga taman lembut (kuning, putih krem, merah muda pastel)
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

	# Pohon taman istana di tepi peta (kanopi berlapis lembut + bayangan)
	for tp in TREE_SPOTS:
		draw_circle(tp + Vector2(8, 22), 48.0, Color(0.0, 0.0, 0.0, 0.2))
		draw_circle(tp, 48.0, Color(0.18, 0.36, 0.20, 1.0))
		draw_circle(tp + Vector2(-12, -10), 34.0, Color(0.25, 0.47, 0.26, 1.0))
		draw_circle(tp + Vector2(14, -6), 30.0, Color(0.30, 0.53, 0.29, 1.0))
