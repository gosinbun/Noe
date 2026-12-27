# SCHEMA.md — Database Schema & Data Models: Noe

> **Sumber Kebenaran:** Diturunkan persis dari `MASTER_SPEC.md` (LOCKED SPEC v2, 2026-12-22), `PRD.md`, `DESIGN.md`, dan `ARCHITECTURE.md`.
> **Engine Database:** SQLite 3 (2 file fisik terisolasi untuk mencegah `SQLITE_BUSY` & korupsi WAL lintas engine):
> 1. **`noe_staging.db`** + **`rules_snapshot.json`** — Android Native `SQLiteOpenHelper` (eksklusif Kotlin Background Service).
> 2. **`noe_main.db`** — `drift` + `sqlite3_flutter_libs` (eksklusif Flutter/Dart 3.14.0).
> **Konfigurasi Pragma Wajib:** `PRAGMA foreign_keys = ON;`, `PRAGMA journal_mode = WAL;`, `PRAGMA busy_timeout = 3000;`.

---

## 1. Logika & Diagram ERD

```mermaid
erDiagram
    account_groups ||--|{ accounts : "account_group_id (RESTRICT)"
    account_groups ||--o{ notification_sources : "account_group_id (RESTRICT)"
    accounts ||--o{ notification_sources : "default_account_id (RESTRICT)"
    notification_sources ||--o{ parser_rules : "source_id (CASCADE)"
    accounts |o--o{ parser_rules : "target_account_id (SET NULL)"
    accounts ||--o{ transactions : "account_id (RESTRICT)"
    accounts |o--o{ transactions : "destination_account_id (RESTRICT)"
    categories |o--o{ transactions : "category_id (RESTRICT)"
    categories ||--o{ merchant_category_rules : "category_id (RESTRICT)"
```

- **11 Grup Institusi Independen (`account_groups`):** Bank Jago, GoPay, BCA, OVO, Shopee, Mandiri, BRI, BNI, SeaBank, DANA, dan Tunai — masing-masing memiliki `1-to-N` ke `accounts` (Kantong/Sub-Akun).
- **Pemetaan Package Fleksibel (`notification_sources`):** Mendukung 2 package → 1 grup (`com.bca` + `com.bca.mybca.omni.android` → `grp_bca`) maupun 1 package → multi-Kantong (`com.jago.digitalBanking` → Kantong Utama/Makan/Transport; `com.shopee.id` → ShopeePay/SPayLater).
- **Isolasi Staging:** `notification_staging` berada eksklusif di `noe_staging.db` (Kotlin) dengan 5 status siklus hidup (`parsed_ready`, `parse_failed`, `drained`, `resolved_manual`, `dismissed`).

---

## 2. Definisi Lengkap — Penyimpanan 1 (Kotlin Background)

### 2.1 `noe_staging.db` → Tabel `notification_staging`

```sql
CREATE TABLE notification_staging (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  sbn_key TEXT NOT NULL,
  package_name TEXT NOT NULL,
  title_masked TEXT NOT NULL DEFAULT '',
  body_masked TEXT NOT NULL,
  posted_at INTEGER NOT NULL,                       -- Epoch milliseconds UTC
  fingerprint_hash TEXT NOT NULL UNIQUE,            -- SHA-256 anti-duplikat callback Android
  parse_status TEXT NOT NULL CHECK (
    parse_status IN (
      'parsed_ready',
      'parse_failed',
      'drained',
      'resolved_manual',
      'dismissed'
    )
  ),
  parsed_type TEXT NULL CHECK (
    parsed_type IS NULL OR parsed_type IN ('expense', 'transfer', 'income')
  ),
  parsed_amount_idr INTEGER NULL CHECK (
    parsed_amount_idr IS NULL OR parsed_amount_idr > 0
  ),
  parsed_currency TEXT NULL DEFAULT 'IDR',
  parsed_original_minor INTEGER NULL CHECK (
    parsed_original_minor IS NULL OR parsed_original_minor > 0
  ),
  parsed_merchant TEXT NULL,
  matched_account_id TEXT NULL,                     -- ID accounts dari rules_snapshot.json
  error_reason TEXT NULL,
  created_at INTEGER NOT NULL,
  drained_at INTEGER NULL,                          -- Diisi saat ackDrained (status='drained')
  resolved_at INTEGER NULL                          -- Diisi saat resolveFailedStaging / dismissFailedStaging
);

CREATE INDEX idx_staging_status_posted
  ON notification_staging (parse_status, posted_at ASC);
CREATE INDEX idx_staging_purge
  ON notification_staging (parse_status, drained_at, resolved_at);
```

