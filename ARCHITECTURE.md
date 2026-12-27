# ARCHITECTURE.md — System & Software Architecture: Noe

> **Sumber Kebenaran:** Diturunkan persis dari `MASTER_SPEC.md` (LOCKED SPEC v2, 2026-12-22), `PRD.md`, dan `DESIGN.md`.
> **Skala Proyek:** Pemakaian Pribadi (Single-User, Android-Only, Offline-First, Sideload APK — tanpa backend server sendiri).

---

## 1. Baseline Tech Stack Terkunci

| Lapisan | Teknologi & Versi Terkunci | Peran Arsitektural |
| :--- | :--- | :--- |
| **SDK & UI Framework** | **Flutter 3.50.0** (**Dart 3.14.0**), Impeller Renderer, Android-Only | UI *Hybrid Dual-Surface* (6 Screen + 8 Modal/Overlay), animasi morphing kartu, seluruh logika foreground. |
| **State Management & DI** | `flutter_riverpod` | Manajemen state reaktif, DI repositori & use-case, `AsyncValue` / `UiState<T>`. |
| **Navigasi & Deep-Link** | `go_router` | Routing deklaratif 3 tab utama (`StatefulShellRoute`) + sub-screen (`Onboarding`, `Inbox`, `Settings`) + konsumsi launch intent notifikasi Android. |
| **Database Utama (Flutter)** | **SQLite** via `drift` + `sqlite3_flutter_libs` (`noe_main.db`) | Buku besar utama 10 tabel, `PRAGMA foreign_keys = ON`, `WAL` mode. **Eksklusif diakses Flutter/Dart.** |
| **Native Background Layer** | Custom **Kotlin** (`android/`) — `NotificationListenerService`, `BootReceiver`, `WorkManager` | Intersepsi notifikasi real-time **tanpa menyalakan Flutter Engine**, filter RAM, masking sensitif, regex engine ringan (termasuk Kantong & valas), notifikasi lokal. |
| **Database Staging (Kotlin)** | Android Native `SQLiteOpenHelper` (`noe_staging.db`) + `rules_snapshot.json` | Antrean staging background & snapshot aturan read-only. **Eksklusif diakses Kotlin.** |
| **Komunikasi Native ↔ Dart** | `MethodChannel` (`com.noe.app/native_bridge`) + `EventChannel` (`com.noe.app/staging_events`) | Jalur terpisah untuk drain `parsed_ready`, manajemen `parse_failed`, rebuild snapshot, SAF CSV, dan konsumsi launch intent. |
| **Penyimpanan Kredensial** | `flutter_secure_storage` (Android Keystore) | Penyimpanan terenkripsi Gemini API Key (dilarang di SQLite, `.env`, atau hardcode). |
| **AI Summarizer Client** | `package:http` (REST langsung ke Gemini API Free Tier) | Panggilan *on-demand* khusus `AnonymizedSummaryPayload`, timeout 15 detik, cache hash lokal. |
| **Ekspor CSV & Pindah PC** | Custom Kotlin **Android SAF** (`ACTION_CREATE_DOCUMENT`) + `share_plus` | CSV 15 kolom RFC 4180 + UTF-8 BOM (khusus `confirmed`) via `Downloads/Noe/` & Android Share Sheet. |
| **Keamanan Akses & Grafik** | `local_auth` (`biometricOnly: false`) + `FLAG_SECURE` + `fl_chart` | 1 toggle kunci mengikuti biometrik & PIN/Pola OS Android (10–16+), proteksi Recent Apps OS-level, dan grafik kategori/tren. |

---

## 2. Struktur Direktori (Clean Architecture & Separation of Concerns)

