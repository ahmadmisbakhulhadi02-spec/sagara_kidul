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

# Data Prolog (Intro Pembuka) — selalu terbuka di Koleksi Cerita agar dapat diputar ulang kapan saja.
const PROLOG_STORY: Dictionary = {
	"id": 0,
	"title": "Prolog: Kisah Awal Putri Kadita",
	"summary_placeholder": (
		"Dahulu kala di Kerajaan Pakuan Pajajaran, hiduplah Putri Kadita yang cantik, ramah, dan sangat dicintai oleh Prabu Munding Wangi serta seluruh rakyatnya.\n\n"
		+ "Namun kebahagiaan itu tiba-tiba berubah. Akibat guna-guna, sekujur kulit Putri Kadita dipenuhi luka yang tidak mampu disembuhkan oleh para tabib istana.\n\n"
		+ "Tanpa menyimpan dendam, Putri Kadita memulai perjalanan panjang untuk mencari cara meringankan sakitnya—hingga akhirnya menemukan petunjuk menuju Laut Selatan."
	),
}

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
var story_return_scene: String = "res://scenes/ui/level_select.tscn"
var coming_from_splash: bool = false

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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		toggle_fullscreen()


func is_fullscreen() -> bool:
	var mode: int = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func toggle_fullscreen() -> void:
	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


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


## Data Motion Komik Opening Cutscene (2 Panel Pembuka saat klik "Main" pertama kali & Prolog Koleksi Cerita).
func get_opening_intro_comic() -> Array[Dictionary]:
	return [
		{
			"title": "Panel 1 — Putri Kesayangan Kerajaan Sunda",
			"text": "\"Dahulu kala di Kerajaan Pakuan Pajajaran, hiduplah Putri Kadita yang cantik, ramah, dan sangat dicintai oleh Prabu Munding Wangi serta seluruh rakyatnya.\"",
			"motion": "slow_zoom_in",
			"bg_top": Color(0.22, 0.42, 0.36, 1),
			"bg_bottom": Color(0.10, 0.22, 0.20, 1),
			"image_path": "res://assets/comics/comic_c1_pendopo.png",
			"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
		},
		{
			"title": "Panel 2 — Datangnya Kutukan Penyakit Kulit",
			"text": "\"Namun kebahagiaan itu sirna. Akibat guna-guna, kulit Putri Kadita dipenuhi luka yang tak mampu disembuhkan para tabib. Ia pun memulai perjalanan mencari obat hingga menemukan petunjuk menuju Laut Selatan.\"",
			"motion": "cross_fade_purple",
			"bg_top": Color(0.24, 0.16, 0.34, 1),
			"bg_bottom": Color(0.10, 0.08, 0.18, 1),
			"image_path": "res://assets/comics/comic_c1_bisik_kutukan.png",
			"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			"sfx": "wrong",
		},
	]


## Data Motion Komik Pengantar Awal Level 1 (1 Panel sebelum masuk peta taman).
func get_level1_intro_comic() -> Array[Dictionary]:
	return [
		{
			"title": "Pengantar Awal — Menuju Taman Istana",
			"text": "\"Para tabib tak mampu menyembuhkan penyakitnya. Kadita pun menuju taman istana untuk mencari herbal tradisional pereda sakit kulit.\"",
			"motion": "slow_pan_lr",
			"bg_top": Color(0.24, 0.45, 0.34, 1),
			"bg_bottom": Color(0.14, 0.28, 0.19, 1),
			"image_path": "res://assets/comics/comic_lv1_intro.png",
			"fallback_image": "res://assets/characters/kadita_normal_kanan.png",
			"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			"sfx": "click",
		}
	]


## Data Motion Komik Pengantar Awal Level 2 (1 Panel sebelum masuk labirin hutan).
func get_level2_intro_comic() -> Array[Dictionary]:
	return [
		{
			"title": "Pengantar Awal — Memasuki Hutan Lebat",
			"text": "\"Terpaksa meninggalkan istana, Kadita berjalan jauh hingga tersesat di tengah hutan lebat yang penuh persimpangan.\"",
			"motion": "slow_zoom_out",
			"bg_top": Color(0.11, 0.25, 0.17, 1),
			"bg_bottom": Color(0.06, 0.14, 0.10, 1),
			"image_path": "res://assets/comics/comic_lv2_intro.png",
			"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			"sfx": "click",
		}
	]


