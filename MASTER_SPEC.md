# MASTER_SPEC.md — Noe (Android Notification Expense Tracker)

> **Status:** LOCKED SPEC v2 (Post-Step-3 Consistency Audit — Sumber Kebenaran Tunggal / Single Source of Truth)
> **Tanggal Penguncian Revisi:** 2026-12-22
> **Target Pengguna:** Pemakaian Pribadi (Single-User, Android-Only, Sideload APK)
> **Hierarki Acuan UI:** Jika terdapat perbedaan minor antara prototype awal `index.html` dengan `MASTER_SPEC.md` / `DESIGN.md` versi revisi (misal touch target `48dp`, 11 grup institusi, atau token warna tambahan), **`MASTER_SPEC.md` dan `DESIGN.md` versi revisi adalah acuan final otoritatif untuk implementasi Flutter.**

---

## 1. Ringkasan Proyek & Tech Stack Final

| Komponen | Keputusan Final Terkunci |
| :--- | :--- |
| **Nama Aplikasi** | **Noe** |
| **Target Platform** | **Android-Only** (Android 10–16+ / API 29–36+, sideload APK pribadi) |
| **Framework & SDK** | **Flutter 3.50.0** (Dart **3.14.0**) — memakai SDK yang terpasang lokal agar proyek lama tidak terdampak |
| **Native Background Layer** | Custom **Kotlin `NotificationListenerService`** + **`BootReceiver`** + **`WorkManager`** (langsung di folder `android/`, tanpa plugin pihak ketiga, **tanpa menyalakan Flutter Engine di background**) |
| **Komunikasi Native ↔ Dart** | `MethodChannel` (`com.noe.app/native_bridge`) + `EventChannel` (`com.noe.app/staging_events`) dengan protokol drain 2-fase terpisah untuk `parsed_ready` vs manajemen `parse_failed` + `rules_snapshot.json` |
| **Database Lokal (2-Layer)** | 1. **`noe_staging.db`** + **`rules_snapshot.json`** (eksklusif milik Kotlin di background)<br>2. **`noe_main.db`** (eksklusif milik Flutter/Dart via `drift` + `sqlite3_flutter_libs` — 10 tabel) |
| **Penyimpanan Rahasia** | **Android Keystore** via `flutter_secure_storage` (khusus API Key Gemini; dilarang hardcode atau simpan di SQLite) |
| **AI Summarizer** | **Gemini API (Google AI Studio Free Tier)** — dipicu manual (on-demand), payload 100% agregat anonim (`AnonymizedSummaryPayload` kanonis), hasil di-cache lokal di `ai_summaries` |
| **Ekspor & Transfer ke PC** | **Android Storage Access Framework (SAF)** (`Downloads/Noe/` untuk kabel USB) + **Android Share Sheet** (Quick Share / Nearby Share / Google Drive / Email), format **CSV RFC 4180 + UTF-8 BOM** (15 kolom, khusus `confirmed`) |
| **Keamanan Akses & Privasi Layar** | Android **`BiometricPrompt`** via `local_auth` (`biometricOnly: false` — 1 toggle aplikasi yang mengikuti pengaturan biometrik sistem Android: Sidik Jari, Face Recognition bila diaktifkan di OS, serta fallback PIN/Pola/Password HP) + **`WindowManager.LayoutParams.FLAG_SECURE`** di `MainActivity.kt` (memblokir screenshot tak sah & mengosongkan pratinjau di Android Recent Apps) |

---

## 2. Cakupan Fitur & Aturan Bisnis Terkunci

### 2.1 Penangkapan Notifikasi & Klasifikasi Arus Kas
1. **11 Grup Institusi & 11 Preset Sumber Bank/E-Wallet (+ Tunai):**
   - Tersedia **11 grup institusi independen** (tidak saling menumpang): **Bank Jago** (multi-Kantong), **GoPay**, **BCA** (`BCA mobile` + `myBCA`), **OVO**, **Shopee** (`ShopeePay` + `SPayLater`), **Mandiri** (`Livin' Mandiri`), **BRI** (`BRImo`), **BNI** (`wondr by BNI`), **SeaBank**, **DANA**, dan **Tunai** (manual).
   - Setiap sumber package (`notification_sources`) dapat diaktifkan/dinonaktifkan secara independen (khusus `com.shopee.id` menggunakan filter teks berlapis `ignore_promo` pada prioritas tertinggi agar notifikasi promo/paket belanja tidak bocor).
   - Semua pola parser disimpan sebagai data di SQLite (`parser_rules`, termasuk `currency_regex` & `pocket_regex`) + tersedia **Parser Rule Form lengkap & Rule Tester** in-app agar perubahan format bank tidak memerlukan kompilasi ulang APK.
   - **Cakupan CRUD v1:** Mendukung penuh tambah/edit/arsip (soft-delete) **Kantong/Sub-Akun** (`AddEditPocketModal`, termasuk `sub_account_aliases` dan `owner_aliases`), pengaturan **`global_owner_aliases`** di `SettingsScreen → Keamanan & AI`, serta tambah/edit/arsip **Kategori** (`CategoryManageSheet`, dengan proteksi kategori default sistem `Lainnya`).
