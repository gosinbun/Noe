# DESIGN.md — Design System & UI Specification: Noe

> **Sumber Kebenaran:** Diturunkan persis dari `MASTER_SPEC.md` (LOCKED SPEC v2, 2026-12-22).
> **Target Render:** Flutter 3.50.0 (Impeller Renderer, Android-Only) dengan arsitektur **Custom `ThemeExtension<NoeThemeTokens>`** (bukan tema polos Material 3).
> **Catatan Otoritas vs `index.html`:** File `index.html` adalah prototype visual web awal; apabila terdapat perbedaan minor antara `index.html` dan dokumen ini (seperti ukuran hit-target minimum `48×48dp`, 11 grup institusi + token warna lengkap, pemilih bulan di Home, atau penghapusan toggle Face Recognition terpisah), **`DESIGN.md` versi revisi ini adalah acuan final otoritatif untuk implementasi Flutter.**

---

## 1. Identitas Visual & Design Tokens Terkunci

### 1.1 Paradigma Visual: Hybrid Dual-Surface
Noe menggabungkan kedalaman **Dark Obsidian** (untuk angka finansial utama, kartu institusi berwarna neon, dan analitik) dengan keterbacaan bersih **Bright White Sheet** (untuk daftar transaksi harian di Home):

- **Home Screen (`HomeScreen`):** Split Dual-Surface — Header atas Dark Obsidian (`#121417`) beraksen subtle radial glow kanan atas (~46% viewport) + Rounded Light Sheet putih (`#FFFFFF`, radius atas `30dp`) untuk daftar transaksi (~54% viewport ke bawah).
- **Primary Dark Tabs & Utility Screens (`OnboardingScreen`, `AccountsScreen`, `AnalyticsScreen`, `InboxScreen`, `SettingsScreen`):** Full Dark Obsidian (`#121417`) agar kartu warna institusi, grafik Chart, dan panel Gemini AI tampil kontras dan seragam.
- **Aturan Nominal Monokrom (Tanpa Hijau Pastel Gagal Kontras):** Seluruh angka nominal pada sheet putih menggunakan pendekatan monokrom tajam yang lulus WCAG AAA/AA — membedakan arah arus kas lewat simbol prefiks dan hierarki bobot (`-Rp`, `+Rp`, `⇄ Rp`), bukan warna hijau muda.

### 1.2 Tabel Token Warna Final (`NoeThemeTokens`)

#### A. Dark Surface Tokens (`dark.*`)
| Token | Nilai | Peran & Pemakaian |
| :--- | :--- | :--- |
| `dark.bgCanvas` | `#121417` | Latar utama Dark Header Home dan seluruh screen gelap. |
| `dark.bgElevated` | `#1C2026` | Kartu permukaan gelap (Dark Summary Strip Home, KPI Analisis, panel Gemini AI, kartu Inbox/Pengaturan). |
| `dark.bgCardSubtle` | `#232830` | Tombol sekunder (`Ringkasan AI`), input form gelap, tombol aksi sekunder dalam dialog, base shimmer. |
| `dark.bgDialog` | `#171A20` | Latar utama modal/dialog & bottom sheet gelap (`LargeAmountConfirmDialog`, `TransactionFormSheet`, dll.). |
| `dark.bgCodeBlock` | `#0E1014` | Kotak pratinjau `monospace` JSON anonim Gemini & teks notifikasi masked. |
| `dark.bgInsetCard` | `#14171C` | Kartu inset hasil ringkasan AI & kontainer info di dalam dialog. |
| `dark.bgInteractiveHover` | `#2E3540` | State hover/pressed tombol sekunder gelap & highlight animasi skeleton shimmer. |
| `dark.navCapsule` | `#191C20` | Container Floating Capsule Bottom Navigation Bar. |
| `dark.navIconInactive` | `#8F96A3` | Warna ikon tab non-aktif pada Floating Capsule Nav. |
| `dark.borderSubtle` | `rgba(255, 255, 255, 0.08)` | Garis tepi halus `1dp` pada kartu gelap, tabel, dan dialog. |
| `dark.textPrimary` | `#FFFFFF` | Nominal hero, judul layar, label aktif utama pada latar gelap. |
| `dark.textBodySoft` | `#D5DAE2` | Isi paragraf/bullet ringkasan AI & nilai nominal sekunder pada latar gelap. |
| `dark.textSecondary` | `#A1A8B3` | Subjudul, label metrik, teks sekunder (kontras ≥ 7.2:1 di `#121417`). |
| `dark.textMuted` | `#767E8A` | Metadata ringan, nama package Android, cap waktu (kontras ≥ 4.6:1 di `#121417`). |
| `dark.amountTransfer` | `#C7CDD8` | Nominal Perpindahan Uang (`⇄ Rp`) pada permukaan gelap (Summary Strip & KPI Analisis). |

