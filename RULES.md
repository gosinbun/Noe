# RULES.md — Engineering Guardrails & AI Agent Rules: Noe

> **Sumber Kebenaran:** Mengikat seluruh implementasi kode berdasarkan `MASTER_SPEC.md` (v2), `PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`, dan `SCHEMA.md`.
> **Berlaku Untuk:** AI Agent IDE (Antigravity) dan pengembang pada proyek **Noe** (**Flutter 3.50.0 / Dart 3.14.0 + Custom Kotlin Android**).

---

## 1. Aturan Penegakan Stack & Otoritas Spesifikasi

1. **Hierarki Kebenaran:** Semua keputusan teknis wajib merujuk ke `MASTER_SPEC.md` (v2) dan 4 dokumen turunannya (`PRD.md`, `DESIGN.md`, `ARCHITECTURE.md`, `SCHEMA.md`). Bila ada perbedaan minor antara prototype awal `index.html` dengan `DESIGN.md` revisi (misal hit-target `48dp` atau 11 grup institusi), **`DESIGN.md` revisi yang berlaku otoritatif untuk Flutter**.
2. **SDK Terkunci:** Proyek menggunakan **Flutter 3.50.0 (Dart 3.14.0)** yang sudah terpasang lokal. **DILARANG** menjalankan `flutter upgrade` global agar tidak merusak proyek Flutter lain di mesin yang sama.
3. **Target Eksklusif Android:** Jangan membuat kode boilerplate/kondisional untuk iOS, Web, macOS, Windows, atau Linux.
4. **Larangan Plugin Listener Pihak Ketiga:** **DILARANG** memasang plugin `pub.dev` untuk `NotificationListenerService`. Seluruh listener, masker, dan parser background wajib ditulis dalam **Kotlin murni** di `android/app/src/main/kotlin/com/noe/app/`.
5. **Isolasi Keras 2 Database & Jalur Channel:**
   - Kode **Kotlin** dilarang membuka atau menyentuh `noe_main.db`.
   - Kode **Flutter/Dart** dilarang membuka `noe_staging.db` langsung; drain `parsed_ready` wajib lewat `getPendingStaging` / `ackDrained`, dan manajemen `parse_failed` wajib lewat `getFailedStaging` / `resolveFailedStaging` / `dismissFailedStaging` di `MethodChannel("com.noe.app/native_bridge")` (plus listener ringan `EventChannel("com.noe.app/staging_events")`).
   - `NoeNotificationListenerService` **dilarang keras** membuat atau membangunkan `FlutterEngine` / `DartExecutor` saat notifikasi masuk di background.

---

## 2. Batas Ukuran File & Prinsip Single-Responsibility

| Jenis File / Unit | Batas Maksimal | Aturan Pemecahan (Single-Responsibility) |
| :--- | :--- | :--- |
| **Screen / Widget Flutter** (`lib/presentation/**`) | **≤ 250 baris / file** | Pisahkan bagian UI berulang atau section kompleks (`NoeHeroHeader`, `EdgePeekingCardStack`, `InstitutionNeonCard`, `GeminiSummaryCard`, modal) menjadi file widget tersendiri. |
| **UseCase / Repository / Controller / DAO** (`lib/domain/**`, `lib/data/**`) | **≤ 200 baris / file** | 1 class = 1 tanggung jawab bisnis yang terukur dan mudah di-unit-test. |
| **Kotlin Native Class** (`android/.../kotlin/com/noe/app/**`) | **≤ 200 baris / file** | Pisahkan listener, masker, parser engine, staging DB helper, snapshot store, dan SAF helper ke class terpisah sesuai `ARCHITECTURE.md`. |
| **Fungsi / Method** (Dart & Kotlin) | **≤ 50 baris / method** | Ekstrak helper murni bila logika bercabang lebih dari 2 tingkat indentasi. |
| **Pemisahan Layer UI** | **0 logika bisnis di `build()`** | Method `build()` widget dilarang menjalankan query Drift, HTTP request, parsing regex, atau agregasi langsung; konsumsi state dari Riverpod provider. |

---

## 3. Kriteria Penolakan Keras (Hard Reject — Zero Tolerance)

Kode **wajib ditolak / direvisi** jika melanggar salah satu poin berikut:

1. **Ketat Tipe Data (Dart & Kotlin):**
   - **Dilarang** memakai tipe `dynamic` di seluruh kode domain, data, dan presentation (kecuali pada titik deserialisasi batas `MethodChannel` / `jsonDecode` yang langsung divalidasi menjadi DTO bertipe kuat).
   - **Dilarang** memakai `double` atau `float` untuk nominal IDR maupun minor unit valas — wajib `int` / `int?` (Dart) atau `Long` / `Long?` (Kotlin). (`int?` khusus `TransactionModel.amountIdr` untuk valas `pending_confirmation` sebelum dikonfirmasi; `double?` hanya diizinkan untuk angka rasio statistik seperti `expenseChangePctVsPrevPeriod`).
   - **Dilarang** mengabaikan warning lint (`dart analyze` wajib **0 errors, 0 warnings**).
2. **Integritas Design System (`DESIGN.md`):**
   - **Dilarang keras** menuliskan `Color(0xFF...)` secara inline/hardcoded di luar `lib/core/theme/noe_theme_tokens.dart` — termasuk warna dialog, banner error gelap, chart palette, dan 11 warna institusi (semua sudah terdaftar di `NoeThemeTokens`).
   - **Dilarang** melanggar aturan nominal monokrom (tidak boleh memberi warna hijau pastel pada pemasukan; wajib format seragam `-Rp`, `+Rp`, `⇄ Rp` dengan `FontFeature.tabularFigures()`).
   - **Dilarang** menggunakan teks putih pada 11 kartu institusi cerah (wajib `#0B1218` WCAG AAA).
   - **Dilarang** menempatkan `BackdropFilter` di dalam item `ListView` / `SliverList` yang dapat di-scroll.
   - **Dilarang** membuat tombol/ikon/chip/aksi tabel interaktif dengan area sentuh efektif `< 48×48dp` (gunakan `ConstrainedBox(minWidth: 48, minHeight: 48)` atau `MaterialTapTargetSize.padded`) atau melupakan bottom spacer `96dp + viewPadding.bottom` pada 3 tab utama.
3. **Nol Placeholder & Nol Kode Terpotong:**
   - **Dilarang** meninggalkan `// TODO`, `// ...`, `UnimplementedError()`, atau layar/tombol kosong bertuliskan `"coming soon"`.
4. **Nol Tulis Disk untuk Promo/OTP:**
   - Notifikasi di luar *allowlist* aktif atau cocok aturan `ignore_promo` wajib berhenti di RAM Kotlin — melanggar ini adalah cacat privasi berat.

---

## 4. Aturan Defensive Coding (Dart & Kotlin)

1. **Error Handling Wajib (`try-catch` Terstruktur):**
   - Seluruh pemanggilan `MethodChannel`, `EventChannel`, `GeminiApiClient` (HTTP), `BiometricAuthService`, `KeystoreService`, operasi SAF/Share Sheet, serta evaluasi `RegExp` custom rule **wajib** dibungkus `try-catch` spesifik (`PlatformException`, `TimeoutException`, `SocketException`, `FormatException`) dan dikembalikan sebagai `ApiResult<T>` terstruktur.
   - Seluruh panggilan HTTP ke Gemini API wajib menyertakan `timeout(Duration(seconds: 15))`.
2. **Nol URL & Konfigurasi Hardcoded:**
   - Base URL Gemini dan ID model wajib dibaca dari `AppEnv` (`--dart-define-from-file=config/app_config.json`), bukan string URL literal di dalam repository/client.
3. **Null-Safety Ketat (Anti Bang Operator):**
   - **Dilarang** menggunakan operator `!` (Dart) atau `!!` (Kotlin) pada nilai nullable dari database (`amountIdr`, `fileUri`, dll.), hasil regex, JSON, atau `MethodChannel`. Gunakan null-aware (`?.`, `??`), pattern matching Dart 3, atau early return eksplisit.
4. **Validasi Input Ketat:**
   - Form transaksi & konfirmasi valas: tolak konfirmasi/simpan transaksi `confirmed` jika `amountIdr == null || amountIdr <= 0`, tolak `merchantName.trim().length < 2`, dan pada `type == transfer` tolak `accountId == destinationAccountId`.
   - Form `ParserRuleFormModal`: wajib uji kompilasi `RegExp` untuk setiap pola non-kosong (`match_title_pattern`, `match_body_pattern`, `amount_regex`, `currency_regex`, `merchant_regex`, `pocket_regex`) dan batasi panjang masing-masing pola `<= 256 karakter` sebelum menyimpan.
   - Seluruh query SQLite wajib menggunakan parameterized API (Drift / `SQLiteDatabase` selectionArgs) — **nol** interpolasi string SQL.
