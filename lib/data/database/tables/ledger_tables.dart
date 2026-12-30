import 'package:drift/drift.dart';
import 'package:noe/data/database/tables/core_tables.dart';

/// Main transactions ledger supporting offline FX pending (`SCHEMA.md §3.5`).
@DataClassName('TransactionRow')
@TableIndex(name: 'idx_tx_status_occurred', columns: {#status, #occurredAt})
@TableIndex(name: 'idx_tx_type_status_occurred', columns: {#type, #status, #occurredAt})
@TableIndex(name: 'idx_tx_account_occurred', columns: {#accountId, #occurredAt})
@TableIndex(name: 'idx_tx_pairing_window', columns: {#amount, #occurredAt, #accountId})
@TableIndex(name: 'idx_tx_updated_at', columns: {#updatedAt})
class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get type => text()();
  TextColumn get status => text()();
  IntColumn get amount => integer().nullable()();
  TextColumn get currencyCode => text().withDefault(const Constant('IDR'))();
  IntColumn get originalAmountMinor => integer().nullable()();
  TextColumn get accountId => text().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get destinationAccountId => text().nullable().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get categoryId => text().nullable().references(
    CategoriesTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get merchantName => text()();
  TextColumn get note => text().withDefault(const Constant(''))();
  IntColumn get occurredAt => integer()();
  TextColumn get sourceType => text()();
  TextColumn get notificationHash => text().nullable().unique()();
  TextColumn get pairedNotificationHash => text().nullable().unique()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (type IN ('expense', 'transfer', 'income'))",
    "CHECK (status IN ('confirmed', 'pending_confirmation', 'rejected'))",
    "CHECK (source_type IN ('notification', 'manual', 'manual_from_failed_parse'))",
    'CHECK (original_amount_minor IS NULL OR original_amount_minor > 0)',
    "CHECK ((status = 'confirmed' AND amount IS NOT NULL AND amount > 0) "
        "OR (status = 'pending_confirmation' AND currency_code = 'IDR' AND amount IS NOT NULL AND amount > 0) "
        "OR (status = 'pending_confirmation' AND currency_code != 'IDR' AND (amount IS NULL OR amount > 0) AND original_amount_minor IS NOT NULL AND original_amount_minor > 0) "
        "OR (status = 'rejected' AND (amount IS NULL OR amount > 0)))",
    "CHECK ((type != 'transfer' AND destination_account_id IS NULL) "
        "OR (type = 'transfer' AND (destination_account_id IS NULL OR destination_account_id != account_id)))",
  ];
}

/// Notification parser rules (`SCHEMA.md §3.6`).
@DataClassName('ParserRuleRow')
@TableIndex(name: 'idx_parser_rules_eval', columns: {#sourceId, #isActive, #priority})
class ParserRulesTable extends Table {
  @override
  String get tableName => 'parser_rules';

  TextColumn get id => text()();
  TextColumn get sourceId => text().references(
    NotificationSourcesTable,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get targetAccountId => text().nullable().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get ruleName => text()();
  TextColumn get direction => text()();
  TextColumn get matchTitlePattern => text().nullable()();
  TextColumn get matchBodyPattern => text()();
  TextColumn get amountRegex => text().nullable()();
  TextColumn get currencyRegex => text().nullable()();
  TextColumn get merchantRegex => text().nullable()();
  TextColumn get pocketRegex => text().nullable()();
  IntColumn get priority => integer().withDefault(const Constant(10))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (direction IN ('expense', 'transfer', 'income', 'ignore_promo'))",
  ];
}

/// Auto-learned merchant -> category mappings separated per kind (`SCHEMA.md §3.7`).
@DataClassName('MerchantCategoryRuleRow')
class MerchantCategoryRulesTable extends Table {
  @override
  String get tableName => 'merchant_category_rules';

  TextColumn get id => text()();
  TextColumn get keywordPattern => text()();
  TextColumn get kind => text()();
  TextColumn get categoryId => text().references(
    CategoriesTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  IntColumn get matchCount => integer().withDefault(const Constant(1))();
  BoolColumn get isAutoLearned => boolean().withDefault(const Constant(true))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{keywordPattern, kind},
  ];

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (kind IN ('expense', 'income'))",
  ];
}

/// Local cache for Gemini Free Tier anonymized summaries (`SCHEMA.md §3.8`).
@DataClassName('AiSummaryRow')
@TableIndex(
  name: 'idx_ai_summaries_lookup',
  columns: {#periodType, #periodStart, #periodEnd, #generatedAt},
)
class AiSummariesTable extends Table {
  @override
  String get tableName => 'ai_summaries';

  TextColumn get id => text()();
  TextColumn get periodType => text()();
  IntColumn get periodStart => integer()();
  IntColumn get periodEnd => integer()();
  TextColumn get anonymizedPayloadHash => text()();
  TextColumn get summaryMarkdown => text()();
  TextColumn get modelName => text()();
  IntColumn get tokenUsageEstimate => integer().withDefault(const Constant(0))();
  IntColumn get generatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{periodType, periodStart, periodEnd, anonymizedPayloadHash},
  ];

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (period_type IN ('weekly', 'monthly', 'yearly'))",
  ];
}

/// CSV archive & manual export log for SAF & Share Sheet (`SCHEMA.md §3.9`).
@DataClassName('CsvExportLogRow')
@TableIndex(name: 'idx_csv_logs_year', columns: {#exportScope, #targetYear, #exportedAt})
class CsvExportLogsTable extends Table {
  @override
  String get tableName => 'csv_export_logs';

  TextColumn get id => text()();
  TextColumn get exportScope => text()();
  TextColumn get deliveryMethod => text()();
  IntColumn get targetYear => integer().nullable()();
  IntColumn get periodStart => integer()();
  IntColumn get periodEnd => integer()();
  IntColumn get rowCount => integer()();
  TextColumn get fileName => text()();
  TextColumn get fileUri => text().nullable()();
  IntColumn get exportedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (export_scope IN ('yearly_archive', 'manual_range', 'all'))",
    "CHECK (delivery_method IN ('saf', 'share_sheet'))",
    'CHECK (row_count >= 0)',
  ];
}