#### B. Light Sheet Surface Tokens (`lightSheet.*`)
| Token | Nilai | Peran & Pemakaian |
| :--- | :--- | :--- |
| `lightSheet.bgSurface` | `#FFFFFF` | Latar sheet daftar transaksi Home & pil aktif pada Bottom Nav. |
| `lightSheet.bgSubtle` | `#F4F6F8` | Latar kotak ikon transaksi pengeluaran/pemasukan, input pencarian sheet, filter pill non-aktif, press state baris. |
| `lightSheet.bgTransferIcon` | `#EEF2F6` | Latar kotak ikon khusus baris transaksi Perpindahan Uang (Transfer) di White Sheet. |
| `lightSheet.borderSubtle` | `#E8ECF0` | Border input pencarian, chip filter akun aktif, divider ringan. |
| `lightSheet.textPrimary` | `#141618` | Nama merchant, nominal Pengeluaran (`-Rp`), nominal Pemasukan (`+Rp`) — kontras **17.8:1**. |
| `lightSheet.textSecondary` | `#525866` | Nama akun/kantong, kategori, jam, dan nominal Transfer (`⇄ Rp`) — kontras **7.1:1**. |
| `lightSheet.textMuted` | `#6B7280` | Header grup tanggal (`HARI INI • 22 DES 2026`) & teks empty state — kontras **4.8:1**. |

#### C. 11 Brand Institution Card Tokens (100% WCAG AAA dengan Teks `#0B1218`)
Seluruh **11 grup institusi independen** wajib memakai `brandCard.textOnBrightCard` (`#0B1218`) — menjamin kontras > 8.4:1 dan nol warna inline.

| Institusi (`account_groups.id`) | Token | Warna Dasar | Ambient Glow (`BoxShadow`) | Rasio Kontras vs `#0B1218` |
| :--- | :--- | :--- | :--- | :--- |
| **Bank Jago** (`grp_jago`) | `brandCard.jagoYellow` | `#FDE047` | `rgba(253, 224, 71, 0.28)` | 14.7:1 (AAA) |
| **GoPay** (`grp_gopay`) | `brandCard.gopayMint` | `#2DF0B5` | `rgba(45, 240, 181, 0.26)` | 12.6:1 (AAA) |
| **BCA** (`grp_bca`) | `brandCard.bcaBlue` | `#38B6FF` | `rgba(56, 182, 255, 0.28)` | 8.9:1 (AAA) |
| **OVO** (`grp_ovo`) | `brandCard.ovoPurple` | `#C09BFF` | `rgba(192, 155, 255, 0.26)` | 8.4:1 (AAA) |
| **Shopee** (`grp_shopee`) | `brandCard.shopeeOrange` | `#FFA94D` | `rgba(255, 169, 77, 0.26)` | 9.6:1 (AAA) |
| **Mandiri** (`grp_mandiri`) | `brandCard.mandiriGold` | `#FCD34D` | `rgba(252, 211, 77, 0.26)` | 13.4:1 (AAA) |
| **BRI** (`grp_bri`) | `brandCard.briSky` | `#60C5FF` | `rgba(96, 197, 255, 0.26)` | 10.3:1 (AAA) |
| **BNI** (`grp_bni`) | `brandCard.bniTeal` | `#3EE4D4` | `rgba(62, 228, 212, 0.26)` | 11.9:1 (AAA) |
| **SeaBank** (`grp_seabank`) | `brandCard.seabankCoral` | `#FF9E7D` | `rgba(255, 158, 125, 0.26)` | 9.4:1 (AAA) |
| **DANA** (`grp_dana`) | `brandCard.danaCyan` | `#5CE1FF` | `rgba(92, 225, 255, 0.26)` | 12.5:1 (AAA) |
| **Tunai** (`grp_cash`) | `brandCard.cashNeutral` | `#E2E8F0` | `rgba(226, 232, 240, 0.16)` | 15.1:1 (AAA) |