- **Aturan Retensi & Auto-Purge:**
  - Notifikasi non-allowlist & `ignore_promo` / OTP dibuang di RAM (tidak pernah di-insert).
  - Baris `drained`: dihapus otomatis setelah **7 hari** sejak `drained_at`.
  - Baris `resolved_manual` & `dismissed`: dihapus otomatis setelah **7 hari** sejak `resolved_at` (selama 7 hari menahan `UNIQUE(fingerprint_hash)` dari duplikasi callback).
  - Baris `parse_failed`: **tidak pernah di-purge otomatis** — bertahan hingga Owner menyelesaikan (`resolved_manual`) atau mengabaikan (`dismissed`).

### 2.2 Skema `rules_snapshot.json` (Read-Only Snapshot untuk Kotlin)
Ditulis secara atomik (`.tmp → rename`) oleh `RebuildRulesSnapshotUseCase` setiap kali `notification_sources`, `parser_rules`, `accounts` (termasuk `sub_account_aliases` & `owner_aliases`), `large_amount_threshold_idr`, atau `global_owner_aliases_json` berubah:

```json
{
  "version": 2,
  "generated_at": 1797932400000,
  "large_amount_threshold_idr": 500000,
  "global_owner_aliases": ["Jimmy", "Rekening Sendiri"],
  "enabled_sources": [
    {
      "source_id": "src_jago",
      "package_name": "com.jago.digitalBanking",
      "app_label": "Bank Jago",
      "default_account_id": "acc_jago_main",
      "default_account_owner_aliases": ["Jimmy", "Jago Utama"],
      "sub_accounts": [
        {
          "account_id": "acc_jago_food",
          "sub_account_aliases": ["Kantong Makan", "Makan", "Kopi"],
          "owner_aliases": ["Jimmy"]
        }
      ],
      "rules": [
        {
          "rule_id": "rule_2",
          "direction": "expense",
          "priority": 10,
          "target_account_id": null,
          "match_title_pattern": null,
          "match_body_pattern": "(qris|bayar|transaksi|debit)",
          "amount_regex": "rp\\s?([\\d.,]+)",
          "currency_regex": "(USD|SGD|EUR|GBP|JPY|AUD|MYR)\\s?([\\d.,]+)",
          "merchant_regex": "di\\s+([^\\n]+)",
          "pocket_regex": "kantong\\s+([a-z0-9 ]+)"
        }
      ]
    }
  ]
}
```

---

## 3. Definisi Lengkap 10 Tabel — Penyimpanan 2 (`noe_main.db`, Flutter/Drift)

### 3.1 `account_groups`
Induk institusi keuangan (seed awal 11 grup independen dengan warna token `DESIGN.md` WCAG AAA).

```sql
CREATE TABLE account_groups (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  group_type TEXT NOT NULL CHECK (group_type IN ('bank', 'ewallet', 'cash')),
  icon_key TEXT NOT NULL DEFAULT 'landmark',
  color_hex TEXT NOT NULL,                          -- Wajib cocok 11 token brandCard di DESIGN.md
  is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
```

**Seed 11 Grup Institusi Independen:** `grp_jago` (`#FDE047`), `grp_gopay` (`#2DF0B5`), `grp_bca` (`#38B6FF`), `grp_ovo` (`#C09BFF`), `grp_shopee` (`#FFA94D`), `grp_mandiri` (`#FCD34D`), `grp_bri` (`#60C5FF`), `grp_bni` (`#3EE4D4`), `grp_seabank` (`#FF9E7D`), `grp_dana` (`#5CE1FF`), `grp_cash` (`#E2E8F0`).

### 3.2 `accounts`
Sub-akun atau Kantong spesifik di bawah institusi (soft-delete wajib).