```text
noe/
├── android/app/src/main/
│   ├── AndroidManifest.xml                  # NotificationListenerService, BootReceiver, allowBackup="false"
│   └── kotlin/com/noe/app/
│       ├── MainActivity.kt                  # MethodChannel, EventChannel, pending launch intent, FLAG_SECURE
│       ├── bridge/
│       │   ├── NoeMethodChannelHandler.kt   # 10 kontrak method JSON seragam (com.noe.app/native_bridge)
│       │   ├── StagingEventStream.kt        # EventChannel (com.noe.app/staging_events) saat Flutter foreground
│       │   └── SafCsvExportHelper.kt        # Android SAF ACTION_CREATE_DOCUMENT + UTF-8 BOM writer
│       ├── listener/
│       │   ├── NoeNotificationListenerService.kt # Core listener (0% FlutterEngine, filter RAM allowlist)
│       │   ├── NotificationParserEngine.kt  # Regex evaluator + ekstraksi Kantong + ekstraksi valas offline
│       │   ├── SensitiveDataMasker.kt       # Sensor nomor kartu/rekening/OTP sebelum tulis staging DB
│       │   ├── LocalAlertNotifier.kt        # Local notification + PendingIntent (failed_parse / large_confirm / listener)
│       │   ├── BootReceiver.kt              # Re-schedule WorkManager setelah HP restart
│       │   └── ListenerHealthWorker.kt      # Cek berkala ikatan NotificationListenerService
│       └── storage/
│           ├── StagingDatabaseHelper.kt     # Pemilik tunggal noe_staging.db (5 status + auto-purge 7 hari)
│           └── RulesSnapshotStore.kt        # Baca/tulis atomik (.tmp -> rename) rules_snapshot.json
├── config/
│   └── app_config.json                      # Konfigurasi publik non-rahasia (GEMINI_BASE_URL, MODEL_ID)
└── lib/
    ├── main.dart                            # Bootstrap ProviderScope, Edge-to-Edge, App Lock Gate
    ├── app.dart                             # MaterialApp.router + NoeThemeTokens ThemeExtension
    ├── core/
    │   ├── config/app_env.dart              # Pembaca --dart-define-from-file
    │   ├── router/app_router.dart           # go_router + consumeLaunchIntent post-auth handler
    │   ├── theme/
    │   │   ├── noe_theme_tokens.dart        # ThemeExtension<NoeThemeTokens> lengkap (11 brand + semantic dark)
    │   │   └── noe_typography.dart          # Plus Jakarta Sans + tabularFigures
    │   ├── utils/
    │   │   ├── currency_formatter.dart      # Format Rp / -Rp / +Rp / ⇄ Rp & tampilan valas pending
    │   │   └── hash_utils.dart              # SHA-256 kanonis & notification_hash
    │   └── state/
    │       ├── api_result.dart              # Wrapper seragam { success, message, data, errors }
    │       └── ui_state.dart                # Sealed class UiState<T> (Loading / Empty / Error / Data)
    ├── data/
    │   ├── database/
    │   │   ├── noe_database.dart            # Drift Database (noe_main.db — 10 tabel)
    │   │   ├── tables/                      # Definisi 10 tabel SQLite sesuai SCHEMA.md
    │   │   ├── daos/                        # TransactionDao, AccountDao, CategoryDao, RuleDao, ExportDao
    │   │   └── seed_presets.dart            # Seed 11 grup institusi + 11 preset source + kategori default
    │   ├── bridge/
    │   │   └── native_bridge_datasource.dart# Wrapper MethodChannel & EventChannel Kotlin
    │   ├── remote/
    │   │   └── gemini_api_client.dart       # REST client Google AI Studio (timeout 15s, header key)
    │   ├── security/
    │   │   ├── keystore_service.dart        # Wrapper flutter_secure_storage untuk Gemini API Key
    │   │   └── biometric_auth_service.dart  # Wrapper local_auth (biometricOnly: false)
    │   └── repositories/                    # Implementasi repositori domain
    ├── domain/
    │   ├── entities/                        # Immutable Dart models sesuai SCHEMA.md
    │   ├── repositories/                    # Abstract interfaces
    │   └── usecases/
    │       ├── sync_staging_usecase.dart    # Drain parsed_ready + pairing transfer (auto-confirm sisi-1) + auto-kategori
    │       ├── manage_failed_staging_usecase.dart # Fetch, resolve manual (commit main DB -> resolveFailedStaging), dismiss
    │       ├── rebuild_rules_snapshot_usecase.dart# Sinkronisasi rules_snapshot.json (termasuk owner_aliases & currency_regex)
    │       ├── generate_ai_summary_usecase.dart   # AnonymizerUseCase kanonis + hash cache + Gemini call
    │       ├── export_csv_usecase.dart      # Generator 15 kolom confirmed + deteksi outdated + SAF/Share log
    │       └── test_parser_rule_usecase.dart# Simulasi Rule Tester murni di memori
    └── presentation/
        ├── shell/
        │   ├── main_shell_screen.dart       # Host 3 tab + FloatingCapsuleNavBar auto-hide + BiometricLockOverlay
        │   └── widgets/floating_capsule_nav.dart
        ├── onboarding/                      # OnboardingScreen (3-step wizard sideload)
        ├── home/                            # HomeScreen + MonthSwitcher + NoeHeroHeader + EdgePeekingCardStack + Sheet
        ├── accounts/                        # AccountsScreen + Morph Controller + InstitutionNeonCard + AccountDetailSheet
        ├── analytics/                       # AnalyticsScreen + Charts + Transfer Table + GeminiSummaryCard
        ├── inbox/                           # InboxScreen (Perlu Konfirmasi & Gagal Catat)
        ├── settings/                        # SettingsScreen (Sumber, Parser Rules/Tester, CSV + Date Range, Keamanan & AI)
        └── modals/
            ├── large_amount_confirm_dialog.dart   # Konfirmasi expense besar + input kurs valas offline
            ├── transaction_form_sheet.dart        # Manual / Edit / Gagal Catat / Valas
            ├── add_edit_pocket_modal.dart         # CRUD & soft-delete Kantong + owner_aliases
            ├── parser_rule_form_modal.dart        # Form lengkap seluruh kolom parser_rules
            ├── restricted_settings_guide_modal.dart
            ├── category_manage_sheet.dart         # CRUD & soft-delete Kategori v1
            └── biometric_lock_overlay.dart
```