2. **Filter Privasi di RAM Kotlin:**
   - Notifikasi dari aplikasi di luar *allowlist* aktif dan notifikasi promo/OTP langsung dibuang di memori RAM (nol penyimpanan ke disk/DB).
   - Nomor kartu/rekening dan kode OTP di-masking sebelum disimpan ke `noe_staging.db`.
3. **Pemisahan 3 Tipe Arus Kas & Pairing Transfer 2 Sisi:**
   - **Pengeluaran (`expense`):** Tercatat otomatis berstatus `confirmed` jika mata uang `IDR` dan nominal `< ambang_nominal_besar`.
   - **Perpindahan Uang (`transfer`):** Dicatat terpisah dari Pengeluaran (tidak menambah total pengeluaran). Terdeteksi otomatis melalui kata kunci top-up e-wallet / `global_owner_aliases` / `accounts.owner_aliases`, dan **dipasangkan otomatis** bila muncul notifikasi keluar + masuk bernominal sama dari akun berbeda dalam jeda `<= 2 menit` (anti double-counting).
   - **Pemasukan (`income`):** Uang masuk dari pihak lain (gaji, refund, transfer teman) ikut dicatat terpisah berstatus `confirmed` (kecuali valas yang belum memiliki nilai IDR) untuk kebutuhan *net cashflow* dan *AI Summarizer*.
4. **Konfirmasi Nominal Besar, Transaksi Valas Offline & Interaksi Pairing:**
   - Ambang batas nominal besar dapat dikonfigurasi (default **Rp 500.000**).
   - **Cakupan Ambang Nominal Besar:** Hanya berlaku pada transaksi **`type = 'expense'`** (`amount >= ambang_nominal_besar`). Transaksi `income` (misal gaji) dan `transfer` yang sudah teridentifikasi langsung berstatus `confirmed`.
   - **Interaksi Pairing Transfer 2 Sisi:** Jika sisi-1 debit keluar awalnya masuk sebagai `expense` berstatus `pending_confirmation` (karena `>= ambang_nominal_besar` dan belum menyebut nama pemilik), lalu notifikasi sisi-2 (uang masuk bernominal sama dari akun berbeda) diterima dalam jeda `<= 2 menit`, `SyncStagingUseCase` **otomatis memasangkan keduanya dan mempromosikannya menjadi `type = 'transfer'`, `status = 'confirmed'`** (menghapus status `pending_confirmation` sehingga tidak memicu pop-up yang tidak perlu).
   - **Transaksi Valas Offline (`currency_code != 'IDR'`):** Karena Kotlin berjalan 100% offline, notifikasi valas (misal `USD 9.99` tanpa nominal IDR) di-drain ke `transactions` dengan `amount = NULL`, `original_amount_minor > 0`, dan **`status = 'pending_confirmation'`** (berlaku untuk semua tipe transaksi hingga nominal IDR dikonfirmasi).
   - Saat aplikasi dibuka dan terdapat item `pending_confirmation`, muncul **Pop-up Window Konfirmasi (`LargeAmountConfirmDialog`)** dengan aksi: *Konfirmasi sebagai Pengeluaran* (untuk valas dengan `amount = NULL`, dialog menyediakan field wajib **Nominal IDR Akhir** sebelum tombol Konfirmasi aktif), *Ubah ke Perpindahan Uang*, *Edit Detail / Kurs*, atau *Tolak / Hapus*.
5. **Siklus Hidup Gagal Catat (`parse_failed`) & Input Manual:**
   - Hanya notifikasi dari *allowlist* yang mengandung sinyal kuat transaksi (nominal `Rp`/valas + kata kunci transaksi) namun gagal diekstrak yang masuk `parse_failed` di `noe_staging.db` dan memicu **notifikasi Android real-time**.
   - Mengetuk notifikasi tersebut membuka Noe, dan **setelah lolos verifikasi Biometrik/PIN terlebih dahulu**, router mengonsumsi intent (`consumeLaunchIntent`) lalu membuka `/inbox?tab=failed&stagingId=<id>` dan otomatis memunculkan **`TransactionFormSheet`** berisi pratinjau teks notifikasi yang sudah di-masking.
   - Item `parse_failed` **tidak** di-drain otomatis ke `noe_main.db`; ia dibaca lewat `getFailedStaging` dan diubah statusnya di `noe_staging.db` menjadi **`resolved_manual`** (`resolveFailedStaging`) setelah transaksi manual berhasil *commit* ke `noe_main.db`, atau **`dismissed`** (`dismissFailedStaging`) jika diabaikan Owner.
   - Input manual transaksi tunai (`Tunai`) dan edit/hapus transaksi tersedia kapan saja; koreksi kategori pada suatu merchant memicu *auto-learn* ke `merchant_category_rules` sesuai pasangan `(keyword_pattern, kind)`.