```sql
CREATE TABLE accounts (
  id TEXT PRIMARY KEY,
  account_group_id TEXT NOT NULL
    REFERENCES account_groups(id) ON DELETE RESTRICT,
  name TEXT NOT NULL,
  sub_account_aliases TEXT NOT NULL DEFAULT '',     -- Comma-separated aliases (misal: 'Kantong Makan,Makan')
  owner_aliases TEXT NOT NULL DEFAULT '',           -- Comma-separated nama rekening sendiri (deteksi transfer)
  is_default_in_group INTEGER NOT NULL DEFAULT 0 CHECK (is_default_in_group IN (0, 1)),
  is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  UNIQUE (account_group_id, name)
);

CREATE INDEX idx_accounts_group ON accounts (account_group_id, is_archived);
```

### 3.3 `notification_sources`
Daftar 11 preset aplikasi Android (dipetakan tepat ke grup institusinya masing-masing).

```sql
CREATE TABLE notification_sources (
  id TEXT PRIMARY KEY,
  package_name TEXT NOT NULL UNIQUE,
  app_label TEXT NOT NULL,
  account_group_id TEXT NOT NULL
    REFERENCES account_groups(id) ON DELETE RESTRICT,
  default_account_id TEXT NOT NULL
    REFERENCES accounts(id) ON DELETE RESTRICT,
  is_enabled INTEGER NOT NULL DEFAULT 0 CHECK (is_enabled IN (0, 1)),
  updated_at INTEGER NOT NULL
);
```

### 3.4 `categories`
Kategori pengeluaran & pemasukan (mendukung CRUD v1; kategori `is_system_default = 1` dilindungi).

```sql
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('expense', 'income')),
  icon_key TEXT NOT NULL DEFAULT 'tag',
  color_hex TEXT NOT NULL DEFAULT '#94A3B8',
  is_system_default INTEGER NOT NULL DEFAULT 0 CHECK (is_system_default IN (0, 1)),
  is_archived INTEGER NOT NULL DEFAULT 0 CHECK (is_archived IN (0, 1)),
  sort_order INTEGER NOT NULL DEFAULT 0,
  UNIQUE (kind, name)
);
```

### 3.5 `transactions`
Buku besar transaksi utama — mendukung transaksi **valas offline** (`amount IS NULL` khusus saat `status = 'pending_confirmation'` dan `currency_code != 'IDR'`), namun memaksa `amount > 0` untuk seluruh transaksi `confirmed` dan seluruh transaksi IDR.

```sql
CREATE TABLE transactions (
  id TEXT PRIMARY KEY,
  type TEXT NOT NULL CHECK (type IN ('expense', 'transfer', 'income')),
  status TEXT NOT NULL CHECK (
    status IN ('confirmed', 'pending_confirmation', 'rejected')
  ),
  amount INTEGER NULL,                              -- Nominal IDR bulat; NULL hanya untuk valas pending offline
  currency_code TEXT NOT NULL DEFAULT 'IDR',
  original_amount_minor INTEGER NULL CHECK (
    original_amount_minor IS NULL OR original_amount_minor > 0
  ),                                                -- Satuan minor valas (USD 9.99 = 999; JPY 1500 = 1500)
  account_id TEXT NOT NULL
    REFERENCES accounts(id) ON DELETE RESTRICT,
  destination_account_id TEXT NULL
    REFERENCES accounts(id) ON DELETE RESTRICT,
  category_id TEXT NULL
    REFERENCES categories(id) ON DELETE RESTRICT,
  merchant_name TEXT NOT NULL,
  note TEXT NOT NULL DEFAULT '',
  occurred_at INTEGER NOT NULL,                     -- Epoch milliseconds UTC
  source_type TEXT NOT NULL CHECK (
    source_type IN ('notification', 'manual', 'manual_from_failed_parse')
  ),
  notification_hash TEXT NULL UNIQUE,               -- Idempotency drain & resolved_manual
  paired_notification_hash TEXT NULL UNIQUE,        -- Hash notifikasi sisi ke-2 transfer
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  CHECK (
    (status = 'confirmed' AND amount IS NOT NULL AND amount > 0)
    OR (status = 'pending_confirmation' AND currency_code = 'IDR' AND amount IS NOT NULL AND amount > 0)
    OR (status = 'pending_confirmation' AND currency_code != 'IDR' AND (amount IS NULL OR amount > 0) AND original_amount_minor IS NOT NULL AND original_amount_minor > 0)
    OR (status = 'rejected' AND (amount IS NULL OR amount > 0))
  ),
  CHECK (
    (type != 'transfer' AND destination_account_id IS NULL)
    OR (type = 'transfer' AND (destination_account_id IS NULL OR destination_account_id != account_id))
  )
);

CREATE INDEX idx_tx_status_occurred
  ON transactions (status, occurred_at DESC);
CREATE INDEX idx_tx_type_status_occurred
  ON transactions (type, status, occurred_at DESC);
CREATE INDEX idx_tx_account_occurred
  ON transactions (account_id, occurred_at DESC);
CREATE INDEX idx_tx_pairing_window
  ON transactions (amount, occurred_at, account_id);
CREATE INDEX idx_tx_updated_at
  ON transactions (updated_at DESC);
```