---

## 3. Peta Routing Halaman (`go_router`) & Alur Deep-Link Notifikasi

Kontrol akses ditangani oleh **`BiometricLockGate`** (wajib lolos autentikasi terlebih dahulu sebelum mengakses route atau intent apa pun bila `biometric_lock_enabled == true`) dan **`OnboardingGate`**:

| Jalur Route | Screen | Visibilitas Bottom Nav | Akses / Pemicu |
| :--- | :--- | :--- | :--- |
| `/onboarding` | `OnboardingScreen` | Tersembunyi | Otomatis saat `onboarding_completed != 'true'`. |
| `/analytics` | `AnalyticsScreen` *(Tab Kiri)* | Tampil (Auto-Hide) | Tab Kiri Floating Capsule atau tombol cepat `Ringkasan AI` (`?focus=ai`). |
| `/home` | `HomeScreen` *(Tab Tengah — Default)* | Tampil (Auto-Hide) | Route awal pasca-auth; mendukung `?accountGroupId=...` / `?accountId=...` dan Month Switcher internal. |
| `/accounts` | `AccountsScreen` *(Tab Kanan)* | Tampil (Auto-Hide) | Tab Kanan Floating Capsule atau ketuk `EdgePeekingCardStack` (`extra: { morph: true }`). |
| `/inbox` | `InboxScreen` | Tersembunyi | Ikon Lonceng Home, atau deep-link pasca-auth (`?tab=failed&stagingId=<id>` / `?tab=pending&txId=<id>`). |
| `/settings` | `SettingsScreen` | Tersembunyi | Ikon Pengaturan Home, atau tombol `Perbaiki` (`?section=sources\|rules\|csv\|security`). |

