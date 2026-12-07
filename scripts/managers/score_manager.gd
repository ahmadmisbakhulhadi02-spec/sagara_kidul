extends Node
## ScoreManager (Autoload)
## Satu algoritma skor & bintang tunggal untuk semua 3 level sesuai GDD Sagara Kidul (Bagian 4.3):
## - Titik benar: +25 (maks 4 titik = 100, sekali klaim per titik)
## - Salah pilih / jalan buntu: -15
## - Kena rintangan: -10 (cooldown diatur oleh objek rintangan)
## - Skor akhir = max(0, total_poin - total_penalti)
## - Bintang: 90-100 (3★), 60-89 (2★), 0-59 (1★)

signal score_changed(current_score: int, claimed_count: int)

const MAX_CORRECT_POINTS: int = 4
const POINT_CORRECT: int = 25
const PENALTY_WRONG_CHOICE: int = 15
const PENALTY_HAZARD: int = 10

var total_points: int = 0
var total_penalty: int = 0
var claimed_point_ids: Array[String] = []


## Mengatur ulang skor setiap kali pemain memulai atau mengulangi level.
func reset_level_score() -> void:
	total_points = 0
	total_penalty = 0
	claimed_point_ids.clear()
	score_changed.emit(0, 0)


## Menambah +25 untuk 1 dari 4 titik benar (hanya bisa diklaim sekali per ID).
func add_correct_point(point_id: String) -> bool:
	if point_id in claimed_point_ids or claimed_point_ids.size() >= MAX_CORRECT_POINTS:
		return false

	claimed_point_ids.append(point_id)
	total_points += POINT_CORRECT
	score_changed.emit(get_final_score(), claimed_point_ids.size())
	return true


## Mengurangi -15 saat salah memilih tanaman pengecoh atau masuk jalan buntu.
func add_wrong_choice_penalty() -> void:
	total_penalty += PENALTY_WRONG_CHOICE
	score_changed.emit(get_final_score(), claimed_point_ids.size())


## Mengurangi -10 saat menyentuh rintangan (semak berduri / tanaman liar berbahaya).
func add_hazard_penalty() -> void:
	total_penalty += PENALTY_HAZARD
	score_changed.emit(get_final_score(), claimed_point_ids.size())


## Menghitung skor akhir dengan batas bawah 0.
func get_final_score() -> int:
	return maxi(0, total_points - total_penalty)


## Jumlah titik benar yang sudah dicapai (0 sampai 4).
func get_claimed_count() -> int:
	return claimed_point_ids.size()


## Konversi skor akhir ke jumlah bintang (1 sampai 3) sesuai GDD.
func get_stars() -> int:
	var final_score: int = get_final_score()
	if final_score >= 90:
		return 3
	elif final_score >= 60:
		return 2
	return 1


## Mengubah angka bintang menjadi teks simbol bintang untuk UI.
func get_stars_text(stars: int = -1) -> String:
	var value: int = stars if stars >= 0 else get_stars()
	match value:
		3:
			return "★★★ (3 Bintang)"
		2:
			return "★★☆ (2 Bintang)"
		_:
			return "★☆☆ (1 Bintang)"
