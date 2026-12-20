<div align="center">
  <img src="docs/web_assets/logo.png" alt="Logo Sagara Kidul" width="380">

  <h3>Game Edukasi Petualangan 2D Top-Down Berbasis Legenda Putri Kadita (Nyi Rara Kidul)</h3>

  <p>
    <img src="https://img.shields.io/badge/Godot-4.7.2-478CBF?style=for-the-badge&logo=godotengine&logoColor=white" alt="Godot 4.7.2">
    <img src="https://img.shields.io/badge/Language-GDScript-1f5a60?style=for-the-badge" alt="GDScript">
    <img src="https://img.shields.io/badge/Target_Usia-7--12_Tahun-e6b43c?style=for-the-badge" alt="Usia 7-12 Tahun">
    <img src="https://img.shields.io/badge/Platform-Windows_PC-153d42?style=for-the-badge" alt="Windows PC">
  </p>

  <p>
    <strong><a href="https://ahmadmisbakhulhadi02-spec.github.io/sagara_kidul/">🌐 Halaman Showcase (GitHub Pages)</a></strong>
    &nbsp;•&nbsp;
    <strong><a href="https://github.com/ahmadmisbakhulhadi02-spec/sagara_kidul/releases/latest/download/Sagara_Kidul.exe">⬇️ Unduh Sagara_Kidul.exe (Windows)</a></strong>
    &nbsp;•&nbsp;
    <a href="#cara-menjalankan">🚀 Cara Menjalankan</a>
    &nbsp;•&nbsp;
    <a href="#tim-pengembang">👥 Tim Pengembang</a>
  </p>

  <img src="docs/web_assets/hero_bg.jpg" alt="Sagara Kidul Banner" width="820">
</div>

---

## Tentang Proyek

**Sagara Kidul** adalah game edukasi petualangan *2D top-down* ramah anak (usia **7–12 tahun**) yang diadaptasi dari cerita rakyat Sunda tentang **Putri Kadita (Nyi Rara Kidul)** dari Kerajaan Pakuan Pajajaran.

Dirancang **tanpa Game Over**, pemain belajar melalui eksplorasi, pengamatan ciri alam, *Motion Komik* sinematik, serta sistem **Koleksi Cerita (0/3 – 3/3)** yang terbuka secara bertahap setelah menyelesaikan setiap level.

---

## 3 Level Petualangan

<div align="center">
  <img src="docs/web_assets/world_map.jpg" alt="Peta Level Sagara Kidul" width="780">
</div>

| Level | Lokasi | Tujuan Edukasi & Tantangan | Hadiah Cerita |
| :---: | :--- | :--- | :--- |
| **1** | **Taman Istana** | Mengenali **4 tanaman herbal pereda sakit kulit** (Lidah Buaya, Daun Jarak, Kunyit, Daun Binahong) dari 8 petak kebun acak menggunakan Kartu Petunjuk 3 tahap & Kompas Tanaman, sambil menghindari semak berduri. | Kepingan Cerita **1/3** (6 Panel Motion Komik) |
| **2** | **Labirin Tengah Hutan** | Menemukan **Gua Pertapaan** di balik kabut untuk mengaktifkan Kompas & membuka Gerbang Akar, mengikuti tanda batu berlumut, dan menghindari daun jelatang, pohon rengas, sulur rotan, awan spora, serta lumpur. | Kepingan Cerita **2/3** (5 Panel Motion Komik) |
| **3** | **Sungai Menuju Laut** | Menyeberangi jembatan batu mengikuti arah aliran sungai beriak dan ekosistem pohon bakau menuju **Pantai Selatan**, hingga klimaks kesembuhan Putri Kadita menjadi Ratu Laut Selatan. | Kepingan Cerita **3/3** (5 Panel Motion Komik) |

---

## Sistem Skor, Bintang & Kontrol

- **Titik Benar (4 per level):** `+25` poin *(maksimal 100 poin)*
- **Salah pilih / masuk jalan buntu / rawa diam:** `-15` poin *(otomatis kembali ke persimpangan aman di Level 2 & 3)*
- **Tersentuh rintangan tanaman berbahaya:** `-10` poin *(dengan cooldown aman 1,5 detik)*
- **Peringkat Bintang:** `90–100` = ★★★ &nbsp;|&nbsp; `60–89` = ★★☆ &nbsp;|&nbsp; `0–59` = ★☆☆

| Tombol | Fungsi |
| :--- | :--- |
| `W` `A` `S` `D` / `Panah` | Menggerakkan Putri Kadita (4 arah) |
| `E` / `Spasi` / `Klik Kiri` | Memeriksa tanaman & melanjutkan panel Motion Komik |
| `H` / `Tab` | Membuka Buku Petunjuk level |
| `Esc` | Menu Jeda / melewati Motion Komik |
| `F11` | Beralih Layar Penuh / Jendela |

---

## Struktur Proyek

```text
sagara_kidul/
├── assets/         # Sprite pixel art karakter, tileset 3 level, UI, audio, komik, & font
├── docs/           # Dokumen proyek & halaman website GitHub Pages (index.html)
├── resources/      # Tema UI (sagara_ui_theme.tres) & SpriteFrames Putri Kadita
├── scenes/         # Scene Godot (main, player, levels 1-3, objects, ui)
├── scripts/        # Script GDScript terpisah (managers, player, levels, ui)
└── project.godot   # Konfigurasi proyek Godot Engine 4.7.2
```

---

## Cara Menjalankan

1. Unduh dan buka **Godot Engine 4.7.2** (Standard / GDScript).
2. Clone repository ini:
   ```bash
   git clone https://github.com/ahmadmisbakhulhadi02-spec/sagara_kidul.git
   ```
3. Di Godot Project Manager, klik **Import** lalu pilih file `project.godot` di dalam folder proyek.
4. Tekan **F5** (atau klik tombol **Play**) untuk memulai permainan dari *Splash Screen*.

---

## Tim Pengembang

| No | Nama | NIM | Peran |
| :-: | :--- | :---: | :--- |
| 1 | **Ahmad Misbahul Hadi** | `2024010004` | Game Designer / Project Manager |
| 2 | **Muh Alaik Sabiq** | `2024010017` | Game Programmer / Developer |
| 3 | **Desy Wulandari** | `2024010008` | UI/UX Designer / Asset Creator / Tester |

---

## Referensi Cerita Rakyat

1. Anggraeni, Nita (2023). *Dongeng Nusantara Jawa Barat: Putri Kandita — Asal Usul Nyai Roro Kidul*. Hi-Kids (ISBN: 978-623-311-879-8).
2. Rantissi, M. (Tim Bintang Indonesia) (2013). *Nyi Roro Kidul = The Queen of The South Seas*. Jakarta: Bintang Indonesia (ISBN: 978-602-2183-41-9).
3. Indonesia Kaya (Portal Kebudayaan Indonesia). *"Cerita Rakyat Jawa Barat: Asal-usul Nyi Roro Kidul dan Kerajaannya yang Penuh Misteri"*.
