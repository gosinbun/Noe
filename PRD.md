# PRD.md — Product Requirements Document: Noe

> **Sumber Kebenaran:** Diturunkan langsung dari `MASTER_SPEC.md` (LOCKED SPEC v2, 2026-12-22).
> **Nama Aplikasi:** Noe
> **Platform Target:** Android-Only (Android 10–16+ / API 29–36+, Sideload APK Pribadi)
> **Tech Stack Terkunci:** Flutter 3.50.0 (Dart 3.14.0) + Custom Kotlin `NotificationListenerService` + SQLite 2-Layer (`noe_staging.db` & `noe_main.db`) + Android Keystore + Gemini API (Google AI Studio Free Tier) + Android SAF & Share Sheet + `local_auth` & `FLAG_SECURE`.

---

## 1. Ringkasan Eksekutif & Cakupan

### 1.1 Tujuan Produk
**Noe** adalah aplikasi pencatat keuangan pribadi *offline-first* khusus Android yang menangkap transaksi secara otomatis dari notifikasi bank dan e-wallet Indonesia secara real-time di background tanpa membebani baterai, memisahkan secara tegas antara **Pengeluaran**, **Perpindahan Uang (Transfer)**, dan **Pemasukan**, mendukung rincian per **Kantong/Sub-Akun** (seperti Bank Jago) sekaligus ringkasan total institusi, serta menyediakan **AI Summarizer anonim** (Gemini Free Tier) dan **Arsip CSV tahunan** yang mudah dipindahkan ke PC.

### 1.2 Batasan Cakupan (In-Scope vs Out-of-Scope)
- **In-Scope:**
  - Pencatatan pasif otomatis via Android `NotificationListenerService` (Kotlin murni, tanpa menyalakan Flutter Engine di background).
  - Input manual untuk transaksi tunai (*cash*) dan pemulihan notifikasi gagal catat (`parse_failed`).
  - Pengelompokan hierarkis 2-level: **11 Grup Institusi Independen** (`account_groups`) → **Kantong/Sub-Akun** (`accounts`) lengkap dengan CRUD tambah/edit/arsip Kantong, manajemen Kategori v1, dan pengaturan `owner_aliases`.
  - Pemilih bulan (Month Switcher) pada Home yang menyinkronkan angka Hero dan daftar transaksi (plus opsi pencarian lintas semua bulan).
  - Pop-up konfirmasi saat membuka aplikasi untuk transaksi `expense` nominal besar dan seluruh transaksi valas offline (`currency_code != 'IDR'`).
  - Arsip CSV tahunan & rentang tanggal kustom ke PC (SAF + Share Sheet, 15 kolom, khusus `confirmed`) tanpa menghapus histori SQLite.
  - Ringkasan analisis *on-demand* via Gemini API Free Tier menggunakan `AnonymizedSummaryPayload` kanonis + cache lokal (`weekly`, `monthly`, `yearly`).
  - Penguncian aplikasi menggunakan `local_auth` (mengikuti pengaturan biometrik & PIN/Pola perangkat Android) + proteksi `FLAG_SECURE` di Android Recent Apps.
- **Out-of-Scope:**
  - Bukan aplikasi m-banking/dompet digital (tidak membaca saldo rekening asli, tidak mengirim/menerima dana, tidak terhubung ke API BI-SNAP/bank).
  - Tidak ada sistem multi-user, login akun, backend server, cloud sync, ataupun rilis komersial Google Play Store.
  - Tidak menggunakan LLM/AI sebagai pembaca notifikasi per transaksi.
  - Tidak mendukung iOS, Web, atau Desktop.

### 1.3 Peran Pengguna & Matriks Akses
Karena **Noe** dirancang 100% untuk **pemakaian pribadi (single-user)** tanpa server, hanya terdapat 1 peran pengguna manusia dan 1 aktor sistem latar belakang lokal:

| Aktor | Deskripsi | Hak Akses Data & Fitur | Batasan Keamanan |
| :--- | :--- | :--- | :--- |
| **Owner (Pemilik Perangkat)** | Satu-satunya pengguna aplikasi Noe di HP Android pribadinya. | Akses penuh ke seluruh 6 screen (`Onboarding`, `Home`, `Akun & Kantong`, `Analisis & AI`, `Antrean/Inbox`, `Pengaturan`), CRUD transaksi/kantong/kategori/parser rule, konfirmasi nominal besar/valas, ekspor CSV, dan trigger AI Summarizer. | Wajib lolos verifikasi Android `BiometricPrompt` via `local_auth` (Sidik Jari / Face Recognition bila diaktifkan di OS / PIN HP) saat membuka aplikasi jika kunci aktif. |
| **Background Listener Service (Kotlin)** | Komponen sistem Android (`NoeNotificationListenerService`) yang berjalan pasif di latar belakang. | Baca notifikasi masuk di memori RAM, baca `rules_snapshot.json` (read-only), tulis/baca `noe_staging.db`, kirim Android Local Notification, dan emit sinyal ringan di `com.noe.app/staging_events` bila Flutter foreground. | Dilarang menyentuh `noe_main.db`, dilarang mengakses jaringan internet, dilarang menyimpan notifikasi di luar *allowlist* atau promo/OTP ke disk. |

---

## 2. Rincian Kebutuhan Fungsional & Alur Perjalanan Pengguna

### 2.1 Daftar Kebutuhan Fungsional