## Data Motion Komik Pengantar Awal Level 3 (1 Panel sebelum menyusuri sungai).
func get_level3_intro_comic() -> Array[Dictionary]:
	return [
		{
			"title": "Pengantar Awal — Menyusuri Sungai Menuju Laut",
			"text": "\"Keluar dari hutan, Kadita menemukan aliran sungai. Mengingat sungai selalu bermuara ke laut, ia mulai menyusurinya menuju Laut Selatan.\"",
			"motion": "slow_pan_lr",
			"bg_top": Color(0.14, 0.36, 0.42, 1),
			"bg_bottom": Color(0.08, 0.22, 0.28, 1),
			"image_path": "res://assets/comics/comic_lv3_intro.png",
			"fallback_image": "res://assets/characters/kadita_normal_kanan.png",
			"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			"sfx": "click",
		}
	]


## Data Motion Komik Akhir Level 3 (2 Panel Kesembuhan Kadita — Set A transisi before -> after).
func get_level3_ending_comic() -> Array[Dictionary]:
	return [
		{
			"title": "Tiba di Pantai Selatan",
			"text": "\"Akhirnya Kadita tiba di Pantai Selatan. Ia menceburkan diri ke ombak laut yang sejuk sesuai bisikan yang ia dengar.\"",
			"motion": "slow_zoom_in",
			"bg_top": Color(0.16, 0.48, 0.62, 1),
			"bg_bottom": Color(0.09, 0.28, 0.42, 1),
			"image_path": "res://assets/comics/comic_lv3_end_01.png",
			"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
		},
		{
			"title": "Kesembuhan di Ombak Laut Selatan",
			"text": "\"Seketika, seluruh luka di kulitnya menghilang. Putri Kadita kembali pulih di tepi Laut Selatan.\"",
			"motion": "radiant_glow",
			"bg_top": Color(0.32, 0.56, 0.64, 1),
			"bg_bottom": Color(0.14, 0.36, 0.46, 1),
			"image_path": "res://assets/comics/comic_lv3_end_02.png",
			"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			"sfx": "magic_heal",
		},
	]