#### D. Semantic, Alert Dark Surface & Chart Tokens
| Token | Nilai | Pemakaian |
| :--- | :--- | :--- |
| `semantic.statusActive` | Bg `#DCFCE7` / Text `#166534` | Listener Aktif, Cache Lokal Aktif, Paired 2-Sisi, CSV Synced, API Key Tersimpan. |
| `semantic.statusPending` | Bg `#FEF3C7` / Text `#92400E` | Badge `Konfirmasi` (nominal besar), CSV Outdated, Rule Paused. |
| `semantic.statusError` | Bg `#FEE2E2` / Text `#991B1B` | Badge `Gagal Catat`, Listener Terputus. |
| `semantic.statusInfo` | Bg `#E0F2FE` / Text `#075985` | Badge Valas (`USD 9.99`), Transfer Manual. |
| `semantic.errorSurfaceDark` | `#3B1219` (Border `rgba(248,113,113,0.30)`, Text `#FECDD3`) | Banner Listener Terputus, kotak Error Gemini 429/Offline, kotak Pratinjau Gagal Catat. |
| `semantic.warningSurfaceDark` | `rgba(251,191,36,0.15)` (Border `rgba(252,211,77,0.30)`, Text `#FEF3C7`) | Strip Pending Konfirmasi Home & banner Arsip CSV Outdated. |
| `semantic.netPositiveDark` | `#2DF0B5` | Angka Net Cashflow positif di layar Analisis. |
| `semantic.netNegativeDark` | `#FCA5A5` | Angka Net Cashflow negatif di layar Analisis. |
| `semantic.confirmHighlight` | `#FDE047` | Nominal utama yang disorot di dalam `LargeAmountConfirmDialog`. |
| `semantic.badgeCounter` | Bg `#EF4444` / Text `#FFFFFF` | Counter badge jumlah antrean di ikon Lonceng Top Bar Home. |
| `semantic.amountExpense` | `#141618` (light) / `#FFFFFF` (dark) | Prefiks wajib `-Rp 60.000`. |
| `semantic.amountIncome` | `#141618` (light) / `#FFFFFF` (dark) | Prefiks wajib `+Rp 2.000.000`. |
| `semantic.amountTransfer` | `#525866` (light) / `#C7CDD8` (dark) | Prefiks wajib `⇄ Rp 500.000` + rute `Asal → Tujuan`. |
| `chart.palette` | `['#FDE047', '#2DF0B5', '#38B6FF', '#FFA94D', '#C09BFF', '#94A3B8']` | Warna slice Doughnut Kategori & bar Tren Pengeluaran/Pemasukan (`fl_chart`). |

### 1.3 Mapping Token di Flutter 3.50.0
Seluruh token di atas diekspos melalui satu `ThemeExtension<NoeThemeTokens>` (`lib/core/theme/noe_theme_tokens.dart`) yang didaftarkan pada `ThemeData.extensions`. **Widget dilarang keras menuliskan `Color(0xFF...)` secara hardcoded di luar file token.**

---

## 2. Tipografi, Grid Layout, Border & Skala Spacing

