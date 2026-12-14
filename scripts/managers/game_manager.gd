extends Node
## GameManager (Autoload)
## Mengelola progres 3 level, status Koleksi Cerita (0/3 - 3/3), pengaturan audio,
## dan perpindahan antar-scene dengan aman.

const LEVELS: Array[Dictionary] = [
	{
		"id": 1,
		"name": "Level 1: Taman Istana",
		"scene_path": "res://scenes/levels/level_1_taman_istana.tscn",
	},
	{
		"id": 2,
		"name": "Level 2: Labirin Tengah Hutan",
		"scene_path": "res://scenes/levels/level_2_labirin_hutan.tscn",
	},
	{
		"id": 3,
		"name": "Level 3: Sungai Menuju Laut",
		"scene_path": "res://scenes/levels/level_3_sungai_laut.tscn",
	},
]

# Data 3 Kepingan Koleksi Cerita Rakyat (Legenda Putri Kadita / Nyi Rara Kidul Versi Sunda)
# sesuai Naskah Koleksi Cerita resmi yang diberikan (utuh tanpa unsur mekanik game).
const STORY_PIECES: Array[Dictionary] = [
	{
		"id": 1,
		"title": "Bagian 1/3: Dewi Srengenge dan Hasutan Ibu Tiri",
		"summary_placeholder": (
			"1. Putri Kesayangan Raja Sunda:\n"
			+ "Dahulu kala di Kerajaan Pakuan Pajajaran, Raja Prabu Munding Wangi memiliki putri tunggal yang cantik dan baik hati bernama Putri Kadita, yang dijuluki Dewi Srengenge. Karena ingin memiliki putra penerus takhta, Raja menikah lagi dengan Dewi Mutiara hingga dikaruniai seorang putra.\n\n"
			+ "2. Permintaan yang Ditolak Raja:\n"
			+ "Dewi Mutiara mendesak agar Putri Kadita diusir dari istana, namun Prabu Munding Wangi menolak tegas dan tidak mau membiarkan siapa pun menyakiti putrinya.\n\n"
			+ "3. Utusan ke Tukang Tenung & Kutukan:\n"
			+ "Sebelum fajar, Dewi Mutiara diam-diam mengutus dayangnya menemui tukang tenung untuk mengirim guna-guna. Malam harinya, tubuh Putri Kadita dipenuhi kudis, luka, dan berbau tidak sedap. Para tabib istana gagal menyembuhkannya.\n\n"
			+ "4. Meninggalkan Istana Tanpa Dendam:\n"
			+ "Terdesak hasutan Dewi Mutiara, dengan hati berat Raja terpaksa mengasingkan Putri Kadita. Dengan hati hancur namun tanpa menyimpan dendam, Putri Kadita melangkah pergi meninggalkan Pakuan Pajajaran.\n\n"
			+ "Pesan Cerita: Keserakahan dan iri hati memicu perbuatan jahat, sedangkan hati yang tulus tidak membalas keburukan dengan dendam."
		),
	},
	{
		"id": 2,
		"title": "Bagian 2/3: Tujuh Hari Tujuh Malam ke Selatan",
		"summary_placeholder": (
			"1. Pengembaraan Menuju Selatan:\n"
			+ "Putri Kadita pergi mengembara tanpa arah ke wilayah selatan kerajaan, menembus hutan belantara dan mendaki perbukitan seorang diri.\n\n"
			+ "2. Tujuh Hari Tujuh Malam:\n"
			+ "Hampir tujuh hari tujuh malam ia berjalan menahan lelah, lapar, dan perih di sekujur tubuhnya, namun ia tidak pernah menyerah.\n\n"
			+ "3. Tiba di Tepi Samudra Selatan:\n"
			+ "Akhirnya, langkah panjang Putri Kadita sampai di tepi Samudra Selatan (kawasan Palabuhanratu). Angin laut berembus tenang menyambut kedatangannya.\n\n"
			+ "4. Air Jernih dan Suara Gaib:\n"
			+ "Saat memandang air Samudra Selatan yang jernih dan berkilau, terdengar suara gaib: \"Terjunlah ke dalam air Laut Selatan, Kadita. Di sanalah semua lukamu akan sembuh.\" Dengan penuh harap, Kadita mantap melangkah.\n\n"
			+ "Pesan Cerita: Ketabahan dan keberanian melangkah akan menuntun kita menemukan harapan baru."
		),
	},
	{
		"id": 3,
		"title": "Bagian 3/3: Lahirnya Nyi Rara Kidul",
		"summary_placeholder": (
			"1. Melompat ke Samudra Selatan & Mukjizat Kesembuhan:\n"
			+ "Tanpa ragu, Putri Kadita melompat ke dalam ombak Samudra Selatan. Begitu air laut membasuh tubuhnya, mukjizat pun terjadi! Semua kudis dan luka lenyap tanpa bekas, bahkan kecantikannya kembali bersinar lebih elok dari sebelumnya.\n\n"
			+ "2. Kesaktian Penguasa Lautan:\n"
			+ "Tidak hanya sembuh, Putri Kadita juga memperoleh kesaktian luar biasa untuk menguasai Samudra Selatan.\n\n"
			+ "3. Menetap di Laut Selatan:\n"
			+ "Merasa damai di tempat barunya, Putri Kadita memilih tidak kembali ke istana Pajajaran. Ia menetap dan membangun kerajaan di Laut Selatan.\n\n"
			+ "4. Legenda Nyi Rara Kidul:\n"
			+ "Sejak saat itu, kisah Putri Kadita hidup turun-temurun dalam cerita rakyat Sunda dan Jawa sebagai Nyi Rara Kidul (atau Nyi Roro Kidul), Sang Ratu Penguasa Pantai Selatan.\n\n"
			+ "Pesan Cerita: Dari ujian terberat sekalipun, seseorang yang tetap sabar dan teguh dapat bangkit menjadi pribadi yang kuat dan dihormati."
		),
	},
]