### Alur Pasti Penanganan Ketukan Notifikasi Android (`consumeLaunchIntent`)
1. `LocalAlertNotifier.kt` menaruh extra pada `PendingIntent`: `action` (`"open_failed_parse"` | `"open_large_confirm"` | `"open_listener_settings"`), `stagingId`, dan `notificationHash`.
2. Saat Owner mengetuk notifikasi (baik *cold start* maupun *warm resume* via `onNewIntent`), `MainActivity.kt` menyimpan pending intent di memori.
3. Flutter menampilkan `BiometricLockOverlay` terlebih dahulu (jika kunci aktif). **Tidak pernah ada bypass autentikasi.**
4. Sesaat setelah Owner **lolos verifikasi Biometrik/PIN**, `AppRouter` memanggil `consumeLaunchIntent()`:
   - Jika `action == "open_failed_parse"`: navigasi ke `/inbox?tab=failed&stagingId=<id>`. `InboxScreen` memuat `getFailedStaging()` dan **otomatis membuka `TransactionFormSheet(failedItem: item)`** untuk `stagingId` tersebut (jika item sudah selesai/diabaikan sebelumnya, tetap di `/inbox?tab=failed` tanpa error).
   - Jika `action == "open_large_confirm"`: jalankan `SyncStagingUseCase` di `/home`, lalu buka `LargeAmountConfirmDialog` untuk transaksi terkait.
   - Jika `action == "open_listener_settings"`: navigasi ke `/settings?section=sources`.

---

## 4. Alur Data, Batas Sistem & Blueprint Integrasi

### 4.1 Batas Proses: Drain `parsed_ready` vs Manajemen `parse_failed` (Terpisah)
- **Kotlin** tidak pernah membuka `noe_main.db`; **Flutter** tidak pernah membuka `noe_staging.db` langsung.
- **`getPendingStaging` HANYA mengambil `parse_status = 'parsed_ready'`** untuk di-drain ke `noe_main.db` dan di-ACK lewat `ackDrained`.
- **Item `parse_failed` TIDAK di-drain ke `noe_main.db`** sebelum diinput manual; ia tetap di `noe_staging.db` dan dikelola lewat `getFailedStaging`, `resolveFailedStaging` (`resolved_manual`), dan `dismissFailedStaging` (`dismissed`).

```mermaid
sequenceDiagram
    participant OS as Android NotificationManager
    participant K as Kotlin Listener + noe_staging.db
    participant B as MethodChannel / EventChannel
    participant F as Flutter UseCases
    participant DB as noe_main.db (Drift)

    OS->>K: onNotificationPosted(sbn)
    K->>K: RAM Allowlist + Buang Promo/OTP + Masking
    K->>K: Parse via rules_snapshot.json (Kantong & Valas)
    alt Gagal parse (berindikasi transaksi)
        K->>K: INSERT parse_failed ke noe_staging.db
        K-->>OS: Kirim Local Notification (action=open_failed_parse)
        K-->>B: EventChannel staging_inserted (parse_failed)
    else Berhasil parse
        K->>K: INSERT parsed_ready ke noe_staging.db
        opt (expense & amount >= threshold) ATAU valas
            K-->>OS: Kirim Local Notification (action=open_large_confirm)
        end
        K-->>B: EventChannel staging_inserted (parsed_ready)
    end

    Note over F: Jalur 1 — Drain Otomatis (khusus parsed_ready)
    F->>B: invoke("getPendingStaging")
    B->>K: SELECT WHERE parse_status = 'parsed_ready'
    K-->>F: { success: true, data: { items: [...] } }
    F->>DB: BEGIN TRANSACTION
    F->>DB: INSERT OR IGNORE (UNIQUE notification_hash) + Pairing Transfer <= 2 mnt (auto-confirm sisi-1) + Auto-Category(kind) + Update last_confirmed_ledger_mutated_at
    F->>DB: COMMIT
    F->>B: invoke("ackDrained", { ids: [...], purgeDays: 7 })
    B->>K: UPDATE parse_status='drained', drained_at=now + Purge terminal > 7 hari

    Note over F: Jalur 2 — Pemulihan Gagal Catat (khusus parse_failed)
    F->>B: invoke("getFailedStaging")
    K-->>F: { success: true, data: { items: [...] } }
    Note over F: Owner lengkapi form & klik Simpan
    F->>DB: COMMIT transaksi manual (source_type='manual_from_failed_parse', notification_hash)
    F->>B: invoke("resolveFailedStaging", { stagingId, purgeDays: 7 })
    B->>K: UPDATE parse_status='resolved_manual', resolved_at=now + Purge > 7 hari
```

