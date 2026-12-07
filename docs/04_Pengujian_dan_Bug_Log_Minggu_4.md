# Pengujian Fungsional & Bug Log — Minggu 4 (Versi Beta)

Dokumen ini digunakan untuk mencatat hasil pengujian **Versi Beta** game **Sagara Kidul** (sebagai bahan **Bab IV: Pengujian dan Evaluasi** serta Lampiran 4 laporan akhir).

---

## 1. Penyempurnaan Teknis Versi Beta (Anggota 2)

Perbaikan dan penyempurnaan yang sudah ditambahkan dari versi Alpha ke Beta:
1. **Catatan Petunjuk (`H` / `Tab`) & Menu Jeda/Pause (`Esc`)** di HUD seluruh 3 level (`scenes/ui/gameplay_overlay.tscn`).
2. **`AudioManager` terpusat** (`scripts/managers/audio_manager.gd`) yang mendukung volume BGM/SFX dari menu Pengaturan Audio, memakai file audio di `assets/audio/` jika tersedia, dan menyediakan nada SFX sementara agar pengujian Beta tetap bersuara.
3. **Efek visual *cooldown* rintangan** (`1.5` detik) pada `HazardBush` agar pemain melihat jelas kapan rintangan sedang jeda.
4. **Efek transisi *fade* singkat** saat kembali ke persimpangan ketika masuk jalan buntu/rawa buntu di Level 2 dan Level 3.
5. **Simpan/Muat Progres Otomatis** (`user://sagara_kidul_save.cfg` di `GameManager`) agar level terbuka, skor/bintang terbaik, Koleksi Cerita, dan volume audio tidak hilang saat game ditutup.

---

## 2. Tabel Pengujian Fungsional Minimal (Sesuai GDD 8.3 & Tugas Bagian 8)

*(Silakan isi kolom **Hasil Aktual** dan **Status** setelah mencoba game di Godot 4.7.2.)*

| No. | Fitur Diuji | Skenario Pengujian | Hasil yang Diharapkan | Hasil Aktual | Status |
| :---: | :--- | :--- | :--- | :--- | :---: |
| 1 | **Menu Utama** | Menekan **PLAY**, **PETUNJUK**, **PENGATURAN AUDIO**, **KELUAR** | Berpindah layar / membuka pop-up / menyimpan slider audio / menutup game dengan benar | `[Diisi saat uji]` | `[Lulus/Tidak]` |
| 2 | **Petunjuk & Jeda** | Membuka **Petunjuk** di Menu Utama, tombol **Petunjuk (`H`/`Tab`)** & **Jeda (`Esc`)** di HUD Level 1–3 | Instruksi kontrol & aturan tampil jelas; permainan benar-benar terjeda saat pop-up terbuka | `[Diisi saat uji]` | `[Lulus/Tidak]` |
| 3 | **Gameplay 3 Level** | Memainkan Level 1 (Kartu Info), Level 2 (Gua + Kompas + Labirin), Level 3 (Sungai ke Pantai) | Karakter bergerak mulus, interaksi & percabangan berjalan lancar tanpa macet | `[Diisi saat uji]` | `[Lulus/Tidak]` |
| 4 | **Sistem Skor & Bintang** | Menguji `+25` titik benar, `-15` salah pilih/buntu, `-10` rintangan (*cooldown* 1.5 dtk), & bintang | Skor sesuai `max(0, poin - penalti)` dan bintang tepat (`90-100` 3★, `60-89` 2★, `0-59` 1★) | `[Diisi saat uji]` | `[Lulus/Tidak]` |
| 5 | **Umpan Balik & Audio** | Memberi pilihan benar, salah/jalan buntu, dan menyentuh rintangan | Muncul pesan edukasi sesuai kondisi, SFX berbunyi, dan efek *fade* balik ke persimpangan di Lv 2–3 | `[Diisi saat uji]` | `[Lulus/Tidak]` |
| 6 | **Akhir Level, Koleksi, & Simpan** | Menyelesaikan tiap level (termasuk potongan kesembuhan di Lv 3), tutup lalu buka ulang game | Achievement terbuka, Koleksi Cerita 3/3 terbaca, dan progres tetap tersimpan | `[Diisi saat uji]` | `[Lulus/Tidak]` |

---

## 3. Daftar Bug & Tindakan Perbaikan (Bug Log)

| No. | Tanggal | Lokasi / Scene | Deskripsi Bug / Kendala | Tindakan Perbaikan | Status |
| :---: | :--- | :--- | :--- | :--- | :---: |
| 1 | `[Diisi]` | `[Contoh: Level 2]` | `[Contoh: Karakter terlalu dekat dinding saat kembali dari jalan buntu]` | `[Diisi perbaikan]` | `[Selesai/Proses]` |
| 2 | `[Diisi]` | `[Diisi]` | `[Diisi]` | `[Diisi]` | `[Selesai/Proses]` |

---

## 4. Cara Menguji Reset Progres (Untuk Pengujian dari Awal)

Jika kamu ingin menguji ulang dari **Level 1 terkunci semua (0/3 cerita)** seperti pemain baru:
- Tutup game → buka `%APPDATA%\Godot\app_userdata\Sagara Kidul\` di Windows File Explorer → hapus file `sagara_kidul_save.cfg` → jalankan ulang game (`F5`).