const SAVE_FILE_PATH: String = "user://sagara_kidul_save.cfg"
const SAVE_VERSION: int = 2

var current_level_id: int = 0
var has_seen_intro: bool = false

# Progres level & cerita (Level 1 terbuka dari awal sesuai GDD Storyboard Panel 3).
var unlocked_levels: Dictionary = {1: true, 2: false, 3: false}
var level_best_scores: Dictionary = {1: 0, 2: 0, 3: 0}
var level_best_stars: Dictionary = {1: 0, 2: 0, 3: 0}
var unlocked_stories: Dictionary = {1: false, 2: false, 3: false}

# Pengaturan volume audio (0.0 sampai 1.0) untuk menu Pengaturan Audio.
var bgm_volume: float = 0.8
var sfx_volume: float = 0.8


func _ready() -> void:
	load_progress()
	print("[GameManager] Versi Beta Sagara Kidul siap digunakan.")


func get_level_names() -> PackedStringArray:
	var names := PackedStringArray()
	for level_data in LEVELS:
		names.append(level_data["name"])
	return names


func get_level_scene_path(level_id: int) -> String:
	for level_data in LEVELS:
		if level_data["id"] == level_id:
			return level_data["scene_path"]
	return ""


## Menyimpan hasil selesai level, membuka Kepingan Cerita, dan membuka level berikutnya.
func complete_level(level_id: int, final_score: int, stars: int) -> void:
	if final_score > level_best_scores.get(level_id, 0):
		level_best_scores[level_id] = final_score
	if stars > level_best_stars.get(level_id, 0):
		level_best_stars[level_id] = stars

	unlocked_stories[level_id] = true

	if level_id < 3:
		unlocked_levels[level_id + 1] = true

	save_progress()