### 2.1 Tipografi & Aturan Nominal Rupiah
- **Font Family:** `'Plus Jakarta Sans'` (fallback: `'Inter'`, system sans-serif Android).
- **Wajib Tabular Figures:** Seluruh angka nominal, tanggal, jam, jumlah baris CSV, dan persentase **wajib** memakai `fontFeatures: [FontFeature.tabularFigures()]`.
- **Format Rupiah Seragam 100%:** Simbol di depan + 1 spasi + pemisah ribuan titik: `Rp 1.250.000`, `-Rp 60.000`, `+Rp 12.500.000`, `⇄ Rp 500.000`. Untuk valas pending dengan `amountIdr == null`, tampilkan kode + nominal asli (`USD 9.99`) disertai label `"Perlu kurs IDR"`.

| Token Tipografi | Ukuran (`sp`) | Weight | Line Height | Letter Spacing | Pemakaian |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `type.heroAmount` | `32` (adaptif `FittedBox` scale-down hingga `24`) | `700` (Bold) | `1.10` | `-0.03em` | Total Pengeluaran Bulan Terpilih di Home. |
| `type.screenTitle` | `26` | `700` (Bold) | `1.20` | `-0.02em` | Judul utama layar `Akun`, `Analisis`, `Onboarding`. |
| `type.cardAmount` | `22–24` | `800` (ExtraBold) | `1.20` | `-0.02em` | Total pengeluaran institusi pada Kartu Akun & Nominal pada Modal Konfirmasi. |
| `type.sectionTitle` | `16` | `700` (Bold) | `1.30` | `-0.01em` | Header sheet `Transaksi`, judul modal dialog. |
| `type.listTitle` | `14–15` | `600` (SemiBold) | `1.35` | `0` | Nama merchant transaksi, nama Kantong. |
| `type.listAmount` | `14–15` | `700` (Bold) | `1.35` | `0` | Nominal per baris transaksi (`tabular-nums`). |
| `type.body` | `13–14` | `400–500` | `1.50` | `0` | Konten ringkasan AI, teks panduan, input form. |
| `type.caption` | `11–12` | `500–600` | `1.40` | `+0.01em` | Subtitle akun/kantong/jam, badge status, header tanggal. |

### 2.2 Sistem Grid, Spacing, Radius & Elevation
- **Base Unit:** `4dp` grid ketat (`xs: 4dp`, `sm: 8dp`, `md: 12dp`, `base: 16dp`, `lg: 20dp`, `xl: 24dp`, `2xl: 32dp`).
- **Bottom List Safe Spacer:** Wajib `96dp + MediaQuery.viewPaddingOf(context).bottom` di akhir seluruh `ListView` / `CustomScrollView` pada 3 tab utama.
- **Border Radius:** `sheetTop: 30dp`, `modal: 24dp`, `institutionCard: 22dp`, `surfaceCard: 18dp`, `input: 14dp`, `pill: 9999dp`.
- **Elevation & Shadow (Terseragamkan):**
  - `shadow.floatingNav`: `BoxShadow(color: Color(0x6B000000), blurRadius: 32, offset: Offset(0, 12))` (`rgba(0,0,0,0.42)`).
  - `shadow.cardAmbientGlow`: `BoxShadow(color: cardGlowColor, blurRadius: 28, spreadRadius: -6, offset: Offset(0, 14))`.
  - `shadow.modalSheet`: `BoxShadow(color: Color(0x73000000), blurRadius: 48, offset: Offset(0, 20))` (`rgba(0,0,0,0.45)`).
  - **Larangan Performa:** Dilarang menggunakan `BackdropFilter` di dalam item `ListView` / `SliverList` yang di-scroll agar Impeller tetap 60/120fps.

---

## 3. Parameter Motion & Fisika UI

Seluruh animasi wajib mematuhi `MediaQuery.disableAnimationsOf(context)`.

