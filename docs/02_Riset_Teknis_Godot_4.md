# Riset Teknis Godot 4.7.2 & Arsitektur Project — Sagara Kidul

Dokumen ini merupakan luaran teknis **Minggu 1 (Anggota 2 — Game Programmer & Developer)** sebagai dasar implementasi di Minggu 2–5 dan bahan **Bab III (Perancangan dan Implementasi)** laporan akhir.

---

## 1. Spesifikasi Engine & Pengaturan Dasar

| Komponen | Pengaturan | Alasan Pemilihan |
| :--- | :--- | :--- |
| **Game Engine** | Godot Engine `4.7.2` | Ringan, gratis (*open-source*), sangat cocok untuk game 2D *top-down*. |
| **Bahasa Pemrograman** | GDScript | Sintaks sederhana mirip Python, mudah dipelajari pemula, dan terintegrasi penuh dengan node Godot. |
| **Renderer** | `GL Compatibility` | Kompatibel dengan berbagai laptop/PC termasuk perangkat tanpa GPU khusus. |
| **Resolusi Layar** | `1280 x 720` (HD 16:9) | Standar nyaman untuk PC/Desktop dan teks edukasi terbaca jelas oleh anak usia 7–12 tahun. |
| **Stretch Mode** | `canvas_items` + Aspect `keep` | Tampilan 2D dan tombol UI ikut membesar rapi tanpa terpotong atau gepeng di berbagai ukuran monitor. |
| **Scene Awal (`Main Scene`)** | `res://scenes/main/main.tscn` | Titik masuk project yang terhubung dengan `GameManager`. |

---

## 2. Pemetaan Konsep GDD ke Komponen (Node) Godot

Agar mudah dipahami pemula, berikut jenis node Godot yang akan dipakai pada tahap-tahap berikutnya:

| Fitur di GDD | Node Godot Utama | Penjelasan Sederhana |
| :--- | :--- | :--- |
| **Karakter Putri Kadita** | `CharacterBody2D` + `Sprite2D` + `CollisionShape2D` | Mengatur gerak 4/8 arah (`WASD`/Panah) dan tabrakan dengan dinding/pagar agar tidak menembus tembok. |
| **Peta 3 Level** (Taman, Hutan, Sungai) | `TileMapLayer` | Menyusun ubin tanah, jalan batu, air sungai, pepohonan, dan dinding labirin secara rapi. |
| **Objek Interaksi** (Tanaman, Gua, Persimpangan) | `Area2D` + `CollisionShape2D` | Mendeteksi ketika Putri Kadita mendekat atau mengklik objek untuk memunculkan Kartu Info / pilihan jalur. |
| **Rintangan** (Semak Berduri, Daun Jelatang, dll.) | `Area2D` + `Timer` | Mengurangi skor `-10` saat tersentuh dan memakai `Timer` 1–2 detik (*cooldown*) agar skor tidak langsung habis. |
| **Antarmuka (HUD, Menu, Kartu Info, Koleksi Cerita)** | `CanvasLayer` + `Control` (`PanelContainer`, `Label`, `Button`, `TextureRect`) | Menampilkan teks, skor, kompas, dan tombol yang selalu menempel rapi di layar. |
| **Audio (BGM & SFX)** | `AudioStreamPlayer` | Memutar musik latar santai dan efek suara benar/salah/achievement. |

---

## 3. Rancangan Pengelola Global (`Autoload`)

Godot memiliki fitur **Autoload**, yaitu script yang selalu aktif meskipun pemain berpindah dari Menu ke Level 1, 2, atau 3.

1. **`GameManager`** (`res://scripts/managers/game_manager.gd`) — *Sudah dibuat pada Minggu 1.*
   - Menyimpan daftar 3 level (`Taman Istana`, `Labirin Tengah Hutan`, `Sungai Menuju Laut`).
   - Mengatur perpindahan scene secara aman (`go_to_scene()`).
   - Nantinya menyimpan status level terbuka dan status 3 Kepingan Koleksi Cerita.
2. **`ScoreManager`** (`res://scripts/managers/score_manager.gd`) — *Akan dibuat pada Minggu 2–3.*
   - Menerapkan 1 algoritma skor tunggal sesuai GDD:
     - Titik benar: `+25` (4 titik benar, maks `100`, sekali klaim).
     - Salah pilih / jalan buntu: `-15`.
     - Kena rintangan: `-10` (*cooldown* 1–2 detik).
     - Rumus akhir: `max(0, total_poin - total_penalti)`.
     - Konversi bintang: `90–100` (3★), `60–89` (2★), `0–59` (1★).

---

## 4. Rencana Kontrol PC/Desktop (Input Map — Minggu 2)

Sesuai Bagian 5 GDD, aksi input berikut akan didaftarkan di **Project Settings → Input Map** pada tahap pembuatan karakter:

- `move_up`: `W` / Panah Atas (`↑`)
- `move_down`: `S` / Panah Bawah (`↓`)
- `move_left`: `A` / Panah Kiri (`←`)
- `move_right`: `D` / Panah Kanan (`→`)
- `interact`: `E` / `Spasi` / Klik Kiri Mouse
- `toggle_hint`: `H` / `Tab`
- `pause_game`: `Esc`

---

## 5. Rencana Pengembangan Bertahap

- **Minggu 1 (Selesai):** Struktur folder, pengaturan Godot 4.7.2, `GameManager`, dan scene awal `main.tscn`.
- **Minggu 2:** Karakter Putri Kadita (`CharacterBody2D`), gerak *top-down*, input map, dan prototipe awal Level 1 (Taman Istana).
- **Minggu 3:** Implementasi lengkap 3 level, `ScoreManager`, Kartu Info, umpan balik, dan fitur Koleksi Cerita (3 kepingan).
- **Minggu 4:** Pengujian fungsional, perbaikan bug, penyeimbangan *cooldown* rintangan, dan penyempurnaan visual/audio.
- **Minggu 5:** Finalisasi, ekspor build PC (`.exe`), video demonstrasi, dan laporan akhir.