### 2.2 Arsip CSV Tahunan & AI Summarizer
1. **Arsip CSV Tahunan ("Compact" Aman Tanpa Auto-Delete):**
   - Data transaksi tahun sebelumnya **tetap disimpan di SQLite** (tidak pernah dihapus otomatis agar histori & grafik lintas tahun aman).
   - **Cakupan Ekspor & Kolom Final:** Hanya mengekspor transaksi berstatus **`confirmed`** (tidak menyertakan `pending_confirmation`/`rejected`). Format **RFC 4180 + UTF-8 BOM (`\uFEFF`) + CRLF** dengan **15 kolom baku**:
     `id,occurred_date,occurred_time,type,status,amount_idr,currency_code,original_amount_minor,account_group,account_name,destination_account_name,category_name,merchant_name,note,source_type`.
   - **Pilihan Cakupan & Date Range Picker:** Mendukung `Arsip Tahunan (Pilih Tahun)`, `Bulan Berjalan`, `Rentang Tanggal Kustom` (dengan Date Range Picker `period_start` – `period_end`), dan `Seluruh Histori SQLite`.
   - **Deteksi Perubahan Pasca-Ekspor (Anti False-Positive & Deteksi Hard-Delete):** Menggunakan key `last_confirmed_ledger_mutated_at` di `app_settings` (hanya diperbarui pada mutasi INSERT/UPDATE/DELETE transaksi yang menyentuh status `confirmed`, bukan penolakan promo) digabung dengan pengecekan `currentConfirmedRowCount != lastLog.row_count`.
   - **Pengiriman ke PC:** Simpan lokal via **Android SAF** (`delivery_method = 'saf'`, `file_uri` terisi) atau kirim nirkabel via **Android Share Sheet / Quick Share** (`delivery_method = 'share_sheet'`, `file_uri = NULL` setelah file cache privat dibersihkan) — keduanya dicatat di `csv_export_logs`.
2. **AI Summarizer (Gemini Free Tier — Anonim & Hemat Kuota):**
   - Tidak pernah dijalankan otomatis per transaksi; hanya dipicu lewat tombol **Generate Ringkasan AI** untuk 3 periode standar (`weekly`, `monthly`, `yearly`).
   - **Aturan Privasi Mutlak & Skema Kanonis Tunggal (`AnonymizedSummaryPayload`):**
     ```json
     {
       "period": "2026-12",
       "period_type": "monthly",
       "currency": "IDR",
       "pii_included": false,
       "totals": {
         "expense_idr": 1445500,
         "income_idr": 12500000,
         "net_cashflow_idr": 11054500,
         "internal_transfers_excluded_idr": 2000000,
         "expense_transaction_count": 8,
         "expense_change_pct_vs_prev_period": -12.4
       },
       "expense_by_category_idr": {
         "Makan & Minum": 262000,
         "Tagihan & Langganan": 465000,
         "Transportasi": 340500
       }
     }
     ```
   - **Dilarang keras** mengirim teks notifikasi mentah, nama merchant, catatan, nomor/nama rekening, atau nama penerima transfer. Key pada `expense_by_category_idr` diurutkan alfabetis sebelum hashing `SHA-256` (`anonymized_payload_hash`) agar cache lokal di `ai_summaries` 100% deterministik.

---

## 3. Kepatuhan Hukum & Regulasi (Kontekstual Final)

- **UU No. 27 Tahun 2022 (UU PDP):** Masuk pengecualian pemakaian pribadi/rumah tangga (Pasal 2 ayat (2)) karena 100% offline-first lokal. Risiko kebijakan training pada **Google AI Studio Free Tier** dimitigasi sepenuhnya lewat aturan **anonimisasi total `AnonymizedSummaryPayload`**.
- **PP PSTE / Pendaftaran PSE, Google Play Store Policy, Regulasi BI (PJP/BI-SNAP), OJK, PCI-DSS, GDPR, HIPAA:** **Tidak berlaku** (aplikasi pribadi offline, sideload APK, pasif mencatat tanpa pemrosesan dana/kartu/kesehatan).
- **Kewajiban Operasional Android Sideload:** Onboarding menyertakan panduan langkah-demi-langkah pembukaan **Restricted Settings** (Android 13–15+) dan pengecualian **Battery Optimization** OEM agar `NotificationListenerService` tidak dibunuh sistem, serta menggunakan SAF (bukan `MANAGE_EXTERNAL_STORAGE`).

---

## 4. Design Audit (Final Terkunci)

### 4.1 Paradigma Layout & Gaya Visual
- **Gaya Tema:** **Hybrid Dual-Surface** (konsisten dengan referensi visual yang disetujui; `DESIGN.md` menjadi acuan otoritatif bila ada perbedaan minor dengan `index.html`):
  - **Home Screen:** Area atas (~46%) **Dark Obsidian (`#121417`)** dengan subtle radial glow kanan atas; area bawah (~54%) **Bright White Sheet (`#FFFFFF`)** dengan radius sudut atas besar (`30dp`).
  - **Onboarding / Akun & Kantong / Analisis & AI / Inbox / Pengaturan Screen:** **Full Dark Obsidian (`#121417`)** untuk kesinambungan visual dengan kartu institusi berwarna neon dan grafik.