| Interaksi / Transisi | Durasi | Kurva Easing | Perilaku Fisika UI |
| :--- | :--- | :--- | :--- |
| **Card Morph & Staggered Fan-Out (Home → Tab Akun)** | `360ms` (stagger `45–55ms` per kartu) | `Cubic(0.22, 1.0, 0.36, 1.0)` | 3 kartu mengintip meluncur dari kanan (`translateX: 64dp → 0`, `scale: 0.84 → 1.0`, rotasi `2° → 0°`) dan menjabar penuh; kartu ke-4 dst. *fade + slide-up* (`24dp → 0`, `320ms`). |
| **Auto-Hide Floating Capsule Nav (Scroll)** | `240ms` | `Cubic(0.4, 0.0, 0.2, 1.0)` | Scroll turun (`delta > 10dp`, `offset >= 24dp`) → `Offset(0, 1.35)` + opacity `0` + `IgnorePointer(ignoring: true)`. Scroll naik (`delta < -8dp`) atau di puncak → muncul kembali. |
| **Press / Tap Feedback** | `120–160ms` | `Curves.easeOut` | Skala halus `1.0 → 0.985` + `InkWell` ripple beradius cocok. |
| **Tab Switch (Home ↔ Analisis)** | `220ms` | `Cubic(0.22, 1.0, 0.36, 1.0)` | Cross-fade + subtle nudge `8dp → 0`. |
| **Modal / Dialog Entry & Exit** | `220ms` masuk / `180ms` keluar | `Cubic(0.22, 1.0, 0.36, 1.0)` | Fade + scale `0.96 → 1.0` & slide naik `16dp → 0`. |
| **Peeking Stack Micro-Interaction** | `240ms` | `Cubic(0.22, 1.0, 0.36, 1.0)` | Saat ditekan, slice 1 & 2 bergeser ke kiri (`-5dp` & `-2dp`). |
| **Skeleton Shimmer (Gemini AI Loading)** | `1400ms` loop | `Curves.linear` | Gradient sweep `dark.bgCardSubtle (#232830)` → `dark.bgInteractiveHover (#2E3540)` → `#232830`. |

---

## 4. Blueprint Desain Komponen Inti

### 4.1 `NoeHeroHeader` + `MonthSwitcher` + `EdgePeekingCardStack` (Home)
- **Top Bar:** Kiri = tombol `Pengaturan` (`48×48dp`) | Tengah = Brand `Noe` + **Pemilih Bulan (`< Desember 2026 >`)** dengan tombol prev/next ber-hit-target `48×48dp` | Kanan = tombol `Lonceng/Inbox` (`48×48dp`) + counter badge `semantic.badgeCounter`.
- **Sinkronisasi Periode Home:** Mengubah bulan pada `MonthSwitcher` memperbarui angka Hero sekaligus memfilter daftar transaksi pada White Sheet. Di dalam bar pencarian White Sheet tersedia chip opsional `"Cari di semua bulan"`.
- **Hero Row:** Kolom kiri (`Expanded`, `paddingRight >= 12dp`) menampilkan `"Total pengeluaran"` + nominal `32sp` (`FittedBox` scale-down hingga `24sp`) + 2 tombol pill (`+ Catat Manual` & `Ringkasan AI`, hit-target `>= 48dp`). Kolom kanan menampilkan `EdgePeekingCardStack` (`54×118dp`, maksimal 3 institusi aktif teratas).
- **Dark Summary Strip (2 Kolom Kompak):** Kiri = **Pemasukan** (`+Rp ...`) + caption `N trx bulan ini`; Kanan = **Perpindahan Uang** (`⇄ Rp ...`) + caption `Terpisah`.

### 4.2 `TransactionRowTile` (White Rounded Sheet Home)
- **Anatomi 2 Baris Bersih:** Kotak ikon `44×44dp` (`lightSheet.bgSubtle` atau `lightSheet.bgTransferIcon`) + dot institusi `12dp` ber-border putih `2dp`; Baris 1 = Merchant + badge `Konfirmasi`/`Valas` + nominal monokrom `tabular-nums`; Baris 2 = Akun/Kantong + Kategori + Jam (atau rute `Asal → Tujuan • Jam`). Minimum tinggi baris efektif `>= 56dp`.