### 3.6 `parser_rules`
Preset & aturan regex kustom (termasuk `currency_regex` untuk ekstraksi valas offline).

```sql
CREATE TABLE parser_rules (
  id TEXT PRIMARY KEY,
  source_id TEXT NOT NULL
    REFERENCES notification_sources(id) ON DELETE CASCADE,
  target_account_id TEXT NULL
    REFERENCES accounts(id) ON DELETE SET NULL,
  rule_name TEXT NOT NULL,
  direction TEXT NOT NULL CHECK (
    direction IN ('expense', 'transfer', 'income', 'ignore_promo')
  ),
  match_title_pattern TEXT NULL,
  match_body_pattern TEXT NOT NULL,
  amount_regex TEXT NULL,                           -- Nullable khusus direction = 'ignore_promo'
  currency_regex TEXT NULL,                         -- Opsional ekstraksi valas: group(1)=ISO code, group(2)=nilai
  merchant_regex TEXT NULL,
  pocket_regex TEXT NULL,                           -- Ekstraksi nama Kantong (misal Bank Jago)
  priority INTEGER NOT NULL DEFAULT 10,             -- Angka kecil dievaluasi lebih dulu
  is_active INTEGER NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
  is_custom INTEGER NOT NULL DEFAULT 0 CHECK (is_custom IN (0, 1)),
  updated_at INTEGER NOT NULL
);

CREATE INDEX idx_parser_rules_eval
  ON parser_rules (source_id, is_active, priority ASC);
```

### 3.7 `merchant_category_rules`
Pemetaan otomatis nama merchant ke kategori — unik per pasangan `(keyword_pattern, kind)` agar merchant yang sama dapat memiliki kategori `expense` dan `income` terpisah.

```sql
CREATE TABLE merchant_category_rules (
  id TEXT PRIMARY KEY,
  keyword_pattern TEXT NOT NULL,                    -- Lowercase normalized keyword
  kind TEXT NOT NULL CHECK (kind IN ('expense', 'income')),
  category_id TEXT NOT NULL
    REFERENCES categories(id) ON DELETE RESTRICT,
  match_count INTEGER NOT NULL DEFAULT 1,
  is_auto_learned INTEGER NOT NULL DEFAULT 1 CHECK (is_auto_learned IN (0, 1)),
  updated_at INTEGER NOT NULL,
  UNIQUE (keyword_pattern, kind)
);
```

### 3.8 `ai_summaries`
Cache lokal ringkasan Gemini API (Free Tier) — dikunci ketat ke 3 periode aktif (`weekly`, `monthly`, `yearly`).

```sql
CREATE TABLE ai_summaries (
  id TEXT PRIMARY KEY,
  period_type TEXT NOT NULL CHECK (period_type IN ('weekly', 'monthly', 'yearly')),
  period_start INTEGER NOT NULL,
  period_end INTEGER NOT NULL,
  anonymized_payload_hash TEXT NOT NULL,            -- SHA-256 JSON kanonis AnonymizedSummaryPayload
  summary_markdown TEXT NOT NULL,
  model_name TEXT NOT NULL,
  token_usage_estimate INTEGER NOT NULL DEFAULT 0,
  generated_at INTEGER NOT NULL,
  UNIQUE (period_type, period_start, period_end, anonymized_payload_hash)
);

CREATE INDEX idx_ai_summaries_lookup
  ON ai_summaries (period_type, period_start, period_end, generated_at DESC);
```

### 3.9 `csv_export_logs`
Riwayat arsip tahunan & ekspor manual CSV untuk kedua jalur pengiriman (`saf` & `share_sheet`).