5. **Atomisitas Drain, Resolve & Snapshot:**
   - `SyncStagingUseCase` wajib menjalankan `INSERT OR IGNORE` di dalam satu transaksi Drift `noe_main.db` dan **hanya** memanggil `ackDrained(ids)` setelah transaksi berhasil *commit*.
   - `ManageFailedStagingUseCase` wajib commit transaksi manual ke `noe_main.db` terlebih dahulu sebelum memanggil `resolveFailedStaging(stagingId)`.
   - `RulesSnapshotStore.kt` wajib menulis ke file sementara (`rules_snapshot.json.tmp`) lalu `renameTo`.

---

## 5. Keamanan & Perlindungan Data (Skala Pemakaian Pribadi)

1. **Larangan Mutlak Eksposur Rahasia:**
   - Gemini API Key **dilarang keras** berada di source code, file `.env`, `config/app_config.json`, `SharedPreferences`, ataupun tabel SQLite `app_settings`. Wajib dikelola eksklusif lewat `KeystoreService` (`flutter_secure_storage` / Android Keystore).
2. **Batas Privasi Gemini API Free Tier:**
   - `GeminiApiClient` hanya boleh menerima parameter bertipe `AnonymizedSummaryPayload`. Unit test wajib membuktikan bahwa `toCanonicalMap()` tidak pernah memuat `merchant_name`, `note`, `title_masked`, `body_masked`, atau nama akun/rekening.
3. **Masking & Larangan Logging Data Sensitif:**
   - `SensitiveDataMasker.kt` wajib menyensor pola 4–16 digit OTP, nomor kartu, dan nomor rekening sebelum menulis ke `noe_staging.db`.
   - **Dilarang** mencetak isi notifikasi, API key, atau detail transaksi ke `print()`, `debugPrint()`, atau `android.util.Log` pada build `release`.
4. **Nol Kebocoran Error Internal ke UI:**
   - Stack trace Dart/Kotlin, pesan pengecualian SQLite mentah, atau body error mentah HTTP **tidak boleh** ditampilkan langsung ke pengguna. Selalu petakan ke pesan ramah bahasa Indonesia melalui kode error standar (`ARCHITECTURE.md` §5).
5. **Konfigurasi Manifest, Biometrik & Privasi Layar:**
   - `AndroidManifest.xml` wajib menyertakan `android:allowBackup="false"`.
   - `MainActivity.kt` wajib mengaktifkan `WindowManager.LayoutParams.FLAG_SECURE` untuk memproteksi Android Recent Apps & mencegah screenshot tak sah.
   - Deep-link notifikasi (`consumeLaunchIntent`) **wajib dieksekusi hanya setelah Owner lolos `BiometricLockGate`** (nol bypass).

---

## 6. Baseline Testing & Checklist QA Manual (Proporsional)

### 6.1 Unit Test Wajib (Logika Bisnis Inti)
Sebelum setiap *merge* atau build APK, seluruh pengujian otomatis berikut **wajib lulus 100%**:

| Target Pengujian | Framework | Skenario Minimum yang Wajib Diuji |
| :--- | :--- | :--- |
| **`NotificationParserEngine`, `SensitiveDataMasker` & `StagingDatabaseHelper`** (Kotlin) | **JUnit 4 (`junit:junit` + `kotlin.test`)** | 1. Ekstrak QRIS Bank Jago + nama Kantong (`Kantong Makan`) & fallback ke `Kantong Utama` bila Kantong absen.<br>2. Filter promo `com.shopee.id` (flash sale/voucher/paket) dibuang di RAM.<br>3. Masking OTP 6 digit & nomor kartu/rekening.<br>4. Ekstraksi valas offline (`USD 9.99` → `parsedCurrency='USD'`, `parsedOriginalMinor=999`, `parsedAmountIdr=null`) & gagal parse (`parse_failed`).<br>5. Siklus status staging: `parsed_ready → drained`, `parse_failed → resolved_manual / dismissed`, dan auto-purge 7 hari tidak menghapus `parse_failed`. |
| **`SyncStagingUseCase` & `ManageFailedStagingUseCase`** (Dart) | `package:test` | 1. Idempotency drain (`notification_hash` sama tidak menggandakan baris).<br>2. Cakupan threshold: `expense >= threshold` masuk `pending_confirmation`, sedangkan `income` & `transfer` IDR langsung `confirmed`.<br>3. Pairing transfer 2 sisi: sisi-1 `expense` (`pending_confirmation`) + sisi-2 `income` nominal sama beda akun dalam `<= 2 menit` otomatis dipromosikan menjadi `transfer` `confirmed`; `> 2 menit` tidak digabung.<br>4. Valas offline (`amountIdr == null`) berhasil di-insert sebagai `pending_confirmation` dan ditolak jika coba dikonfirmasi tanpa mengisi `amountIdr > 0`.<br>5. Auto-learn `merchant_category_rules` terpisah per `kind` (`expense` vs `income`) tanpa saling menimpa. |
| **`GenerateAiSummaryUseCase` & `AnonymizedSummaryPayload`** (Dart) | `package:test` | 1. Output `toCanonicalMap()` 100% bebas PII dan urutan key kategori deterministik.<br>2. Perhitungan `expense_change_pct_vs_prev_period` (termasuk `null` saat periode sebelumnya 0).<br>3. *Cache hit* saat hash sama memanggil mock HTTP client `0` kali.<br>4. Penanganan error Offline, API Key kosong, dan HTTP `429`. |
| **`ExportCsvUseCase` & `CurrencyFormatter`** (Dart) | `package:test` | 1. Output CSV 15 kolom memiliki prefix UTF-8 BOM `\uFEFF`, quote-escape RFC 4180, hanya menyertakan status `confirmed`, dan mencatat `delivery_method` (`saf` vs `share_sheet` dengan `fileUri == null`).<br>2. Deteksi outdated `last_confirmed_ledger_mutated_at` menangkap edit backdated & hard-delete, tetapi tidak false-positive saat menolak transaksi promo.<br>3. Konsistensi format `-Rp`, `+Rp`, `⇄ Rp`, serta tampilan valas pending (`USD 9.99`). |