### 4.3 `InstitutionNeonCard` & `AccountDetailSheet` (Tab Akun)
- **Filter Tampilan Default `AccountsScreen`:** Menampilkan hanya institusi aktif (sumber aktif, atau punya transaksi, atau `Tunai`) + tombol/toggle di bawah daftar `"Tampilkan semua institusi (11)"`.
- **Anatomi Kartu (`radius: 22dp`):** Warna brand neon + 2 lingkaran dekoratif + `shadow.cardAmbientGlow` + teks `#0B1218`. Footer di dalam batas kartu memuat tombol **`Rincian Kantong`** dan **`Transaksi`** — keduanya **wajib memiliki minimum hit-target `48×48dp`**.
- **Anatomi `AccountDetailSheet`:** Header total institusi bulan terpilih + daftar `PocketProgressTile` per Kantong (subtotal, persentase, *progress bar*, alias deteksi, tombol `Edit` Kantong ber-hit-target `48×48dp`, tombol filter transaksi) + tombol `+ Tambah Kantong`.

### 4.4 `FloatingCapsuleNavBar`
- Pill `dark.navCapsule (#191C20)`, padding `6dp`, 3 tombol (`minWidth: 68dp`, `minHeight: 48dp`) dibungkus `Semantics` + `Tooltip`. Aktif: pill `#FFFFFF` + ikon `#141618`; non-aktif: ikon `dark.navIconInactive (#8F96A3)`. Tersembunyi di `OnboardingScreen`, `InboxScreen`, `SettingsScreen`.

### 4.5 `GeminiSummaryCard` (Tab Analisis)
- State lengkap: `Idle` (`Generate Ringkasan AI` + `Cek JSON Anonim`), `Loading` (3 baris shimmer), `Success/Cached` (badge `semantic.statusActive` + markdown + estimasi token & hash), dan `Error` (`semantic.errorSurfaceDark` membedakan Offline / Key Kosong / HTTP 429 + CTA pemulihan).

### 4.6 `LargeAmountConfirmDialog` & `TransactionFormSheet` (Dukungan Valas Offline)
- **`LargeAmountConfirmDialog`:**
  - Untuk `expense` IDR nominal besar: tampilkan sumber, waktu, merchant, nominal sorotan (`semantic.confirmHighlight`), dan 4 tombol (`Konfirmasi sebagai Pengeluaran`, `Ubah Jadi Perpindahan Uang`, `Edit Detail`, `Tolak / Promo`).
  - **Untuk Valas Offline (`currency_code != 'IDR'` & `amount == null`):** tampilkan badge valas (`USD 9.99`) + keterangan *"Nilai IDR belum tersedia (offline)"* + **field wajib inline `Nominal IDR Akhir`**; tombol *Konfirmasi* terkunci (disabled) sampai Owner memasukkan nominal IDR `> 0`.
- **`TransactionFormSheet`:** Mendukung mode `Manual Baru`, `Edit`, `Input dari Gagal Catat` (menampilkan kotak `dark.bgCodeBlock` pratinjau notifikasi masked di atas form), serta banner info valas asli (`Valas asli: USD 9.99`) tepat di atas input `Nominal IDR (Wajib)` saat mengedit transaksi non-IDR.

### 4.7 Blueprint Screen & Modal Tambahan (`Onboarding` & Manajemen v1)
- **`OnboardingScreen` (`/onboarding`, Full Dark `#121417`):** Stepper 3 langkah dengan indikator progres tipis di atas:
  - *Step 1 (Selamat Datang):* Penjelasan singkat 100% offline-first & privasi RAM Kotlin + tombol `Mulai Setup`.
  - *Step 2 (Izin Android Sideload):* Kartu status real-time 3 izin (*Restricted Settings*, *Notification Access*, *Battery Unrestricted*) + tombol pintas buka Pengaturan OS & tautan `RestrictedSettingsGuideModal`.
  - *Step 3 (Sumber & Alias Pemilik):* Checklist cepat 11 grup institusi + input `global_owner_aliases` + tombol `Selesai & Masuk Noe` (juga tersedia aksi `Lewati Dulu` untuk akses manual).