```sql
CREATE TABLE csv_export_logs (
  id TEXT PRIMARY KEY,
  export_scope TEXT NOT NULL CHECK (export_scope IN ('yearly_archive', 'manual_range', 'all')),
  delivery_method TEXT NOT NULL CHECK (delivery_method IN ('saf', 'share_sheet')),
  target_year INTEGER NULL,
  period_start INTEGER NOT NULL,
  period_end INTEGER NOT NULL,
  row_count INTEGER NOT NULL CHECK (row_count >= 0),
  file_name TEXT NOT NULL,
  file_uri TEXT NULL,                               -- Terisi untuk 'saf'; NULL untuk 'share_sheet' (cache dihapus)
  exported_at INTEGER NOT NULL
);

CREATE INDEX idx_csv_logs_year ON csv_export_logs (export_scope, target_year, exported_at DESC);
```

### 3.10 `app_settings`
Preferensi lokal tunggal (Key-Value). **Gemini API Key DILARANG masuk tabel ini** (wajib di Android Keystore).

```sql
CREATE TABLE app_settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
```

Key standar yang dipakai:
- `large_amount_threshold_idr` (default `'500000'`)
- `biometric_lock_enabled` (default `'true'` — 1 toggle mengikuti pengaturan biometrik/PIN OS Android; `face_recognition_enabled` dihapus)
- `global_owner_aliases_json` (JSON array string nama pemilik untuk deteksi transfer)
- `last_confirmed_ledger_mutated_at` (epoch ms UTC, diperbarui hanya pada INSERT/UPDATE/DELETE transaksi yang menyentuh status `confirmed` — untuk deteksi CSV outdated yang akurat & anti false-positive)
- `onboarding_completed` (`'false'` | `'true'`)
- `preset_seed_version` (integer string)
- `last_listener_healthy_at` (epoch ms UTC)

---

## 4. Data Models (Dart 3.14.0 & Kotlin Native)

### 4.1 Enums & Domain Models (Dart — `lib/domain/entities/`)