- **Cakupan Periode Home (`Month Switcher`):**
  - Top Bar Home menyediakan pemilih bulan (`< Desember 2026 >`, default bulan berjalan). **Baik Hero Home maupun daftar transaksi pada White Sheet tersinkronisasi mengikuti bulan terpilih**; fitur pencarian teks menyediakan chip opsional *"Cari di semua bulan"*.
- **Hero Home (Adaptasi Realita Noe & Angka Rupiah):**
  - Menampilkan **Total Pengeluaran** (bulan terpilih) dengan skala tipografi adaptif **`32sp` (`FittedBox` scale-down hingga `24sp`)** dan batas aman kanan terhadap tumpukan kartu agar `Rp 125.000.000` tidak pernah bertabrakan pada layar `360dp`.
  - **Edge-Peeking Card Stack:** Di tepi kanan hero, menampilkan maksimal **3 kartu institusi aktif teratas** (lebar tampilan mengintip `54dp`, tinggi `118dp`) sebagai isyarat visual menuju Tab Kanan (**Akun**).
  - **2 Tombol Pill Cepat:** `+ Catat Manual` (Putih `#FFFFFF`, teks gelap `#141618`) dan `Ringkasan AI` (Surface gelap `dark.bgCardSubtle: #232830`, teks putih `#FFFFFF`).
  - **Dark Summary Strip (2 Kolom Kompak):** Kolom kiri menampilkan **Pemasukan** (`+Rp ...`) + sub-label jumlah transaksi bulan terpilih (`N trx bulan ini`); kolom kanan menampilkan **Perpindahan Uang** (`⇄ Rp ...`) + label `Terpisah`.

### 4.2 Hierarki Daftar Transaksi & Pembeda Monokrom WCAG AA
- **Pengelompokan:** Grup kronologis per tanggal (*Hari Ini*, *Kemarin*, *20 Des 2026*).
- **Struktur 2 Baris Bersih:**
  - *Baris 1:* Nama Merchant/Judul + Nominal Rupiah seragam (`tabular-nums`).
  - *Baris 2:* Nama Akun/Kantong (misal `Jago • Kantong Makan`) + Kategori + Jam.
- **Aturan Monokrom Nominal (Tanpa Hijau Pastel Gagal Kontras):**
  - **Pengeluaran:** `-Rp 60.000` (`#141618`, kontras 17.8:1)
  - **Pemasukan:** `+Rp 2.000.000` (`#141618`, kontras 17.8:1)
  - **Perpindahan Uang (Transfer):** `⇄ Rp 500.000` (`#525866`, kontras 7.1:1) + label rute (`BCA Utama → Jago • Kantong Utama`)
  - **Pending Konfirmasi / Valas Offline:** Pill badge `Konfirmasi` (`#FEF3C7` / `#92400E`) atau badge valas (`#E0F2FE` / `#075985`, misal `USD 9.99` bila `amount` belum diisi).

### 4.3 Kartu Institusi, Navigasi & Motion
- **Kartu Institusi (`AccountsScreen`):**
  - Default hanya menampilkan **institusi aktif** (memiliki ≥ 1 sumber notifikasi aktif, atau memiliki ≥ 1 transaksi, atau `Tunai`) + toggle opsional *"Tampilkan semua (11)"*.
  - Seluruh **11 warna kartu institusi** memakai **teks gelap `#0B1218`** (kontras **8.4:1 – 15.1:1**, lulus WCAG AAA) dengan *ambient colored drop-glow* (`spread: -6`, tanpa `BackdropFilter` dalam list) dan tombol aksi rapi di dalam batas kartu dengan **hit-target minimum `48×48dp`**.
- **Animasi Transisi Khas (Home ↔ Tab Akun):**
  - 3 kartu mengintip melakukan *morph & staggered fan-out* (`360ms`, stagger `45–55ms`, `cubic-bezier(0.22, 1, 0.36, 1)`); kartu ke-4 dst. *fade-slide* masuk (`320ms`).
- **Floating Capsule Bottom Navigation (`#191C20`, `9999px` pill):**
  - 3 Tab konsisten: Kiri = **Analisis & AI** | Tengah = **Home** | Kanan = **Akun & Kantong**.
  - **Auto-Hide on Scroll:** `240ms` + `IgnorePointer` saat tersembunyi; seluruh daftar memiliki *bottom spacer* `96dp + Android viewPadding.bottom`.
- **Top Bar Home:** Kiri = Ikon **Pengaturan** (`48×48dp`), Tengah = Brand + **Month Switcher**, Kanan = Ikon **Pusat Notifikasi / Antrean** (`48×48dp` + badge merah `#EF4444` jumlah `pending_confirmation` + `parse_failed`).

---

## 5. Komponen Arsitektural (Breakdown Modul & Screen)

### 5.1 Daftar Screen & Modal Resmi (6 Screen + 8 Modal/Overlay)

