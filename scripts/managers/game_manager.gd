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

# Data 3 Kepingan Koleksi Cerita (mengacu garis besar sinopsis di GDD Bagian 2.2 & 4.2).
# PENTING: Teks di bawah adalah ringkasan placeholder berbasis GDD; silakan Anggota 1
# melengkapi naskah cerita rakyat utuh dari sumber referensi resmi di GDD.
const STORY_PIECES: Array[Dictionary] = [
	{
		"id": 1,
		"title": "Bagian 1: Istana — Putri Kadita & Kutukan",
		"summary_placeholder": (
			"[Placeholder Ringkasan dari GDD — Lengkapi teks cerita rakyat utuh dari referensi resmi]\n\n"
			+ "Putri Kadita dikenal sebagai putri raja yang cantik, baik hati, dan dicintai rakyatnya. "
			+ "Akibat rasa iri dan fitnah di lingkungan istana, ia terkena kutukan penyakit kulit parah "
			+ "yang tidak dapat disembuhkan oleh para tabib istana, hingga akhirnya terpaksa meninggalkan istana.\n\n"
			+ "Sumber Referensi (GDD): Anggraeni (2023); Rantissi (2013); Indonesia Kaya."
		),
	},
	{
		"id": 2,
		"title": "Bagian 2: Hutan & Gua — Pengembaraan dan Bisikan",
		"summary_placeholder": (
			"[Placeholder Ringkasan dari GDD — Lengkapi teks cerita rakyat utuh dari referensi resmi]\n\n"
			+ "Setelah meninggalkan istana, Putri Kadita mengembara jauh menembus hutan lebat. "
			+ "Dalam perjalanannya, ia sempat bertapa di sebuah gua dan menerima bisikan (wangsit) "
			+ "yang mengarahkannya untuk pergi menuju Laut Selatan hingga ia menemukan aliran sungai.\n\n"
			+ "Sumber Referensi (GDD): Anggraeni (2023); Rantissi (2013); Indonesia Kaya."
		),
	},
	{
		"id": 3,
		"title": "Bagian 3: Laut Selatan — Kesembuhan & Legenda",
		"summary_placeholder": (
			"[Placeholder Ringkasan dari GDD — Lengkapi teks cerita rakyat utuh dari referensi resmi]\n\n"
			+ "Dengan menyusuri aliran sungai yang bermuara ke laut, Putri Kadita akhirnya tiba di Pantai Selatan. "
			+ "Ia menceburkan diri ke ombak hingga penyakit kulitnya sembuh, dan dalam legenda masyarakat "
			+ "ia kemudian dikenal sebagai Nyi Roro Kidul.\n\n"
			+ "Sumber Referensi (GDD): Anggraeni (2023); Rantissi (2013); Indonesia Kaya."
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