#### Aturan Pairing Transfer 2 Sisi & Valas Offline di `SyncStagingUseCase`
1. **Status Awal Saat Drain:**
   - `currency_code != 'IDR'` (valas offline, `parsed_amount_idr` boleh `NULL`): selalu `status = 'pending_confirmation'`, `amount = parsed_amount_idr` (`NULL` bila tidak ada nilai IDR).
   - `type == 'expense'` IDR dengan `amount >= large_amount_threshold_idr`: `status = 'pending_confirmation'`.
   - `type == 'expense'` IDR `< threshold`, serta seluruh `income` & `transfer` IDR: `status = 'confirmed'`.
2. **Pairing Transfer 2 Sisi (`<= 2 menit`):**
   - Jika item masuk bertipe `income` (uang masuk) atau `transfer` dan ditemukan transaksi `expense`/`transfer` IDR pada `account_id` berbeda dengan `amount` identik dalam selisih waktu `|t2 - t1| <= 120.000 ms` dan `paired_notification_hash IS NULL`:
   - Gabungkan keduanya menjadi **1 baris `type = 'transfer'`, `status = 'confirmed'`** (mengisi `destination_account_id`, `paired_notification_hash`, mengosongkan `category_id`, dan **membatalkan status `pending_confirmation`** bila sisi-1 sebelumnya tertahan sebagai nominal besar).
3. **Auto-Kategori:** Untuk `expense` dan `income`, cari di `merchant_category_rules` dengan filter **`kind == transaction.type`** dan kategori aktif (`is_archived = 0`).

### 4.2 Blueprint Integrasi Pihak Ketiga 1: Gemini API (Google AI Studio Free Tier)
- **Endpoint:** `POST {GEMINI_BASE_URL}/v1beta/models/{GEMINI_MODEL_ID}:generateContent` (default model: `gemini-2.5-flash`).
- **Autentikasi:** Header `x-goog-api-key` diambil saat runtime dari `KeystoreService` (`flutter_secure_storage`).
- **Hard Privacy Boundary — Kontrak JSON Kanonis Tunggal (`AnonymizedSummaryPayload`):**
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
  - Hanya mendukung 3 periode: `'weekly'`, `'monthly'`, `'yearly'`.
  - `expense_by_category_idr` wajib diurutkan berdasarkan nama kunci alfabetis sebelum `jsonEncode` & `SHA-256` agar `anonymized_payload_hash` di `ai_summaries` 100% deterministik.
  - Timeout HTTP: **15 detik**; cooldown tombol manual: **10 detik**.

### 4.3 Blueprint Integrasi Pihak Ketiga 2: Android SAF & Share Sheet (Ekspor CSV)
- **Cakupan & Kolom Final:** Hanya mengekspor baris `status = 'confirmed'` sesuai rentang (`yearly_archive`, `manual_range` via Date Range Picker `period_start`–`period_end`, atau `all`).
- **Header 15 Kolom (RFC 4180 + UTF-8 BOM `\uFEFF` + CRLF):**
  `id,occurred_date,occurred_time,type,status,amount_idr,currency_code,original_amount_minor,account_group,account_name,destination_account_name,category_name,merchant_name,note,source_type`
- **Opsi 1 — SAF (`delivery_method = 'saf'`):** `MethodChannel("saveCsvWithSaf")` membuka `Intent.ACTION_CREATE_DOCUMENT`, menulis bytes ke URI pilihan, lalu mencatat ke `csv_export_logs` dengan `file_uri = "content://..."`.
- **Opsi 2 — Share Sheet (`delivery_method = 'share_sheet'`):** Tulis sementara ke direktori cache privat aplikasi → panggil `Share.shareXFiles(...)` (`share_plus`) → hapus file cache setelah selesai → catat ke `csv_export_logs` dengan **`file_uri = NULL`**.
- **Deteksi Outdated:** `isOutdated = (last_confirmed_ledger_mutated_at > lastLog.exported_at) || (currentConfirmedRowCountInScope != lastLog.row_count)`.

---

## 5. Kontrak API, `MethodChannel` & `EventChannel` Standar

Seluruh respons dari **Kotlin `MethodChannel` (`com.noe.app/native_bridge`)** maupun wrapper **`GeminiApiClient`** wajib memakai amplop JSON seragam:

```json
{
  "success": true,
  "message": "Operasi berhasil.",
  "data": {},
  "errors": null
}
```

### 5.1 Kontrak Lengkap `MethodChannel` (`com.noe.app/native_bridge`)

| Method Name | Input Argument | `data` Saat Sukses | Kode Error Standar |
| :--- | :--- | :--- | :--- |
| `getPendingStaging` | `{ "limit": 100 }` | `{ "items": [StagingNotificationJson] }` *(khusus `parsed_ready`)* | `STAGING_DB_READ_ERROR` |
| `ackDrained` | `{ "ids": [1, 2], "purgeDays": 7 }` | `{ "updatedCount": 2, "purgedCount": 5 }` | `STAGING_DB_WRITE_ERROR` |
| `getFailedStaging` | `{ "limit": 100 }` | `{ "items": [StagingNotificationJson] }` *(khusus `parse_failed`, urut `posted_at DESC`)* | `STAGING_DB_READ_ERROR` |
| `resolveFailedStaging` | `{ "stagingId": 42, "purgeDays": 7 }` | `{ "updated": true, "purgedCount": 1 }` *(set `resolved_manual` + `resolved_at`)* | `STAGING_NOT_FOUND`, `STAGING_DB_WRITE_ERROR` |
| `dismissFailedStaging` | `{ "stagingId": 42, "purgeDays": 7 }` | `{ "updated": true, "purgedCount": 1 }` *(set `dismissed` + `resolved_at`)* | `STAGING_NOT_FOUND`, `STAGING_DB_WRITE_ERROR` |
| `syncRulesSnapshot` | `{ "snapshotJson": "{...}" }` | `{ "version": 12, "bytes": 4820 }` | `SNAPSHOT_IO_ERROR` |
| `getListenerHealth` | `{}` | `{ "permissionGranted": true, "serviceConnected": true, "batteryUnrestricted": true, "lastEventAt": 1797932400000 }` | `OS_CHECK_ERROR` |
| `saveCsvWithSaf` | `{ "fileName": "noe_archive_2026.csv", "csvContent": "..." }` | `{ "fileUri": "content://...", "bytesWritten": 18240 }` | `SAF_CANCELLED`, `SAF_WRITE_ERROR` |
| `openSystemSettings` | `{ "target": "notification_listener \| app_details \| battery" }` | `{ "opened": true }` | `INTENT_NOT_FOUND` |
| `consumeLaunchIntent` | `{}` | `{ "action": "open_failed_parse \| open_large_confirm \| open_listener_settings \| null", "stagingId": 42, "notificationHash": "..." }` | `INTENT_READ_ERROR` |

### 5.2 Kontrak Lengkap `EventChannel` (`com.noe.app/staging_events`)
Digunakan hanya saat Flutter berada di foreground (`EventSink != null`) agar UI ter-update instan tanpa polling:

```json
{
  "eventType": "staging_inserted",
  "parseStatus": "parsed_ready",
  "stagingId": 42,
  "packageName": "com.jago.digitalBanking",
  "timestamp": 1797932400000
}
```

- `eventType = "staging_inserted"`: bila `parseStatus == "parsed_ready"`, Flutter menjalankan `SyncStagingUseCase`; bila `parseStatus == "parse_failed"`, Flutter me-refresh counter badge Inbox & daftar `getFailedStaging()`.
- `eventType = "listener_health_changed"`: membawa tambahan field `"serviceConnected": true | false` untuk memperbarui banner status listener di `HomeScreen` dan `SettingsScreen` secara real-time.

---

## 6. Protokol State UI (`UiState<T>`)

Seluruh controller/provider screen memodelkan state dengan sealed class `UiState<T>`: `loading(previousData?)`, `empty(reason, ctaLabel)`, `data(value)`, `error(errorCode, userMessage, canRetry)`.