- **`AddEditPocketModal`:** Form tambah/edit Kantong/Sub-Akun (Institusi, Nama Kantong, `sub_account_aliases`, `owner_aliases`, dan tombol *Arsipkan Kantong* pada mode edit — nonaktif bila masih menjadi `default_account_id`).
- **`ParserRuleFormModal`:** Field utama (`Nama Aturan`, `Sumber App`, `Arah Transaksi`, `Match Body Pattern`, `Amount Regex`, toggle `Aktif/Pause`) + seksi *ExpansionTile* `"Pengaturan Regex Lanjutan"` (`Priority`, `Target Account`, `Match Title Pattern`, `Currency Regex`, `Merchant Regex`, `Pocket Regex`) + validasi sintaks `RegExp` real-time.
- **`RestrictedSettingsGuideModal`:** 3 kartu langkah bernomor dalam `dark.bgCardSubtle` + tombol `Buka App Info Android` & `Mengerti`.
- **`CategoryManageSheet`:** Diakses dari `SettingsScreen → Keamanan & AI → Kelola Kategori`; menampilkan tab `Pengeluaran` / `Pemasukan`, daftar kategori dengan ikon & warna, tombol `+ Tambah Kategori`, serta aksi Edit & Arsipkan (tombol arsip disembunyikan untuk `is_system_default = 1`).

---

## 5. Breakpoint Responsif Android & Catatan Aksesibilitas

### 5.1 Target Viewport & Breakpoint Android
| Kelas Perangkat Android | Lebar Logis (`dp`) | Aturan Adaptasi Layout |
| :--- | :--- | :--- |
| **Compact Phone** | `320dp – 360dp` | Gutter `16dp`; `type.heroAmount` scale-down via `FittedBox` hingga `24sp`; tabel Transfer/Rules/CSV beralih ke layout *stacked card* vertikal. |
| **Standard Phone (Utama)** | `390dp – 430dp` | Gutter `20dp`; Hero penuh dengan `EdgePeekingCardStack` (`54dp`); grid KPI 2 kolom. |
| **Large Phone / Unfolded / Tablet** | `>= 480dp` | `ConstrainedBox(maxWidth: 520dp)` terpusat di `#121417`; tabel dapat tampil horizontal penuh. |

### 5.2 Android Edge-to-Edge System Insets
- Wajib `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)`.
- Top Bar menghormati `MediaQuery.viewPaddingOf(context).top`.
- `FloatingCapsuleNavBar` ditempatkan pada `bottom: MediaQuery.viewPaddingOf(context).bottom + 12.0` agar aman terhadap 3-Button Nav & Gesture Pill Android.

### 5.3 Checklist Aksesibilitas Wajib
1. **Kontras WCAG AA/AAA Terverifikasi:** Teks normal ≥ `4.5:1`, komponen grafis ≥ `3:1`, seluruh 11 kartu institusi berteks `#0B1218` (> 8.4:1).
2. **Hit-Target Wajib Minimum `48×48dp`:** **Seluruh** elemen interaktif (ikon Top Bar, tombol dalam Kartu Institusi, chip filter, tombol aksi tabel Transfer/Rules, item Bottom Nav, tombol tutup modal) wajib memenuhi area sentuh efektif `>= 48×48dp` menggunakan `ConstrainedBox(minWidth: 48, minHeight: 48)` atau `MaterialTapTargetSize.padded` (meski tinggi visual chip/tombol kompak `36–44dp`).
3. **Tidak Bergantung Warna Semata:** Simbol prefiks (`-Rp`, `+Rp`, `⇄ Rp`), rute `A → B`, teks nama Kantong, ikon, dan label badge selalu hadir bersama.
4. **Dynamic Font Scaling (`1.0x – 1.5x`):** `FittedBox(scaleDown)` pada Hero, `Expanded` + ellipsis pada baris list, nol fixed height yang memotong teks.
5. **Privasi Layar Android (`FLAG_SECURE`):** `MainActivity.kt` mengaktifkan `WindowManager.LayoutParams.FLAG_SECURE` sehingga pratinjau di Android Recent Apps kosong/terproteksi dan screenshot tak sah diblokir di level OS; `BiometricLockOverlay` melindungi akses saat cold start / auto-relock > 30 detik.