## Menyimpan progres level, bintang, Koleksi Cerita, dan volume audio ke komputer.
func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "save_version", SAVE_VERSION)
	config.set_value("progress", "has_seen_intro", has_seen_intro)
	for level_id in [1, 2, 3]:
		config.set_value("levels", "unlocked_%d" % level_id, unlocked_levels.get(level_id, level_id == 1))
		config.set_value("levels", "score_%d" % level_id, level_best_scores.get(level_id, 0))
		config.set_value("levels", "stars_%d" % level_id, level_best_stars.get(level_id, 0))
		config.set_value("stories", "unlocked_%d" % level_id, unlocked_stories.get(level_id, false))
	config.set_value("audio", "bgm_volume", bgm_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.save(SAVE_FILE_PATH)


## Memuat progres tersimpan saat game dibuka kembali.
func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_FILE_PATH) != OK:
		return

	# Jika file save berasal dari versi prototype lama, reset otomatis agar mulai bersih dari Level 1.
	if config.get_value("meta", "save_version", 1) < SAVE_VERSION:
		reset_progress()
		return

	has_seen_intro = config.get_value("progress", "has_seen_intro", false)
	for level_id in [1, 2, 3]:
		unlocked_levels[level_id] = config.get_value("levels", "unlocked_%d" % level_id, level_id == 1)
		level_best_scores[level_id] = config.get_value("levels", "score_%d" % level_id, 0)
		level_best_stars[level_id] = config.get_value("levels", "stars_%d" % level_id, 0)
		unlocked_stories[level_id] = config.get_value("stories", "unlocked_%d" % level_id, false)
	bgm_volume = config.get_value("audio", "bgm_volume", 0.8)
	sfx_volume = config.get_value("audio", "sfx_volume", 0.8)


## Menghapus seluruh progres level, bintang, dan Koleksi Cerita agar mulai dari awal.
func reset_progress() -> void:
	has_seen_intro = false
	unlocked_levels = {1: true, 2: false, 3: false}
	level_best_scores = {1: 0, 2: 0, 3: 0}
	level_best_stars = {1: 0, 2: 0, 3: 0}
	unlocked_stories = {1: false, 2: false, 3: false}
	save_progress()


func is_level_unlocked(level_id: int) -> bool:
	return unlocked_levels.get(level_id, false)


func is_story_unlocked(story_id: int) -> bool:
	return unlocked_stories.get(story_id, false)


func get_unlocked_story_count() -> int:
	var count: int = 0
	for story_id in unlocked_stories.keys():
		if unlocked_stories[story_id]:
			count += 1
	return count


## Berpindah scene dengan aman (mengecek dulu apakah file scene tersedia).
func go_to_scene(scene_path: String) -> bool:
	get_tree().paused = false
	if not ResourceLoader.exists(scene_path):
		push_warning("[GameManager] Scene belum tersedia: " + scene_path)
		return false

	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("[GameManager] Gagal membuka scene: " + scene_path)
		return false

	return true


## Data Motion Komik Pengantar Awal Level 1 (1 Panel sebelum masuk peta taman).
func get_level1_intro_comic() -> Array[Dictionary]:
	# Arahan visual untuk ilustrator (comic_lv1_intro.png):
	# Putri Kadita melangkah dari serambi istana menuju taman hijau penuh tanaman (slow pan kiri -> kanan).
	return [
		{
			"title": "Pengantar Awal — Menuju Taman Istana",
			"text": "\"Para tabib tak mampu menyembuhkan penyakitnya. Kadita pun menuju taman istana untuk mencari herbal tradisional pereda sakit kulit.\"",
			"motion": "slow_pan_lr",
			"bg_top": Color(0.24, 0.45, 0.34, 1),
			"bg_bottom": Color(0.14, 0.28, 0.19, 1),
			"image_path": "res://assets/ui/comic_lv1_intro.png",
			"fallback_image": "res://assets/characters/kadita_normal_kanan.png",
			"bgm_path": "res://assets/audio/bgm_taman.ogg",
			"sfx": "click",
		}
	]


