# Noe — Brand & Logo Guidelines (Monochrome Edition)

> Panduan ringkas penggunaan identitas visual **Noe (`Noe Loop`)**. Seluruh file master dibangun 100% vektor murni (*outlined paths*, nol `<text>`, nol filter/raster) dan terverifikasi **100/100** pada audit teknis.

---

## 1. Inti Logo (`Noe Loop`)

- **Ide Utama:** Satu pita geometris kontinu (hanya 11 titik *anchor*) yang mengalir mulus dari huruf **`n`** menjadi lengkung **`o`** — melambangkan pencatatan keuangan pribadi *offline-first* yang bekerja pasif di latar belakang dengan tenang, presisi, dan tanpa hambatan.
- **Varian Resmi:**
  1. **Horizontal Lockup** *(utama)* — header aplikasi, README, presentasi, dokumen.
  2. **Stacked Lockup** — format kotak, splash screen, *social media cover*, stiker/kartu.
  3. **Symbol Only** — ikon aplikasi Android, avatar, badge Onboarding & Biometric Lock.
  4. **Small-Size Cut (`16–24 px`)** — favicon browser & ikon notifikasi status bar Android (`ic_stat_noe`), dengan ketebalan pita +8,3% dan bukaan lengkung `o` lebih lega (`300°`) agar tidak menyatu pada resolusi rendah.
  5. **Wordmark Only (`noe`)** — ruang sangat tipis secara vertikal (*compact top bar*).

### Panduan Pemilihan File
| Kebutuhan | Folder / File |
| :--- | :--- |
| **Master Vektor (Edit / Referensi Utama)** | `branding/final/source/` (`noe-*-obsidian.svg`, `noe-*-reversed.svg`, `noe-*-silver.svg`, `noe-symbol-small.svg`) |
| **Web, Dokumentasi & UI Digital** | `branding/final/digital/{symbol,horizontal,stacked,wordmark}/` (SVG + PNG transparan 512–1200 px + `favicon.ico` + `site.webmanifest`) |
| **Android APK Launcher & Notifikasi** | `branding/final/android/obsidian-white/` (`mipmap-mdpi` s.d. `xxxhdpi`, `ic_launcher_foreground_432.png`) & `branding/final/android/notification-status-icon/` (`ic_stat_noe.png`) |
| **Alternatif Launcher Silver** | `branding/final/android/obsidian-silver/` (Simbol Brushed Silver `#DCE4EE` di atas tile Obsidian `#121417`) |
| **Presentation Board & Mockups** | `branding/final/presentation/noe-presentation-board.html` + `slides/` |

> **Catatan Reversed (Putih di Latar Gelap):** Untuk layar gelap `#121417`, prioritaskan file `source/noe-*-reversed.svg` yang telah **ditipiskan 3,9% secara optik** guna mengompensasi efek *irradiation* (objek putih di atas hitam selalu tampak lebih tebal di mata manusia).

---

## 2. Ruang Kosong Wajib (*Clear Space*)

Pertahankan area bebas gangguan selebar **1 × `u`** di keempat sisi logo, dengan **`u` = ketebalan satu batang pita simbol (`36 unit` pada kanvas 256, atau setara ~34% tinggi huruf kecil `o`)**. Aturan ini berskala proporsional mengikuti ukuran logo — jangan gunakan jarak piksel tetap.

---

## 3. Ukuran Minimum

| Varian | Layar Digital | Cetak | Catatan |
| :--- | :--- | :--- | :--- |
| **Horizontal Lockup** | Lebar `96 px` | Lebar `25 mm` | Di bawah 96 px, beralih ke *Symbol Only*. |
| **Stacked Lockup** | Lebar `64 px` | Lebar `18 mm` | Cocok untuk ruang rasio 1:1. |
| **Symbol Only** | `24 px` *(utama)* / `16 px` *(small-size cut)* | `6 mm` | Wajib pakai `noe-symbol-small.svg` / `favicon` untuk ukuran `16–24 px`. |
| **Wordmark Only** | Lebar `64 px` | Lebar `16 mm` | Pastikan kontras latar ≥ 4,5:1. |

---

## 4. Palet Warna Monokrom

Selaras langsung dengan sistem **Hybrid Dual-Surface** pada `DESIGN.md` Noe (`Dark Obsidian` + `Bright White Sheet`):

| Nama Warna | HEX | RGB | CMYK *(estimasi)* | Pantone *(estimasi)* | Pemakaian |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Noe Obsidian** *(Primer)* | `#121417` | `18 20 23` | `76 68 62 82` *(1-colour: `0 0 0 100`)* | `Black 6 C` | Logo utama di permukaan terang; latar tile ikon Android & layar gelap Noe. |
| **Pure White** *(Reversed)* | `#FFFFFF` | `255 255 255` | `0 0 0 0` | — | Logo *reversed* di atas Noe Obsidian `#121417` (kontras **18,4:1** · AAA). |
| **Brushed Silver** *(Aksen Gelap)* | `#DCE4EE` | `220 228 238` | `11 5 2 0` | `Cool Gray 1 C` / `877 C` | Varian monokrom metalik halus di atas Obsidian `#121417` (kontras **14,5:1** · AAA). |
| **Titanium Slate** *(Sekunder Terang)* | `#5B6778` | `91 103 120` | `60 48 35 16` | `431 C` | Watermark / monokrom lembut di atas `#FFFFFF` (kontras **5,7:1** · AA). |