## Data Motion Komik Achievement Kepingan Cerita (bisa diputar ulang di Koleksi Cerita).
func get_story_comic_panels(story_id: int) -> Array[Dictionary]:
	if story_id == 0:
		return get_opening_intro_comic()
	elif story_id == 1:
		return [
			{
				"title": "Panel 1 — Putri Kesayangan Raja Sunda",
				"text": "Dahulu kala di Kerajaan Pakuan Pajajaran, Raja Prabu Munding Wangi memiliki putri tunggal yang cantik dan baik hati bernama Putri Kadita, yang dijuluki Dewi Srengenge. Karena ingin memiliki putra penerus takhta, Raja menikah lagi dengan Dewi Mutiara hingga dikaruniai seorang putra.",
				"motion": "slow_zoom_in",
				"bg_top": Color(0.24, 0.38, 0.34, 1),
				"bg_bottom": Color(0.12, 0.22, 0.22, 1),
				"image_path": "res://assets/comics/comic_c1_pendopo.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
				"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			},
			{
				"title": "Panel 2 — Permintaan yang Ditolak Raja",
				"text": "Dewi Mutiara: \"Baginda, usir Putri Kadita dari istana agar kelak putra kita menjadi satu-satunya pewaris takhta!\"\n\nPrabu Munding Wangi: \"Tidak! Aku tidak akan pernah membiarkan siapa pun menyakiti putriku!\"",
				"motion": "slide_and_shake",
				"bg_top": Color(0.36, 0.2, 0.16, 1),
				"bg_bottom": Color(0.18, 0.1, 0.1, 1),
				"image_path": "res://assets/comics/comic_c1_pendopo.png",
				"fallback_image": "res://assets/characters/Kadita_normal_kiri.png",
				"sfx": "wrong",
			},
			{
				"title": "Panel 3 — Utusan ke Tukang Tenung",
				"text": "Karena permintaannya ditolak, keesokan paginya sebelum matahari terbit, Dewi Mutiara diam-diam mengutus dayangnya memanggil tukang tenung untuk mengirim guna-guna kepada Putri Kadita.",
				"motion": "cross_fade_purple",
				"bg_top": Color(0.18, 0.13, 0.3, 1),
				"bg_bottom": Color(0.08, 0.06, 0.14, 1),
				"image_path": "res://assets/comics/comic_c1_bisik_kutukan.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			},
			{
				"title": "Panel 4 — Kutukan Penyakit Kulit",
				"text": "Malam harinya, tubuh Putri Kadita gatal luar biasa, dipenuhi kudis, luka, dan berbau tidak sedap. Raja memanggil banyak tabib, tetapi semuanya gagal. Raja sadar, penyakit itu berasal dari guna-guna.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.2, 0.24, 0.32, 1),
				"bg_bottom": Color(0.1, 0.12, 0.18, 1),
				"image_path": "res://assets/comics/comic_c1_bisik_kutukan.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			},
			{
				"title": "Panel 5 — Hasutan Pengusiran",
				"text": "Dewi Mutiara: \"Tabib saja tak sanggup menyembuhkannya, Baginda. Jika dibiarkan, penyakitnya akan membawa aib dan kesialan bagi kerajaan!\"\n\nTerdesak oleh hasutan Dewi Mutiara, dengan hati yang sangat berat Prabu Munding Wangi akhirnya terpaksa mengasingkan Putri Kadita dari istana.",
				"motion": "vignette_zoom",
				"bg_top": Color(0.26, 0.16, 0.2, 1),
				"bg_bottom": Color(0.11, 0.08, 0.12, 1),
				"image_path": "res://assets/comics/comic_c1_bisik_kutukan.png",
				"fallback_image": "res://assets/characters/Kadita_normal_kiri.png",
			},
			{
				"title": "Panel 6 — Meninggalkan Istana Tanpa Dendam",
				"text": "Dengan hati hancur namun tanpa menyimpan dendam kepada ayah maupun ibu tirinya, Putri Kadita melangkah pergi meninggalkan Pakuan Pajajaran.\n\nPesan Cerita: \"Keserakahan dan iri hati memicu perbuatan jahat, sedangkan hati yang tulus tidak membalas keburukan dengan dendam.\"",
				"motion": "shrink_fade",
				"bg_top": Color(0.42, 0.24, 0.16, 1),
				"bg_bottom": Color(0.14, 0.09, 0.1, 1),
				"image_path": "res://assets/comics/comic_c1_keluar_gerbang.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			},
		]
	elif story_id == 2:
		return [
			{
				"title": "Panel 1 — Pengembaraan Menuju Selatan",
				"text": "Putri Kadita pergi mengembara tanpa arah ke wilayah selatan kerajaan, menembus hutan belantara dan mendaki perbukitan seorang diri.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.14, 0.30, 0.20, 1),
				"bg_bottom": Color(0.08, 0.17, 0.12, 1),
				"image_path": "res://assets/comics/comic_c2_hutan.png",
				"fallback_image": "res://assets/characters/kadita_normal_kanan.png",
				"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			},
			{
				"title": "Panel 2 — Tujuh Hari Tujuh Malam",
				"text": "Hampir tujuh hari tujuh malam ia berjalan menahan lelah, lapar, dan perih di sekujur tubuhnya, namun ia tidak pernah menyerah.",
				"motion": "vignette_zoom",
				"bg_top": Color(0.36, 0.24, 0.18, 1),
				"bg_bottom": Color(0.10, 0.14, 0.26, 1),
				"image_path": "res://assets/comics/comic_c2_tapa_gua.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			},
			{
				"title": "Panel 3 — Tiba di Tepi Samudra Selatan",
				"text": "Akhirnya, langkah panjang Putri Kadita sampai di tepi Samudra Selatan. Angin laut berembus tenang menyambut kedatangannya.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.18, 0.44, 0.56, 1),
				"bg_bottom": Color(0.09, 0.26, 0.36, 1),
				"image_path": "res://assets/comics/comic_c2_sungai.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
			},
			{
				"title": "Panel 4 — Air Jernih dan Suara Gaib",
				"text": "Suara Gaib: \"Terjunlah ke dalam air Laut Selatan, Kadita. Di sanalah semua lukamu akan sembuh.\"",
				"motion": "slow_zoom_in",
				"bg_top": Color(0.16, 0.50, 0.58, 1),
				"bg_bottom": Color(0.07, 0.24, 0.34, 1),
				"image_path": "res://assets/comics/comic_c3_muara.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
				"sfx": "cave_whisper",
			},
			{
				"title": "Panel 5 — Keberanian Menyambut Harapan",
				"text": "Putri Kadita: \"Aku percaya... inilah jalan kesembuhanku.\"\n\nPesan Cerita: \"Ketabahan dan keberanian melangkah akan menuntun kita menemukan harapan baru.\"",
				"motion": "slow_zoom_out",
				"bg_top": Color(0.22, 0.42, 0.52, 1),
				"bg_bottom": Color(0.07, 0.19, 0.29, 1),
				"image_path": "res://assets/comics/comic_c3_pantai_ombak.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			},
		]
	elif story_id == 3:
		return [
			{
				"title": "Panel 1 — Melompat ke Samudra Selatan",
				"text": "Tanpa ragu, Putri Kadita melompat ke dalam ombak Samudra Selatan dan membiarkan air laut membasuh seluruh tubuhnya.",
				"motion": "slow_zoom_in",
				"bg_top": Color(0.14, 0.46, 0.62, 1),
				"bg_bottom": Color(0.06, 0.24, 0.38, 1),
				"image_path": "res://assets/comics/comic_c3_pantai_ombak.png",
				"fallback_image": "res://assets/characters/Kadita_normal_belakang.png",
				"bgm_path": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
			},
			{
				"title": "Panel 2 — Mukjizat Kesembuhan",
				"text": "Mukjizat pun terjadi! Begitu air Samudra Selatan menyentuh kulitnya, semua luka lenyap tanpa bekas, bahkan kecantikannya kembali bersinar lebih elok dari sebelumnya.",
				"motion": "radiant_glow",
				"bg_top": Color(0.36, 0.58, 0.62, 1),
				"bg_bottom": Color(0.14, 0.34, 0.44, 1),
				"image_path": "res://assets/comics/comic_c3_kesembuhan.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
				"sfx": "magic_heal",
			},
			{
				"title": "Panel 3 — Kesaktian Penguasa Lautan",
				"text": "Tidak hanya sembuh, Putri Kadita juga memperoleh kesaktian luar biasa untuk menguasai Samudra Selatan.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.10, 0.42, 0.46, 1),
				"bg_bottom": Color(0.05, 0.22, 0.28, 1),
				"image_path": "res://assets/comics/comic_c3_pulih_bintang.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
			},
			{
				"title": "Panel 4 — Menetap di Laut Selatan",
				"text": "Merasa damai di tempat barunya, Putri Kadita memilih tidak kembali ke istana Pajajaran. Ia menetap dan membangun kerajaan di Laut Selatan.",
				"motion": "slow_pan_lr",
				"bg_top": Color(0.12, 0.34, 0.46, 1),
				"bg_bottom": Color(0.05, 0.16, 0.26, 1),
				"image_path": "res://assets/comics/comic_c3_legenda.png",
				"fallback_image": "res://assets/characters/kadita_normal_kanan.png",
			},
			{
				"title": "Panel 5 — Legenda Nyi Rara Kidul",
				"text": "Sejak saat itu, kisah Putri Kadita hidup turun-temurun dalam cerita rakyat Sunda dan Jawa sebagai Nyi Rara Kidul (atau Nyi Roro Kidul), Sang Ratu Penguasa Pantai Selatan.\n\nPesan Cerita: \"Dari ujian terberat sekalipun, seseorang yang tetap sabar dan teguh dapat bangkit menjadi pribadi yang kuat dan dihormati.\"",
				"motion": "slow_zoom_out",
				"bg_top": Color(0.46, 0.30, 0.20, 1),
				"bg_bottom": Color(0.10, 0.22, 0.34, 1),
				"image_path": "res://assets/comics/comic_c3_legenda.png",
				"fallback_image": "res://assets/characters/Kadita_normal_depan.png",
				"sfx": "achievement",
			},
		]
	return []