## Data Motion Komik 6 Panel untuk Achievement Kepingan Cerita 1/3 (bisa diputar ulang di Koleksi Cerita).
func get_story_comic_panels(story_id: int) -> Array[Dictionary]:
	if story_id == 1:
		return [
			{
				# Arahan visual (comic_c1_p1.png): Istana Pakuan Pajajaran; Prabu Munding Wangi, Putri Kadita, Dewi Mutiara menggendong bayi.
				"title": "Panel 1 — Putri Kesayangan Raja Sunda",
				"text": "Dahulu kala di Kerajaan Pakuan Pajajaran, Raja Prabu Munding Wangi memiliki putri tunggal yang cantik dan baik hati bernama Putri Kadita, yang dijuluki Dewi Srengenge. Karena ingin memiliki putra penerus takhta, Raja menikah lagi dengan Dewi Mutiara hingga dikaruniai seorang putra.",
				"motion": "slow_zoom_in",
				"bg_top": Color(0.24, 0.38, 0.34, 1),
				"bg_bottom": Color(0.12, 0.22, 0.22, 1),
				"image_path": "res://assets/ui/comic_c1_p1.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
				"bgm_path": "res://assets/audio/bgm_cerita.ogg",
			},
			{
				# Arahan visual (comic_c1_p2.png): Ruang tahta; Dewi Mutiara menunjuk pintu, Prabu Munding Wangi marah menolak.
				"title": "Panel 2 — Permintaan yang Ditolak Raja",
				"text": "Dewi Mutiara: \"Baginda, usir Putri Kadita dari istana agar kelak putra kita menjadi satu-satunya pewaris takhta!\"\n\nPrabu Munding Wangi: \"Tidak! Aku tidak akan pernah membiarkan siapa pun menyakiti putriku!\"",
				"motion": "slide_and_shake",
				"bg_top": Color(0.36, 0.2, 0.16, 1),
				"bg_bottom": Color(0.18, 0.1, 0.1, 1),
				"image_path": "res://assets/ui/comic_c1_p2.png",
				"fallback_image": "res://assets/characters/Kadita_normal_kiri.png",
				"sfx": "wrong",
			},
			{
				# Arahan visual (comic_c1_p3.png): Fajar gelap; Dewi Mutiara berbisik pada dayang menuju gubuk tukang tenung.
				"title": "Panel 3 — Utusan ke Tukang Tenung",
				"text": "Karena permintaannya ditolak, keesokan paginya sebelum matahari terbit, Dewi Mutiara diam-diam mengutus dayangnya memanggil tukang tenung untuk mengirim guna-guna kepada Putri Kadita.",
				"motion": "cross_fade_purple",
				"bg_top": Color(0.18, 0.13, 0.3, 1),
				"bg_bottom": Color(0.08, 0.06, 0.14, 1),
				"image_path": "res://assets/ui/comic_c1_p3.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			},
			{
				# Arahan visual (comic_c1_p4.png): Kamar istana; Putri Kadita menangis melihat luka kulitnya, para tabib menggeleng.
				"title": "Panel 4 — Kutukan Penyakit Kulit",
				"text": "Malam harinya, tubuh Putri Kadita gatal luar biasa, dipenuhi kudis, luka, dan berbau tidak sedap. Raja memanggil banyak tabib, tetapi semuanya gagal. Raja sadar, penyakit itu berasal dari guna-guna.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.2, 0.24, 0.32, 1),
				"bg_bottom": Color(0.1, 0.12, 0.18, 1),
				"image_path": "res://assets/ui/comic_c1_p4.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			},
			{
				# Arahan visual (comic_c1_p5.png): Dewi Mutiara menghasut di samping Prabu Munding Wangi yang menunduk sedih.
				"title": "Panel 5 — Hasutan Pengusiran",
				"text": "Dewi Mutiara: \"Tabib saja tak sanggup menyembuhkannya, Baginda. Jika dibiarkan, penyakitnya akan membawa aib dan kesialan bagi kerajaan!\"\n\nTerdesak oleh hasutan Dewi Mutiara, dengan hati yang sangat berat Prabu Munding Wangi akhirnya terpaksa mengasingkan Putri Kadita dari istana.",
				"motion": "vignette_zoom",
				"bg_top": Color(0.26, 0.16, 0.2, 1),
				"bg_bottom": Color(0.11, 0.08, 0.12, 1),
				"image_path": "res://assets/ui/comic_c1_p5.png",
				"fallback_image": "res://assets/characters/Kadita_normal_kiri.png",
			},
			{
				# Arahan visual (comic_c1_p6.png): Putri Kadita melangkah keluar gerbang istana saat senja, menoleh sekali ke belakang.
				"title": "Panel 6 — Meninggalkan Istana Tanpa Dendam",
				"text": "Dengan hati hancur namun tanpa menyimpan dendam kepada ayah maupun ibu tirinya, Putri Kadita melangkah pergi meninggalkan Pakuan Pajajaran.\n\nPesan Cerita: \"Keserakahan dan iri hati memicu perbuatan jahat, sedangkan hati yang tulus tidak membalas keburukan dengan dendam.\"",
				"motion": "shrink_fade",
				"bg_top": Color(0.42, 0.24, 0.16, 1),
				"bg_bottom": Color(0.14, 0.09, 0.1, 1),
				"image_path": "res://assets/ui/comic_c1_p6.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			},
		]
	return []