| ID | Modul | Kebutuhan Fungsional | Kriteria Penerimaan (Acceptance Criteria) |
| :--- | :--- | :--- | :--- |
| **FR-01** | Onboarding & Izin Sideload | `OnboardingScreen` 3 langkah memandu Owner mengaktifkan `Notification Access`, membuka **Restricted Settings** (Android 13–15+), menonaktifkan *Battery Optimization* OEM, serta memilih sumber bank/e-wallet awal & `global_owner_aliases`. | Status listener terdeteksi akurat via `getListenerHealth`; `RestrictedSettingsGuideModal` selalu tersedia ulang di Pengaturan jika izin terputus. |
| **FR-02** | Auto-Capture & Filter RAM | Menangkap notifikasi real-time dari 11 preset sumber pada **11 grup institusi independen** (**Bank Jago, GoPay, BCA [BCA mobile & myBCA], OVO, Shopee [ShopeePay & SPayLater], Mandiri, BRI, BNI, SeaBank, DANA, Tunai**) sesuai allowlist aktif. | Notifikasi non-allowlist dan promo/OTP (`ignore_promo`) dibuang di RAM Kotlin (0 baris DB); angka sensitif (rekening/kartu/OTP) di-masking sebelum masuk `noe_staging.db`. |
| **FR-03** | Klasifikasi 3 Arus Kas & Pairing Transfer 2 Sisi | Memisahkan **Pengeluaran (`expense`)**, **Perpindahan Uang (`transfer`)**, dan **Pemasukan (`income`)**, memanfaatkan `global_owner_aliases` + `accounts.owner_aliases`, serta memasangkan notifikasi transfer 2 sisi (`<= 2 menit`). | Transfer tidak menambah total pengeluaran; jika sisi-1 debit keluar (termasuk yang awalnya masuk `expense` berstatus `pending_confirmation`) mendapat sisi-2 kredit masuk nominal sama dari akun berbeda dalam `<= 2 menit`, keduanya otomatis digabung dan dipromosikan menjadi `transfer` berstatus **`confirmed`**. |
| **FR-04** | 11 Institusi, Multi-Kantong & Filter Tampilan | Memetakan 1 atau beberapa package ke 11 grup institusi (`account_groups`) dan sub-akun/Kantong (`accounts`) dengan CRUD tambah/edit/arsip (soft-delete) Kantong via `AddEditPocketModal`. | `AccountsScreen` secara default menampilkan institusi aktif (sumber aktif, punya transaksi, atau `Tunai`) + toggle *"Tampilkan semua (11)"*; mengetuk kartu menampilkan rincian per Kantong; bila teks notifikasi tidak menyebut Kantong, otomatis jatuh ke `default_account_id`. |
| **FR-05** | Konfirmasi Nominal Besar (`expense`) & Valas Offline | Menahan transaksi **`expense` dengan `amount >= ambang_nominal_besar`** (default Rp 500.000) dan **seluruh transaksi valas (`currency_code != 'IDR'`)** pada status `pending_confirmation` (`income` & `transfer` IDR langsung `confirmed`). | Transaksi valas offline tanpa nilai IDR berhasil disimpan ke `transactions` dengan `amount = NULL` & `original_amount_minor > 0`; `LargeAmountConfirmDialog` & `TransactionFormSheet` menampilkan info valas dan mewajibkan input **Nominal IDR Akhir (`> 0`)** sebelum dapat diubah ke `confirmed`. |
| **FR-06** | Siklus Hidup Gagal Catat (`parse_failed`) | Menyimpan notifikasi berindikasi transaksi yang gagal diekstrak ke `noe_staging.db` (`parse_failed`) dan mengirim notifikasi lokal Android; dikelola terpisah dari drain `parsed_ready` via `getFailedStaging`, `resolveFailedStaging`, dan `dismissFailedStaging`. | Mengetuk notifikasi membuka Noe, dan **setelah lolos verifikasi Biometrik/PIN terlebih dahulu**, router mengonsumsi intent (`consumeLaunchIntent`) → `/inbox?tab=failed&stagingId=<id>` → membuka otomatis `TransactionFormSheet` berisi pratinjau teks masked; simpan sukses menandai status `resolved_manual` (atau `dismissed` bila diabaikan), auto-purge 7 hari. |
| **FR-07** | Home Month Switcher, Input Manual, Kategori & Auto-Learn | Menyediakan Month Switcher di Home (menyinkronkan Hero + daftar White Sheet + opsi pencarian lintas semua bulan), input manual tunai, CRUD Kategori v1 (`CategoryManageSheet`, proteksi `Lainnya`), serta auto-learn kategori merchant. | `merchant_category_rules` memetakan kategori unik per pasangan `(keyword_pattern, kind)` sehingga merchant yang sama dapat memiliki kategori berbeda untuk `expense` vs `income`. |
| **FR-08** | Custom Parser Rules, `owner_aliases` & Rule Tester | Menyediakan CRUD lengkap `parser_rules` (`ParserRuleFormModal` mencakup `match_title_pattern`, `match_body_pattern`, `amount_regex`, `currency_regex`, `merchant_regex`, `pocket_regex`, `target_account_id`, `priority`, `is_active`), input `global_owner_aliases` & `accounts.owner_aliases`, serta *Rule Tester* in-app. | Perubahan aturan/alias langsung me-rebuild `rules_snapshot.json` secara atomik (`.tmp → rename`) tanpa compile ulang APK; *Rule Tester* berjalan murni di memori tanpa menyentuh `transactions`. |
| **FR-09** | Gemini AI Summarizer (Free Tier Anonim) | Menyediakan tombol manual *Generate Ringkasan AI* pada `AnalyticsScreen` untuk periode `weekly`, `monthly`, dan `yearly` dengan cache hash lokal di `ai_summaries`. | Hanya mengirim JSON kanonis `AnonymizedSummaryPayload` (termasuk `expense_change_pct_vs_prev_period`, nol PII/merchant/note/rekening); *cache hit* memakai hasil lokal dengan 0 panggilan API. |
| **FR-10** | Arsip CSV Tahunan, Date Range & Pindah ke PC | Menyediakan pengingat arsip tahunan, pemilih cakupan termasuk **Date Range Picker (`period_start` – `period_end`)**, ekspor **khusus transaksi `confirmed`** berformat 15 kolom RFC 4180 + UTF-8 BOM via Android SAF & Share Sheet, serta deteksi perubahan pasca-ekspor. | Kedua jalur (`saf` & `share_sheet`) dicatat ke `csv_export_logs` (`delivery_method`, `file_uri` nullable untuk `share_sheet`); deteksi outdated menggunakan `last_confirmed_ledger_mutated_at` + verifikasi `row_count` (mendeteksi hard-delete & bebas false-positive promo ditolak); data SQLite tetap utuh. |
| **FR-11** | Kunci Biometrik, PIN HP & `FLAG_SECURE` | Mengunci aplikasi melalui 1 toggle `Kunci Aplikasi (Biometrik & PIN HP)` memakai `local_auth` (`biometricOnly: false`), auto-relock > 30 detik di background, dan `FLAG_SECURE` di `MainActivity.kt`. | Pemilihan Sidik Jari, Face Recognition (bila aktif di OS Android), dan fallback PIN/Pola HP mengikuti pengaturan keamanan sistem Android tanpa toggle Face terpisah; tampilan di Recent Apps & screenshot tak sah terproteksi `FLAG_SECURE`. |