**6 Screen Utama:**
1. **`OnboardingScreen` (`/onboarding`):** Wizard 3 langkah khusus sideload Android (Pengenalan Privasi Offline → Aktivasi Restricted Settings + Notification Access + Battery Unrestricted → Pilih Sumber Bank/E-Wallet Awal & `global_owner_aliases`).
2. **`HomeScreen` (`/home`, Tab Tengah):** Dark Header (Top bar + Month Switcher, Status Banner Listener, Strip Pending Konfirmasi, Hero Total Pengeluaran `32sp`, Edge-Peeking 3 Kartu, `+ Catat Manual` & `Ringkasan AI`, Dark Summary Strip 2 kolom) + Light Rounded Sheet (Filter tipe, pencarian + opsi semua bulan, grup tanggal, daftar transaksi 2-baris, Empty State).
3. **`AccountsScreen` (`/accounts`, Tab Kanan):** Kartu warna institusi aktif (animasi menjabar dari Home) menampilkan total pengeluaran bulan terpilih per institusi, jumlah Kantong, status listener, toggle tampilkan semua (11), dan tombol `+ Tambah Kantong`.
4. **`AnalyticsScreen` (`/analytics`, Tab Kiri):** Selector periode (`Minggu` / `Bulan` / `Tahun`), Net Cashflow (`Pemasukan`, `Pengeluaran`, `Net`, `Perpindahan Uang`), Grafik Kategori & Tren, Seksi khusus **Riwayat Perpindahan Uang** terpisah, dan Panel **Gemini AI Summarizer** (preview JSON kanonis anonim, cache hit, loading shimmer, error offline/key/429).
5. **`InboxScreen` (`/inbox`):** Tab **Perlu Konfirmasi** (`pending_confirmation`: nominal besar `expense` & transaksi valas) dan Tab **Gagal Catat** (`parse_failed` dari `getFailedStaging`: teks masked + alasan + aksi *Input Manual* / *Abaikan*).
6. **`SettingsScreen` (`/settings`):** 4 Sub-Tab — **Sumber Notif** (kesehatan listener + 11 preset allowlist), **Parser Rules** (Live Rule Tester + tabel rules + tombol tambah/edit), **Arsip CSV** (banner outdated, cakupan + Date Range Picker, tombol SAF & Share Sheet, tabel `csv_export_logs`), dan **Keamanan & AI** (ambang nominal besar, `global_owner_aliases`, tombol *Kelola Kategori*, 1 toggle `Kunci Aplikasi (Biometrik & PIN HP)`, input API Key Gemini ke Keystore).

**8 Modal & Overlay Resmi:**
1. **`LargeAmountConfirmDialog`:** Pop-up otomatis saat buka app untuk `pending_confirmation` (nominal besar `expense` & valas — menyertakan input wajib Nominal IDR Akhir bila `amount == null`).
2. **`TransactionFormSheet`:** Form tambah/edit transaksi manual & input dari `parse_failed` (menampilkan kotak pratinjau teks masked untuk `parse_failed` dan banner valas asli untuk `currency_code != 'IDR'`).
3. **`AccountDetailSheet`:** Rincian institusi & breakdown per Kantong/Sub-Akun, progress bar proporsi, filter transaksi, serta aksi Edit/Arsip Kantong & `+ Tambah Kantong`.
4. **`AddEditPocketModal`:** Form tambah/edit/arsip (soft-delete) Kantong/Sub-Akun beserta `sub_account_aliases` dan `owner_aliases`.
5. **`ParserRuleFormModal`:** Form tambah/edit aturan parser lengkap (`rule_name`, `source_id`, `direction`, `priority`, `is_active`, `target_account_id`, `match_title_pattern`, `match_body_pattern`, `amount_regex`, `currency_regex`, `merchant_regex`, `pocket_regex`).
6. **`RestrictedSettingsGuideModal`:** Panduan 3 langkah pembukaan *Restricted Settings* Android 13–15+, *Notification Access*, dan *Battery Unrestricted*.
7. **`CategoryManageSheet`:** Sheet kelola kategori v1 (tambah/edit/arsip kategori non-sistem dengan proteksi `Lainnya`).
8. **`BiometricLockOverlay`:** Overlay layar kunci Biometrik/PIN HP saat cold start / auto-relock > 30 detik.

### 5.2 Arsitektur Layer Teknis (Flutter + Kotlin)
```
[Android OS NotificationManager]
        │
        ▼
[Kotlin: NoeNotificationListenerService] ──► (RAM Allowlist + Masking + rules_snapshot.json)
        │                                             │
        ├──► [noe_staging.db] (SQLite khusus Kotlin)  └──► [Local Notification: Gagal Catat / Nominal Besar]
        │
  (MethodChannel: com.noe.app/native_bridge & EventChannel: com.noe.app/staging_events)
        │
        ▼
[Flutter 3.50.0 App]
   ├── Data Layer: noe_main.db (Drift/SQLite), KeystoreService, GeminiApiClient, CsvExportService (SAF + Share)
   ├── Domain Layer: SyncStagingUseCase (Drain parsed_ready + Pairing Transfer + Auto-Category), AnonymizerUseCase, ExportCsvUseCase
   └── Presentation Layer: NoeThemeTokens Hybrid Design System, Card Morph Controller, 6 Screens + 8 Modals/Overlay
```

