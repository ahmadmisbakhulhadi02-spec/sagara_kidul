# Panduan Gaya Visual & Daftar Kebutuhan Aset 2D — Sagara Kidul

Dokumen ini disiapkan pada **Minggu 1 (Anggota 3 — UI/UX Designer & Asset Creator)** sebagai acuan pembuatan atau pengumpulan aset 2D dan audio di Minggu 2–3, mengacu langsung pada `GDD_Sagara_Kidul.md`.

---

## 1. Arahan Gaya Visual (Ramah Anak SD Usia 7–12 Tahun)

- **Perspektif:** 2D *Top-Down* (tampak atas agak miring agar karakter dan tanaman mudah dikenali).
- **Warna:** Kontras jelas, cerah, dan nyaman dilihat (nuansa hijau taman istana, hijau tua hutan, biru-toska sungai & Laut Selatan, serta aksen emas kerajaan).
- **Keterbacaan:** Ukuran teks minimal mudah dibaca di resolusi `1280x720`; ikon benar (hijau) dan peringatan (oranye/merah lembut) harus mudah dibedakan.
- **Transparansi Lisensi:** Setiap aset buatan sendiri, aset gratis (misal OpenGameArt / Kenney / itch.io), maupun bantuan AI wajib dicatat sumber dan lisensinya untuk laporan akhir.

---

## 2. Standar Teknis File untuk Godot 4.7.2

| Jenis Aset | Format Disarankan | Ukuran Patokan | Folder Tujuan di Project |
| :--- | :--- | :--- | :--- |
| Sprite Karakter (Putri Kadita) | `.png` (latar transparan) | `64x64` atau `128x128` px per frame | `assets/characters/` |
| Tile Lingkungan (Tanah, Rumput, Air, Dinding) | `.png` | `64x64` px per tile (konsisten) | `assets/environments/` |
| Objek Interaksi & Rintangan | `.png` (latar transparan) | `64x64` – `128x128` px | `assets/objects/` |
| Ilustrasi Pengantar / Intro / Cerita | `.png` atau `.jpg` | `1280x720` px (rasio 16:9) | `assets/ui/` |
| Ikon UI (Kompas, Bintang, Buku, Tombol) | `.png` atau `.svg` | `64x64` – `128x128` px | `assets/ui/` |
| Musik Latar (BGM) | `.ogg` | Stereo, loop halus | `assets/audio/` |
| Efek Suara (SFX) | `.wav` atau `.ogg` | Durasi pendek (0.2–2 detik) | `assets/audio/` |

---

## 3. Daftar Kebutuhan Aset Berdasarkan GDD

### A. Karakter (`assets/characters/`)
- [ ] **Putri Kadita** (tampak depan/bawah, belakang/atas, kiri, kanan — animasi diam & berjalan sederhana).

### B. Level 1 — Taman Istana (`assets/environments/` & `assets/objects/`)
- [ ] Tile taman istana: rumput, jalan batu, pagar/dinding taman, pot/petak kebun.
- [ ] 4 Tanaman Herbal Kulit (target benar):
  - [ ] **Lidah Buaya**
  - [ ] **Daun Jarak** *(pemakaian luar)*
  - [ ] **Kunyit**
  - [ ] **Binahong**
- [ ] Tanaman Dapur Pengecoh (salah pilih):
  - [ ] **Jahe**, **Serai**, **Daun Pandan** (minimal 3 jenis).
- [ ] Rintangan: **Semak Berduri**.

### C. Level 2 — Labirin Tengah Hutan (`assets/environments/` & `assets/objects/`)
- [ ] Tile hutan: tanah hutan, pepohonan lebat (pembatas labirin), jalur terbuka.
- [ ] Objek khusus: **Mulut Gua** (titik buka kompas) & **Batu Berlumut** (petunjuk arah air).
- [ ] 3 Tanaman Liar Berbahaya (rintangan):
  - [ ] **Daun Jelatang**
  - [ ] **Pohon Rengas**
  - [ ] **Sulur Rotan Berduri**

### D. Level 3 — Sungai Menuju Laut (`assets/environments/` & `assets/objects/`)
- [ ] Tile tepi sungai, air sungai beriak (menunjukkan arah aliran), rawa diam buntu, tanah berpasir, dan ombak Pantai Selatan.
- [ ] Objek ciri ekosistem muara–pesisir: **Pohon Bakau**, **Pohon Kelapa**.
- [ ] Rintangan tepi sungai: **Daun Jelatang**, **Pohon Rengas**, **Sulur Rotan Berduri** (dapat memakai ulang aset Level 2).

### E. UI, Ilustrasi Pengantar, & Koleksi Cerita (`assets/ui/`)
- [ ] Logo / judul **SAGARA KIDUL** & latar Menu Utama.
- [ ] 1–2 gambar statis **Intro Pembuka** & 1 gambar statis **Pengantar Awal** tiap level (Lv 1, 2, 3) + 1 potongan singkat **Kadita Sembuh** (akhir Lv 3).
- [ ] Ikon HUD: **Kompas (`U/T/S/B`)**, **Buku Catatan Petunjuk**, **Pause**, **Bintang penuh/kosong (1–3★)**, **Centang hijau**, **Ikon peringatan lembut**, **Gulungan/Piala Achievement**.
- [ ] Ilustrasi untuk **Koleksi Cerita** (3 kepingan).

### F. Audio (`assets/audio/`)
- [ ] BGM: Menu Utama, Level 1 (Taman), Level 2 (Hutan), Level 3 (Sungai/Pantai), Koleksi Cerita.
- [ ] SFX: Klik tombol UI, jawaban benar (`+25`), salah pilih (`-15`), kena rintangan (`-10`), menemukan Gua, dan Achievement terbuka.