### 2.2 Alur Perjalanan Pengguna (User Journeys)

#### Journey A — Pemasangan Awal & Aktivasi Listener (Sideload APK)
1. Owner memasang APK **Noe** di Android dan membuka aplikasi → diarahkan ke `OnboardingScreen`.
2. Langkah 1–2: Noe mendeteksi status listener via `getListenerHealth` → menampilkan panduan 3 langkah (`RestrictedSettingsGuideModal`: *Allow Restricted Settings* di App Info → *Notification Access* → baterai *Unrestricted*).
3. Langkah 3: Owner memilih bank/e-wallet aktif dari 11 grup institusi, mengisi `global_owner_aliases` (nama sendiri untuk deteksi transfer), dan opsional menambahkan Kantong Bank Jago.
4. Flutter menulis `rules_snapshot.json` → `OnboardingScreen` selesai → masuk ke `/home`.

#### Journey B — Pencatatan Otomatis: Normal, Nominal Besar, Pairing Transfer & Valas
1. Owner membayar kopi via QRIS Bank Jago Rp 42.000 (*Kantong Makan*) → Kotlin tulis `parsed_ready` → saat Noe dibuka/aktif, Flutter drain `getPendingStaging` → masuk `confirmed` di total pengeluaran bulan berjalan.
2. Owner membeli barang via BCA Rp 1.250.000 (`expense >= Rp 500.000`). Kotlin tulis `parsed_ready` dan kirim notif lokal. Saat Noe dibuka (setelah lolos Biometrik/PIN), muncul `LargeAmountConfirmDialog`.
3. Owner mentransfer Rp 1.500.000 dari BCA ke Bank Jago: jika sisi-1 sempat masuk sebagai `expense` `pending_confirmation`, begitu sisi-2 (uang masuk Jago Rp 1.500.000) hadir dalam `<= 2 menit`, `SyncStagingUseCase` otomatis menggabungkannya menjadi `transfer` **`confirmed`** (tanpa pop-up mengganggu).
4. Owner dikenai tagihan kartu debit valas `USD 9.99` (offline, tanpa nilai IDR): masuk `transactions` dengan `amount = NULL`, `original_amount_minor = 999`, `status = 'pending_confirmation'`. Di `LargeAmountConfirmDialog`, Owner mengisi nominal IDR aktual dari mutasi lalu klik *Konfirmasi*.

#### Journey C — Pemulihan Gagal Catat Notifikasi (`parse_failed`)
1. Bank mengubah format notifikasi sehingga regex gagal mengekstrak nominal/merchant, namun teks masih memuat sinyal transaksi.
2. Kotlin menulis event `parse_failed` (teks sudah di-masking) di `noe_staging.db` dan mengirim notifikasi lokal *"Gagal mencatat transaksi — ketuk untuk input manual"* dengan intent `action = "open_failed_parse"` + `stagingId`.
3. Owner mengetuk notifikasi → Noe terbuka → **setelah lolos verifikasi Biometrik/PIN terlebih dahulu**, router memanggil `consumeLaunchIntent()` → membuka `/inbox?tab=failed&stagingId=<id>` dan langsung menampilkan **`TransactionFormSheet`** berisi kotak pratinjau teks notifikasi yang di-masking.
4. Owner melengkapi data → klik *Simpan* → Flutter commit ke `noe_main.db` lalu memanggil `resolveFailedStaging(stagingId)` sehingga status di `noe_staging.db` berubah menjadi `resolved_manual` (auto-purge 7 hari).