---

## 6. Design Tokens (Final Terkunci)

### 6.1 Color Tokens (`NoeThemeTokens`)
```json
{
  "color": {
    "dark": {
      "bgCanvas": "#121417",
      "bgElevated": "#1C2026",
      "bgCardSubtle": "#232830",
      "bgDialog": "#171A20",
      "bgCodeBlock": "#0E1014",
      "bgInsetCard": "#14171C",
      "bgInteractiveHover": "#2E3540",
      "navCapsule": "#191C20",
      "navIconInactive": "#8F96A3",
      "borderSubtle": "rgba(255, 255, 255, 0.08)",
      "textPrimary": "#FFFFFF",
      "textBodySoft": "#D5DAE2",
      "textSecondary": "#A1A8B3",
      "textMuted": "#767E8A",
      "amountTransfer": "#C7CDD8"
    },
    "lightSheet": {
      "bgSurface": "#FFFFFF",
      "bgSubtle": "#F4F6F8",
      "bgTransferIcon": "#EEF2F6",
      "borderSubtle": "#E8ECF0",
      "textPrimary": "#141618",
      "textSecondary": "#525866",
      "textMuted": "#6B7280"
    },
    "brandCard": {
      "jagoYellow": "#FDE047",
      "jagoYellowGlow": "rgba(253, 224, 71, 0.28)",
      "gopayMint": "#2DF0B5",
      "gopayMintGlow": "rgba(45, 240, 181, 0.26)",
      "bcaBlue": "#38B6FF",
      "bcaBlueGlow": "rgba(56, 182, 255, 0.28)",
      "ovoPurple": "#C09BFF",
      "ovoPurpleGlow": "rgba(192, 155, 255, 0.26)",
      "shopeeOrange": "#FFA94D",
      "shopeeOrangeGlow": "rgba(255, 169, 77, 0.26)",
      "mandiriGold": "#FCD34D",
      "mandiriGoldGlow": "rgba(252, 211, 77, 0.26)",
      "briSky": "#60C5FF",
      "briSkyGlow": "rgba(96, 197, 255, 0.26)",
      "bniTeal": "#3EE4D4",
      "bniTealGlow": "rgba(62, 228, 212, 0.26)",
      "seabankCoral": "#FF9E7D",
      "seabankCoralGlow": "rgba(255, 158, 125, 0.26)",
      "danaCyan": "#5CE1FF",
      "danaCyanGlow": "rgba(92, 225, 255, 0.26)",
      "cashNeutral": "#E2E8F0",
      "cashNeutralGlow": "rgba(226, 232, 240, 0.16)",
      "textOnBrightCard": "#0B1218"
    },
    "semantic": {
      "statusActiveBg": "#DCFCE7",
      "statusActiveText": "#166534",
      "statusPendingBg": "#FEF3C7",
      "statusPendingText": "#92400E",
      "statusErrorBg": "#FEE2E2",
      "statusErrorText": "#991B1B",
      "statusInfoBg": "#E0F2FE",
      "statusInfoText": "#075985",
      "errorSurfaceDark": "#3B1219",
      "errorBorderDark": "rgba(248, 113, 113, 0.30)",
      "errorTextDark": "#FECDD3",
      "warningSurfaceDark": "rgba(251, 191, 36, 0.15)",
      "warningBorderDark": "rgba(252, 211, 77, 0.30)",
      "warningTextDark": "#FEF3C7",
      "netPositiveDark": "#2DF0B5",
      "netNegativeDark": "#FCA5A5",
      "confirmHighlight": "#FDE047",
      "badgeCounterBg": "#EF4444",
      "badgeCounterText": "#FFFFFF",
      "amountExpense": "#141618",
      "amountIncome": "#141618",
      "amountTransfer": "#525866"
    },
    "chart": {
      "palette": ["#FDE047", "#2DF0B5", "#38B6FF", "#FFA94D", "#C09BFF", "#94A3B8"]
    }
  }
}
```

### 6.2 Typography Tokens
- **Font Family:** `'Plus Jakarta Sans', 'Inter', system-ui, sans-serif`
- **Numeric Feature (Wajib):** `FontFeature.tabularFigures()`
- **Scale:**
  - `heroAmount`: `32sp` (adaptif `FittedBox` scale-down hingga `24sp`), weight `700`, line-height `1.10`, tracking `-0.03em`
  - `screenTitle`: `26sp`, weight `700`, line-height `1.20`, tracking `-0.02em`
  - `cardAmount`: `22–24sp`, weight `800`, line-height `1.20`, tracking `-0.02em`
  - `sectionTitle`: `16sp`, weight `700`, line-height `1.30`, tracking `-0.01em`
  - `listTitle`: `14–15sp`, weight `600`, line-height `1.35`
  - `listAmount`: `14–15sp`, weight `700`, line-height `1.35`
  - `body`: `13–14sp`, weight `400–500`, line-height `1.50`
  - `caption`: `11–12sp`, weight `500–600`, line-height `1.40`