```dart
enum AccountGroupType { bank, ewallet, cash }
enum CategoryKind { expense, income }
enum TransactionType { expense, transfer, income }
enum TransactionStatus { confirmed, pendingConfirmation, rejected }
enum TransactionSourceType { notification, manual, manualFromFailedParse }
enum RuleDirection { expense, transfer, income, ignorePromo }
enum StagingParseStatus { parsedReady, parseFailed, drained, resolvedManual, dismissed }
enum AiPeriodType { weekly, monthly, yearly }
enum CsvExportScope { yearlyArchive, manualRange, all }
enum CsvDeliveryMethod { saf, shareSheet }

final class AccountGroupModel {
  const AccountGroupModel({
    required this.id,
    required this.name,
    required this.groupType,
    required this.iconKey,
    required this.colorHex,
    required this.isArchived,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final AccountGroupType groupType;
  final String iconKey;
  final String colorHex;
  final bool isArchived;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
}

final class AccountModel {
  const AccountModel({
    required this.id,
    required this.accountGroupId,
    required this.name,
    required this.subAccountAliases,
    required this.ownerAliases,
    required this.isDefaultInGroup,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String accountGroupId;
  final String name;
  final List<String> subAccountAliases;
  final List<String> ownerAliases;
  final bool isDefaultInGroup;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
}

final class NotificationSourceModel {
  const NotificationSourceModel({
    required this.id,
    required this.packageName,
    required this.appLabel,
    required this.accountGroupId,
    required this.defaultAccountId,
    required this.isEnabled,
    required this.updatedAt,
  });

  final String id;
  final String packageName;
  final String appLabel;
  final String accountGroupId;
  final String defaultAccountId;
  final bool isEnabled;
  final DateTime updatedAt;
}

final class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.iconKey,
    required this.colorHex,
    required this.isSystemDefault,
    required this.isArchived,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final CategoryKind kind;
  final String iconKey;
  final String colorHex;
  final bool isSystemDefault;
  final bool isArchived;
  final int sortOrder;
}

final class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.status,
    this.amountIdr,
    required this.currencyCode,
    this.originalAmountMinor,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.merchantName,
    required this.note,
    required this.occurredAt,
    required this.sourceType,
    this.notificationHash,
    this.pairedNotificationHash,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final TransactionType type;
  final TransactionStatus status;
  /// Wajib > 0 untuk status confirmed & semua transaksi IDR;
  /// hanya boleh null saat status == pendingConfirmation && currencyCode != 'IDR'.
  final int? amountIdr;
  final String currencyCode;
  final int? originalAmountMinor;
  final String accountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String merchantName;
  final String note;
  final DateTime occurredAt;
  final TransactionSourceType sourceType;
  final String? notificationHash;
  final String? pairedNotificationHash;
  final DateTime createdAt;
  final DateTime updatedAt;
}

final class ParserRuleModel {
  const ParserRuleModel({
    required this.id,
    required this.sourceId,
    this.targetAccountId,
    required this.ruleName,
    required this.direction,
    this.matchTitlePattern,
    required this.matchBodyPattern,
    this.amountRegex,
    this.currencyRegex,
    this.merchantRegex,
    this.pocketRegex,
    required this.priority,
    required this.isActive,
    required this.isCustom,
    required this.updatedAt,
  });

  final String id;
  final String sourceId;
  final String? targetAccountId;
  final String ruleName;
  final RuleDirection direction;
  final String? matchTitlePattern;
  final String matchBodyPattern;
  final String? amountRegex;
  final String? currencyRegex;
  final String? merchantRegex;
  final String? pocketRegex;
  final int priority;
  final bool isActive;
  final bool isCustom;
  final DateTime updatedAt;
}

final class MerchantCategoryRuleModel {
  const MerchantCategoryRuleModel({
    required this.id,
    required this.keywordPattern,
    required this.kind,
    required this.categoryId,
    required this.matchCount,
    required this.isAutoLearned,
    required this.updatedAt,
  });

  final String id;
  final String keywordPattern;
  final CategoryKind kind;
  final String categoryId;
  final int matchCount;
  final bool isAutoLearned;
  final DateTime updatedAt;
}

final class AiSummaryModel {
  const AiSummaryModel({
    required this.id,
    required this.periodType,
    required this.periodStart,
    required this.periodEnd,
    required this.anonymizedPayloadHash,
    required this.summaryMarkdown,
    required this.modelName,
    required this.tokenUsageEstimate,
    required this.generatedAt,
  });

  final String id;
  final AiPeriodType periodType;
  final DateTime periodStart;
  final DateTime periodEnd;
  final String anonymizedPayloadHash;
  final String summaryMarkdown;
  final String modelName;
  final int tokenUsageEstimate;
  final DateTime generatedAt;
}

final class CsvExportLogModel {
  const CsvExportLogModel({
    required this.id,
    required this.exportScope,
    required this.deliveryMethod,
    this.targetYear,
    required this.periodStart,
    required this.periodEnd,
    required this.rowCount,
    required this.fileName,
    this.fileUri,
    required this.exportedAt,
  });

  final String id;
  final CsvExportScope exportScope;
  final CsvDeliveryMethod deliveryMethod;
  final int? targetYear;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int rowCount;
  final String fileName;
  final String? fileUri;
  final DateTime exportedAt;
}

/// Kontrak Kanonis Tunggal: satu-satunya struktur yang diizinkan keluar ke Gemini API (nol PII).
final class AnonymizedSummaryPayload {
  const AnonymizedSummaryPayload({
    required this.period,
    required this.periodType,
    this.currency = 'IDR',
    this.piiIncluded = false,
    required this.expenseIdr,
    required this.incomeIdr,
    required this.netCashflowIdr,
    required this.internalTransfersExcludedIdr,
    required this.expenseTransactionCount,
    this.expenseChangePctVsPrevPeriod,
    required this.expenseByCategoryIdr,
  });

  final String period;                          // Contoh: '2026-W51' | '2026-12' | '2026'
  final AiPeriodType periodType;
  final String currency;                        // Selalu 'IDR'
  final bool piiIncluded;                       // Selalu false
  final int expenseIdr;
  final int incomeIdr;
  final int netCashflowIdr;
  final int internalTransfersExcludedIdr;
  final int expenseTransactionCount;
  final double? expenseChangePctVsPrevPeriod;   // Null bila periode sebelumnya 0; 1 desimal
  final Map<String, int> expenseByCategoryIdr;  // Diurutkan alfabetis saat serialisasi kanonis

  Map<String, Object?> toCanonicalMap() {
    final sortedCategories = <String, int>{
      for (final key in expenseByCategoryIdr.keys.toList()..sort())
        key: expenseByCategoryIdr[key] ?? 0,
    };
    return <String, Object?>{
      'period': period,
      'period_type': periodType.name,
      'currency': currency,
      'pii_included': piiIncluded,
      'totals': <String, Object?>{
        'expense_idr': expenseIdr,
        'income_idr': incomeIdr,
        'net_cashflow_idr': netCashflowIdr,
        'internal_transfers_excluded_idr': internalTransfersExcludedIdr,
        'expense_transaction_count': expenseTransactionCount,
        'expense_change_pct_vs_prev_period': expenseChangePctVsPrevPeriod,
      },
      'expense_by_category_idr': sortedCategories,
    };
  }
}
```