**Gerbang Perintah Wajib Sebelum Build APK:**
```powershell
dart analyze
flutter test
cd android; .\gradlew.bat testDebugUnitTest
```

### 6.2 Checklist QA Manual di Perangkat Android Sebelum Rilis APK Pribadi
- [ ] **Onboarding Sideload & Izin:** Install APK di HP Android target → 3 langkah `OnboardingScreen` & `RestrictedSettingsGuideModal` berjalan jelas, status listener berubah `Aktif`.
- [ ] **Auto-Capture Background:** Tutup paksa (swipe away) Noe → kirim notifikasi uji bank/e-wallet normal → buka Noe → transaksi langsung muncul tanpa lag dan nol duplikasi.
- [ ] **Pop-up Nominal Besar, Pairing Transfer & Valas:** Uji `expense >= Rp 500.000` (muncul `LargeAmountConfirmDialog`), uji transfer 2 sisi nominal besar `<= 2 menit` (otomatis tergabung jadi `transfer` `confirmed` tanpa pop-up), dan uji valas `USD 9.99` (wajib isi nominal IDR akhir sebelum bisa dikonfirmasi).
- [ ] **Notif Gagal Catat + Auth Gate:** Picu notifikasi `parse_failed` → ketuk notifikasi Android → **wajib lolos verifikasi Biometrik/PIN terlebih dahulu** → `InboxScreen` otomatis membuka `TransactionFormSheet` berisi pratinjau teks masked → simpan mengubah status ke `resolved_manual`.
- [ ] **11 Institusi, Multi-Kantong Jago & CRUD Kategori:** Cek filter default institusi aktif + toggle *Tampilkan semua (11)*, tambah/edit/arsip Kantong Jago + `owner_aliases`, dan tambah/edit/arsip kategori non-sistem.
- [ ] **Home Month Switcher, Morphing & Auto-Hide Nav:** Ganti bulan di Top Bar Home (Hero & Sheet sinkron + uji *Cari di semua bulan*), uji `360dp` (angka `Rp 125.000.000` tidak bertabrakan dengan 3 kartu mengintip), animasi menjabar Home → Akun, auto-hide capsule nav + touch target `>= 48dp` aman dari 3-button nav Android.
- [ ] **Gemini AI & Offline Mode:** Uji offline (error ramah), uji online Generate Ringkasan AI (payload kanonis anonim), lalu klik ulang memakai cache lokal (0 kuota).
- [ ] **Ekspor CSV (Tahunan & Date Range) ke PC:** Uji ekspor via SAF (`Downloads/Noe/`) dan Share Sheet/Quick Share → buka `.csv` 15 kolom di Microsoft Excel Windows → pastikan UTF-8/Rupiah rapi, hanya `confirmed`, data SQLite utuh, dan hapus 1 transaksi memicu status `Outdated`.
- [ ] **Biometrik OS & `FLAG_SECURE`:** Uji 1 toggle `Kunci Aplikasi (Biometrik & PIN HP)` mengikuti pengaturan OS (Sidik Jari/Face/PIN), auto-relock > 30 detik, serta pastikan Recent Apps kosong & screenshot terblokir (`FLAG_SECURE`).