### 6.3 Layout, Spacing, Radius & Motion Tokens
- **Grid & Spacing Base:** `4dp` (`xs: 4dp`, `sm: 8dp`, `md: 12dp`, `base: 16dp`, `lg: 20dp`, `xl: 24dp`, `2xl: 32dp`).
- **Border Radius:** `sheetTop: 30dp`, `modal: 24dp`, `institutionCard: 22dp`, `surfaceCard: 18dp`, `input: 14dp`, `pill: 9999dp`.
- **Elevation / Shadow:**
  - `floatingNav`: `0 12 32 rgba(0, 0, 0, 0.42)` (`Color(0x6B000000)`)
  - `cardAmbientGlow`: `0 14 28 spread -6 <cardGlowColor>`
  - `modalSheet`: `0 20 48 rgba(0, 0, 0, 0.45)` (`Color(0x73000000)`)
- **Motion & Aksesibilitas:**
  - `cardMorphDuration`: `360ms`, stagger `45–55ms`, `Cubic(0.22, 1.0, 0.36, 1.0)`
  - `navAutoHideDuration`: `240ms`, `Cubic(0.4, 0.0, 0.2, 1.0)` + `IgnorePointer` saat tersembunyi
  - `modalTransition`: `220ms` masuk / `180ms` keluar
  - **Hit-Target Wajib:** Minimum `48×48dp` pada seluruh elemen interaktif (gunakan `MaterialTapTargetSize.padded` / minimum constraints `48×48dp` untuk chip/tombol kompak), `MediaQuery.disableAnimations`, kontras ≥ `4.5:1` teks normal & ≥ `3:1` komponen besar, bottom list spacer `96dp + viewPadding.bottom`.

---

## 7. Gambaran Database (Final Terkunci)

### 7.1 Penyimpanan 1 — Layer Kotlin Background (Eksklusif Kotlin)
1. **`rules_snapshot.json`:** Salinan ringan read-only dari `notification_sources` aktif, `parser_rules` terurut `priority` (termasuk `currency_regex` & `pocket_regex`), `global_owner_aliases`, `default_account_owner_aliases`, `sub_accounts` (`sub_account_aliases` + `owner_aliases`), dan `large_amount_threshold_idr`. Di-rebuild atomik (`.tmp → rename`) oleh Flutter tiap konfigurasi berubah.
2. **`noe_staging.db` — Tabel `notification_staging`:**
   - Kolom: `id (PK)`, `sbn_key`, `package_name`, `title_masked`, `body_masked`, `posted_at`, `fingerprint_hash (UNIQUE)`, `parse_status` (`parsed_ready` | `parse_failed` | `drained` | `resolved_manual` | `dismissed`), `parsed_type`, `parsed_amount_idr`, `parsed_currency`, `parsed_original_minor`, `parsed_merchant`, `matched_account_id`, `error_reason`, `created_at`, `drained_at (nullable)`, `resolved_at (nullable)`.
   - Aturan retensi: Promo/OTP **dibuang di RAM (nol tulis DB)**; baris `drained`, `resolved_manual`, dan `dismissed` **auto-purge setelah 7 hari** sejak `drained_at`/`resolved_at`; baris `parse_failed` bertahan hingga Owner menyelesaikan atau mengabaikannya.