#### Journey D — Ringkasan AI Anonim & Arsip CSV ke PC
1. Owner masuk Tab Kiri (`AnalyticsScreen`), memilih periode `Minggu` / `Bulan` / `Tahun`, dapat meninjau JSON kanonis `AnonymizedSummaryPayload`, lalu menekan **Generate Ringkasan AI**.
2. Noe menghitung `SHA-256` payload kanonis → jika *cache hit* di `ai_summaries`, langsung tampil lokal (0 kuota API); jika belum, kirim ke Gemini API pakai key dari Android Keystore dan simpan hasilnya.
3. Di `SettingsScreen → Arsip CSV`, Owner memilih cakupan (*Tahunan*, *Bulan Berjalan*, *Rentang Tanggal Kustom* via Date Range Picker, atau *Semua*), lalu menekan **Simpan CSV (SAF)** atau **Kirim ke PC (Share Sheet / Quick Share)**. Hanya transaksi `confirmed` diekspor (15 kolom) dan dicatat ke `csv_export_logs`, sementara data SQLite tetap utuh.

---

## 3. Kebutuhan Non-Fungsional (Skala Pemakaian Pribadi)

| Aspek | Target Proporsional untuk Noe | Rasional |
| :--- | :--- | :--- |
| **Skala Volume Data** | 1–20 transaksi/hari (~2.000–7.000 baris/tahun); ukuran `noe_main.db` < 2 MB per tahun. | Pemakaian pribadi single-user; tidak memerlukan sharding atau server backend. |
| **Performa UI & Query** | Cold start < 1,5 detik; query daftar & agregasi SQLite < 50 ms; animasi morphing kartu & scroll 60/120fps di Flutter Impeller. | Seluruh pembacaan data terjadi lokal tanpa latensi jaringan. |
| **Efisiensi Baterai & RAM Background** | `NoeNotificationListenerService` 100% Kotlin murni, **0 ms eksekusi Flutter Engine di background**, pemrosesan per notifikasi < 15 ms di RAM. | Hemat baterai dan meminimalkan risiko pembunuhan background oleh OEM (HyperOS/MIUI, ColorOS, OneUI). |
| **Reliabilitas & Integritas Data** | 100% fungsional saat offline (kecuali tombol opsional AI Summarizer); drain 2-fase idempoten terpisah untuk `parsed_ready` vs `parse_failed`; soft-delete (`ON DELETE RESTRICT`) untuk akun & kategori. | Mencegah `SQLITE_BUSY`, korupsi WAL lintas engine, data ganda saat crash, dan kehilangan histori. |
| **Retensi Data Staging** | Promo/OTP nol tulis DB; `drained`, `resolved_manual`, dan `dismissed` di `noe_staging.db` otomatis dihapus setelah 7 hari; `parse_failed` bertahan hingga ditangani Owner. | Menjaga privasi teks notifikasi dan mencegah bloat disk. |
| **Efisiensi Kuota AI** | Payload `AnonymizedSummaryPayload` ≤ 600 token per permintaan; *cache hit* deterministik sebelum memanggil jaringan; cooldown 10 detik. | Menjaga penggunaan sangat rendah pada **Google AI Studio Free Tier**. |

---

## 4. Kepatuhan Hukum & Regulasi (Kontekstual)

1. **UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi (UU PDP) & ToS Google AI Studio Free Tier:**
   - Pemrosesan data keuangan pribadi lokal masuk pengecualian pribadi/rumah tangga (Pasal 2 ayat (2) UU PDP).
   - Mitigasi ToS Google AI Studio Free Tier: **dilarang keras** mengirim teks notifikasi mentah, nama merchant, catatan, nomor/nama rekening, atau nama penerima ke Gemini API — hanya `AnonymizedSummaryPayload` agregat statistik yang boleh keluar.
2. **Kebijakan Teknis OS Android 10–16+ untuk Sideload APK:**
   - Mematuhi alur *Restricted Settings* (Android 13–15+) untuk `BIND_NOTIFICATION_LISTENER_SERVICE` dan menggunakan Android **SAF** (tanpa `MANAGE_EXTERNAL_STORAGE`).

*(Regulasi tidak berlaku: PP PSTE / PSE, Google Play Store Policy, BI PJP / BI-SNAP, OJK, PCI-DSS, GDPR, HIPAA.)*