### 4.2 Native Staging Entity (Kotlin — `android/.../storage/`)

```kotlin
data class StagingNotificationEntity(
    val id: Long = 0L,
    val sbnKey: String,
    val packageName: String,
    val titleMasked: String,
    val bodyMasked: String,
    val postedAt: Long,
    val fingerprintHash: String,
    val parseStatus: String,          // "parsed_ready" | "parse_failed" | "drained" | "resolved_manual" | "dismissed"
    val parsedType: String? = null,   // "expense" | "transfer" | "income"
    val parsedAmountIdr: Long? = null,
    val parsedCurrency: String? = "IDR",
    val parsedOriginalMinor: Long? = null,
    val parsedMerchant: String? = null,
    val matchedAccountId: String? = null,
    val errorReason: String? = null,
    val createdAt: Long,
    val drainedAt: Long? = null,
    val resolvedAt: Long? = null
)
```

---

## 5. Aturan Access Control & Integritas Data (SQLite Lokal)

| Sumber Daya | Owner (Flutter UI + Drift) | Background Service (Kotlin) | Aplikasi Lain | Mekanisme Penegakan |
| :--- | :--- | :--- | :--- | :--- |
| **`noe_main.db`** | **READ / WRITE** (hanya setelah lolos `BiometricLockGate`) | **NO ACCESS** | **NO ACCESS** | Sandbox privat Android (`MODE_PRIVATE`), `BiometricLockGate`, pemisahan engine DB. |
| **`noe_staging.db`** | **INDIRECT VIA CHANNEL ONLY** (`getPendingStaging`, `ackDrained`, `getFailedStaging`, `resolveFailedStaging`, `dismissFailedStaging`) | **READ / WRITE** (single writer) | **NO ACCESS** | Kepemilikan koneksi tunggal `StagingDatabaseHelper.kt` (anti `SQLITE_BUSY`). |
| **`rules_snapshot.json`** | **WRITE** (atomik via `syncRulesSnapshot`) | **READ ONLY** | **NO ACCESS** | Direktori privat `context.filesDir` dengan penulisan `.tmp → rename`. |
| **Gemini API Key** | **READ / WRITE** via `KeystoreService` | **NO ACCESS** | **NO ACCESS** | **Android Keystore** (`flutter_secure_storage`), dilarang di SQLite / `.env`. |

### Aturan Penegakan Tambahan di Level Manifest & Skema
1. **Nonaktifkan Cloud Auto-Backup Mentah:** `android:allowBackup="false"` dan `dataExtractionRules` di `AndroidManifest.xml`.
2. **Proteksi Penghapusan Historis (`ON DELETE RESTRICT` + Soft-Delete):** `account_groups`, `accounts`, dan `categories` selalu diarsipkan (`is_archived = 1`), tidak dihapus fisik; akun yang masih menjadi `default_account_id` tidak boleh diarsipkan sebelum default dipindahkan.
3. **Proteksi Kategori Sistem:** Baris `categories` dengan `is_system_default = 1` (`Lainnya`) tidak dapat diarsipkan maupun dihapus.
4. **Idempotency & Validasi Nominal:** `amount` wajib `INTEGER > 0` untuk seluruh transaksi `confirmed` dan seluruh transaksi IDR (hanya boleh `NULL` saat `pending_confirmation` valas offline dengan `original_amount_minor > 0`); drain wajib memakai `INSERT OR IGNORE` berdasar `UNIQUE(notification_hash)`.