**Pasangan Latar yang Disetujui:**
- **Latar Terang (`#FFFFFF`, `#F4F6F8`):** Gunakan `#121417` (Obsidian) atau `#000000` (Pure Black).
- **Latar Gelap (`#121417`, `#1C2026`):** Gunakan `#FFFFFF` *(file `-reversed` tertipiskan)* atau `#DCE4EE` (Brushed Silver).
- **Di atas foto / tekstur ramai:** Wajib gunakan versi tile ikon (`noe-app-icon-obsidian.svg`) atau tempatkan di area foto yang tenang dan seragam.

---

## 5. Tipografi

- **Wordmark Logo (`noe`):** Dibangun khusus sebagai *custom geometric vector paths* dengan *optical overshoot* (`±2,5 unit`), penipisan batang horizontal (~10%), dan *aperture* terbuka pada huruf `e`. **Jangan pernah mengetik ulang wordmark menggunakan font biasa.**
- **Tipografi Aplikasi & Pendukung (`DESIGN.md`):**
  - *Headlines & Nominal:* **Plus Jakarta Sans** (`Bold 700` / `ExtraBold 800`, wajib `tabular-nums` untuk seluruh angka Rupiah & statistik).
  - *Body & UI:* **Plus Jakarta Sans** (`Regular 400` / `Medium 500` / `SemiBold 600`), fallback `'Inter'`, system sans-serif Android.
  - *Lisensi:* **SIL Open Font License (OFL)** — aman digunakan untuk kebutuhan pribadi maupun komersial.

---

## 6. Larangan (*Don'ts*)

- Jangan menarik, memipihkan, atau mengubah rasio aspek logo.
- Jangan memutar simbol `Noe Loop` ke sudut lain.
- Jangan menambahkan *drop shadow*, *outer glow*, *bevel*, *outline*, atau gradasi warna di luar sistem monokrom.
- Jangan mengubah proporsi atau jarak antara simbol dan wordmark pada lockup yang sudah dikunci.
- Jangan memakai warna silver terang (`#DCE4EE`) langsung di atas latar putih (`#FFFFFF`).
- Jangan mengetik ulang kata `noe` dengan font bawaan untuk menggantikan file wordmark resmi.

---

## 7. Catatan Serah Terima & Hasil Pengujian (*Handover Notes*)

- **Rasional Desain:** `Noe Loop` mempertahankan kesederhanaan ekstrem (11 titik *anchor* pada simbol utama) tanpa bergantung pada warna maupun metafora klise finansial. Monokrom hitam-putih/silver menjadikannya abadi sekaligus memberi ruang bagi 11 kartu institusi berwarna neon di dalam aplikasi Noe agar tetap menjadi fokus utama layar.
- **Ringkasan Pengujian:**
  - **Audit Struktur & Geometri (`svg_audit.py`):** Seluruh 16 master SVG di `branding/final/source/` lulus dengan skor **100/100** (nol `<text>`, nol raster/filter/mask, nol sudut meleset, nol *white knockout* palsu, kontras WCAG lulus).
  - **Uji Skala (16 / 24 / 32 / 48 / 64 / 256 px):** Lulus — bukaan celah dan ketebalan tetap terbaca jelas; untuk 16–24 px disediakan `noe-symbol-small.svg` (+8,3% ketebalan & bukaan 300°).
  - **Uji Irradiasi Reversed:** Master putih (`noe-*-reversed.svg`) ditipiskan `-3,9%` terhadap garis tengah (*midline*) yang identik sehingga bobot visual putih-di-hitam setara dengan hitam-di-putih.
  - **Uji Squint Blur, Mirror, & Rotasi 180°:** Siluet tetap khas dan bebas dari pembacaan tak disengaja.
  - **Cek Kemiripan Library:** Dicek silang terhadap 1.432 logo referensi di library `logo-design-skill` — tidak ada bentuk yang serupa.
- **Tindak Lanjut Opsional (Open Items):**
  - Pemeriksaan library tidak menggantikan penelusuran hukum merek dagang — jika Noe suatu hari dirilis publik/komersial, disarankan melakukan *reverse image search* dan cek basis data merek dagang resmi.
  - Jika akan mencetak ke media fisik (stiker/kemasan/merchandise), verifikasi kode Pantone terhadap buku swatch fisik terlebih dahulu.
  - Jika Anda ingin langsung menerapkan ikon `mipmap-*` & logo `Noe Loop` ke kode Flutter/Android proyek ini (`android/app/src/main/res/` dan layar Onboarding/Biometric Lock), cukup beri tahu dan saya dapat langsung mengintegrasikannya.