---

## 5. Edge Case, Kondisi Gagal & Alur Fallback

| Skenario / Kondisi Gagal | Dampak Jika Tidak Ditangani | Aturan Penanganan & Alur Fallback Terkunci |
| :--- | :--- | :--- |
| **Promo/iklan/paket berisi `Rp`** (misal `com.shopee.id`) | Pengeluaran palsu atau spam notif gagal catat. | Aturan `ignore_promo` pada `priority` tertinggi membuang notifikasi di RAM Kotlin (0 tulis DB, 0 notif). |
| **OTP / chat / aplikasi non-keuangan** | Kebocoran kredensial sensitif ke disk. | Strict RAM allowlist + `SensitiveDataMasker.kt` menyensor 4–16 digit OTP/rekening/kartu sebelum tulis `noe_staging.db`. |
| **Callback berulang `onNotificationPosted` (`sbn.key` sama)** | Duplikasi transaksi. | `UNIQUE(fingerprint_hash)` di `noe_staging.db` + `UNIQUE(notification_hash)` (`INSERT OR IGNORE`) di `noe_main.db`. |
| **Transfer 2 sisi (termasuk nominal besar `>= Rp 500.000`)** | Tercatat dobel atau memicu pop-up pengeluaran palsu. | Pairing otomatis (`<= 2 menit`, nominal sama, beda `account_id`) menggabungkan & mempromosikan sisi-1 `pending_confirmation` menjadi `transfer` berstatus `confirmed`. |
| **Notifikasi Bank Jago tidak menyebut nama Kantong** | Gagal mapping sub-akun. | Fallback otomatis ke `default_account_id` (*Kantong Utama*); total gabungan **Bank Jago** tetap 100% akurat. |
| **Transaksi valas offline (`USD 9.99` tanpa nominal IDR)** | Gagal `INSERT` karena `amount > 0` atau salah hitung sebagai Rupiah. | `transactions.amount` boleh `NULL` khusus saat `status = 'pending_confirmation'` & `currency_code != 'IDR'`; Owner wajib mengisi nominal IDR akhir sebelum status dapat menjadi `confirmed`. |
| **Format bank berubah / notifikasi tersembunyi lockscreen** | Transaksi terlewat diam-diam. | Sinyal transaksi gagal parse masuk `parse_failed` + notif lokal → buka `TransactionFormSheet` setelah lolos Biometrik/PIN; tombol `+ Catat Manual` & `ParserRuleFormModal` + *Rule Tester* tersedia kapan saja. |
| **OS/OEM mematikan `NotificationListenerService` / HP restart** | Pencatatan otomatis berhenti diam-diam. | `BootReceiver` + `WorkManager` (`ListenerHealthWorker`) mendeteksi keterputusan, kirim notifikasi peringatan, dan tampilkan banner merah di Home. |
| **Crash saat drain `parsed_ready` atau saat resolve `parse_failed`** | Kehilangan data atau transaksi dobel. | Commit transaksi ke `noe_main.db` dulu (`INSERT OR IGNORE` dengan `UNIQUE(notification_hash)`), baru kirim `ackDrained` / `resolveFailedStaging` ke Kotlin. |
| **Gemini API Offline / API Key kosong / HTTP 429** | Aplikasi hang/crash saat klik Ringkasan AI. | Timeout 15 detik + error state ramah tanpa memengaruhi fungsi offline; tetap dapat membaca cache terakhir di `ai_summaries`. |
| **Edit backdated atau hard-delete transaksi pasca-ekspor CSV** | Deteksi arsip usang meleset atau false-positive dari promo ditolak. | Bandingkan `last_confirmed_ledger_mutated_at > exported_at` ATAU `currentConfirmedRowCount != row_count`. |
| **HP tidak punya Biometrik / Face Unlock tidak didukung OS** | Owner terkunci keluar dari aplikasi. | `local_auth` (`biometricOnly: false`) otomatis menyediakan fallback `DEVICE_CREDENTIAL` (PIN/Pola/Password HP) di seluruh Android 10–16+. |