### 7.2 Penyimpanan 2 — Buku Besar Utama Flutter (`noe_main.db`, Eksklusif Dart/Flutter)
1. **`account_groups`:** `id (PK)`, `name (UNIQUE)`, `group_type` (`bank`/`ewallet`/`cash`), `icon_key`, `color_hex`, `is_archived`, `sort_order`, `created_at`, `updated_at`.
2. **`accounts`:** `id (PK)`, `account_group_id (FK RESTRICT)`, `name`, `sub_account_aliases`, `owner_aliases`, `is_default_in_group`, `is_archived`, `created_at`, `updated_at`, `UNIQUE(account_group_id, name)`.
3. **`notification_sources`:** `id (PK)`, `package_name (UNIQUE)`, `app_label`, `account_group_id (FK RESTRICT)`, `default_account_id (FK RESTRICT)`, `is_enabled`, `updated_at`.
4. **`categories`:** `id (PK)`, `name`, `kind` (`expense`/`income`), `icon_key`, `color_hex`, `is_system_default`, `is_archived`, `sort_order`, `UNIQUE(kind, name)`.
5. **`transactions`:** `id (PK)`, `type` (`expense`/`transfer`/`income`), `status` (`confirmed`/`pending_confirmation`/`rejected`), `amount (INTEGER NULL — wajib > 0 untuk confirmed & IDR; boleh NULL hanya saat pending_confirmation dengan currency_code != 'IDR' & original_amount_minor > 0)`, `currency_code (DEFAULT 'IDR')`, `original_amount_minor (nullable INTEGER > 0)`, `account_id (FK RESTRICT)`, `destination_account_id (nullable FK RESTRICT)`, `category_id (nullable FK RESTRICT)`, `merchant_name`, `note`, `occurred_at`, `source_type` (`notification`/`manual`/`manual_from_failed_parse`), `notification_hash (nullable UNIQUE)`, `paired_notification_hash (nullable UNIQUE)`, `created_at`, `updated_at`.
6. **`parser_rules`:** `id (PK)`, `source_id (FK CASCADE)`, `target_account_id (nullable FK SET NULL)`, `rule_name`, `direction` (`expense`/`transfer`/`income`/`ignore_promo`), `match_title_pattern`, `match_body_pattern`, `amount_regex`, `currency_regex (nullable)`, `merchant_regex`, `pocket_regex (nullable)`, `priority`, `is_active`, `is_custom`, `updated_at`.
7. **`merchant_category_rules`:** `id (PK)`, `keyword_pattern`, `kind` (`expense`/`income`), `category_id (FK RESTRICT)`, `match_count`, `is_auto_learned`, `updated_at`, `UNIQUE(keyword_pattern, kind)`.
8. **`ai_summaries`:** `id (PK)`, `period_type` (`weekly`/`monthly`/`yearly`), `period_start`, `period_end`, `anonymized_payload_hash`, `summary_markdown`, `model_name`, `token_usage_estimate`, `generated_at`.
9. **`csv_export_logs`:** `id (PK)`, `export_scope` (`yearly_archive`/`manual_range`/`all`), `delivery_method` (`saf`/`share_sheet`), `target_year (nullable)`, `period_start`, `period_end`, `row_count`, `file_name`, `file_uri (nullable)`, `exported_at`.
10. **`app_settings`:** `key (PK)`, `value`, `updated_at`. (Key baku: `large_amount_threshold_idr`, `biometric_lock_enabled`, `global_owner_aliases_json`, `last_confirmed_ledger_mutated_at`, `onboarding_completed`, `preset_seed_version`, `last_listener_healthy_at` — tanpa `face_recognition_enabled` dan tanpa Gemini API Key.)

### 7.3 Protokol Alur Data 2-Fase & Jalur Terpisah `parse_failed`
1. Kotlin menangkap notifikasi → filter RAM → masking → parse memakai `rules_snapshot.json` → simpan ke `noe_staging.db` (`parsed_ready` / `parse_failed`) → kirim notifikasi lokal Android bila `parse_failed` atau nominal besar `expense` / valas → emit event ringan di `com.noe.app/staging_events` bila Flutter foreground.
2. **Alur Drain `parsed_ready`:** Flutter memanggil `getPendingStaging` (khusus `parsed_ready`) → transaksi SQLite di `noe_main.db` (`INSERT OR IGNORE` via `UNIQUE(notification_hash)` + pairing transfer 2 sisi `<= 2 menit` + auto-kategori sesuai `kind`) → **commit sukses** → panggil `ackDrained(ids)` → Kotlin set `drained` + `drained_at` & purge `> 7 hari`.
3. **Alur `parse_failed`:** Flutter memanggil `getFailedStaging` untuk tampilan `InboxScreen` / deep-link → jika Owner input manual, Flutter commit transaksi ke `noe_main.db` terlebih dahulu lalu panggil `resolveFailedStaging(stagingId)` (`resolved_manual`); jika diabaikan, panggil `dismissFailedStaging(stagingId)` (`dismissed`).

---

## 8. Batasan yang Masih Terbuka & Catatan Implementasi
1. **Preset Bank yang Belum Diuji Real-Time:** Preset regex untuk bank/e-wallet yang tidak terpasang di HP user bersifat *best-effort template* awal dan perlu divalidasi/disesuaikan melalui **Rule Tester** & **Parser Rule Form** in-app jika format aplikasinya berbeda.
2. **Deteksi Nama Kantong Bank Jago:** Jika suatu jenis notifikasi Bank Jago tidak mencantumkan nama Kantong di teksnya, transaksi otomatis masuk ke `Kantong Utama` (`default_account_id`) sambil tetap akurat pada total pengeluaran Bank Jago.
3. **OEM Battery Optimization & Restricted Settings:** Pada perangkat Android 13–15+ (sideload APK), user wajib sekali mengaktifkan *Allow Restricted Settings* di App Info serta menonaktifkan pembatasan baterai untuk Noe agar service tidak dimatikan OS.
4. **Dukungan Biometrik Mengikuti OS Android:** Dengan `local_auth` (`biometricOnly: false`), ketersediaan Sidik Jari maupun Face Recognition sepenuhnya mengikuti konfigurasi keamanan perangkat Android (Android 10–16+), dengan PIN/Pola/Password HP sebagai fallback universal.
5. **Unit Test Kotlin:** Menggunakan standar **JUnit 4 (`junit:junit` + `kotlin.test`)** bawaan Android Gradle agar berjalan langsung via `.\gradlew.bat testDebugUnitTest`.