| Screen / Panel | Loading State | Empty State | Error State |
| :--- | :--- | :--- | :--- |
| **`HomeScreen`** | Skeleton 4 baris transaksi dalam White Sheet. | Ikon struk + `"Belum ada transaksi pada bulan ini"` + CTA `+ Catat Manual` / `Cari di Semua Bulan`. | Banner non-blocking `Listener Terputus` (`Perbaiki`) atau snackbar gagal baca lokal (`Muat Ulang`). |
| **`AccountsScreen`** | Skeleton 3 kartu radius `22dp`. | Panduan `"Belum ada institusi aktif"` + CTA `Tampilkan Semua (11)` / `+ Tambah Kantong`. | Kartu error + `Coba Lagi`. |
| **`AnalyticsScreen`** | Shimmer KPI & kotak chart. | `"Belum ada transaksi pada periode ini"`. | Fallback tanpa chart + `Muat Ulang`. |
| **`GeminiSummaryCard`** | 3 baris shimmer + `"Menyusun ringkasan dari agregat anonim..."`. | Badge `Belum digenerate` + tombol `Generate Ringkasan AI`. | Kotak `semantic.errorSurfaceDark` membedakan **Offline**, **API Key Kosong** (CTA ke Pengaturan), atau **HTTP 429** (CTA `Coba Lagi` / baca cache). |
| **`InboxScreen`** | Indikator loading ringan saat query `getFailedStaging` / pending. | `"Semua transaksi besar sudah dikonfirmasi"` / `"Nol kegagalan parser"`. | Pesan gagal membaca antrean + `Sinkronkan Ulang`. |
| **`SettingsScreen`** | Indikator proses pada tombol saat menulis SAF CSV / sync snapshot. | `"Belum ada riwayat ekspor CSV"` / `"Belum ada rule kustom"`. | Error validasi regex invalid / error SAF dibatalkan tanpa mengubah data. |

---

## 7. Mekanisme Konfigurasi Environment & Kredensial

1. **Kredensial Rahasia (Gemini API Key) — DILARANG di `.env` maupun source code:**
   - Dimasukkan Owner di `SettingsScreen → Keamanan & AI`, disimpan eksklusif di **Android Keystore (`flutter_secure_storage`)**.
2. **Konfigurasi Non-Rahasia Build-Time (`config/app_config.json` + `--dart-define-from-file`):**
   - Hanya parameter publik: `GEMINI_BASE_URL` (`https://generativelanguage.googleapis.com`), `GEMINI_MODEL_ID` (`gemini-2.5-flash`), `HTTP_TIMEOUT_SECONDS` (`15`), `APP_FLAVOR` (`dev` / `prod`).
   - `.gitignore` wajib memblokir `config/*.local.json`, `.env`, `*.jks`, dan `key.properties`.

---

## 8. Baseline Keamanan (Proporsional untuk Skala Pribadi)

1. **Autentikasi & Perlindungan Layar Lokal:**
   - 1 toggle `Kunci Aplikasi (Biometrik & PIN HP)` memakai `local_auth` (`biometricOnly: false`) yang bekerja stabil di seluruh Android 10–16+ mengikuti metode keamanan yang diaktifkan di OS Android (Sidik Jari, Face Recognition bila didukung OS, & fallback PIN/Pola/Password HP).
   - *Auto-relock* otomatis apabila aplikasi berada di background `> 30 detik`.
   - `WindowManager.LayoutParams.FLAG_SECURE` diaktifkan di `MainActivity.kt` agar pratinjau di Android Recent Apps kosong/terlindung dan screenshot tak sah diblokir OS.
2. **Minimisasi & Sanitasi Data Notifikasi:**
   - Package non-allowlist dan promo/OTP dibuang di RAM Kotlin (0 tulis disk).
   - `SensitiveDataMasker.kt` menyensor 4–16 digit OTP/nomor kartu/rekening sebelum menulis `noe_staging.db`.
   - Build `release` menonaktifkan seluruh log yang memuat teks notifikasi/transaksi.
3. **Proteksi Custom Regex & Integritas SQLite:**
   - Validasi kompilasi `RegExp` + batas panjang `<= 256 karakter` pada setiap pola regex `ParserRuleFormModal` (anti-ReDoS).
   - 100% parameterized queries (Drift & `SQLiteDatabase` selectionArgs).
4. **Pengendalian Kuota & Error Handling Gemini API:**
   - Cooldown 10 detik + cache hash deterministik; stack trace/error mentah tidak pernah bocor ke UI.
