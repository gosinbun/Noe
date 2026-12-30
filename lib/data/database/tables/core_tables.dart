import 'package:drift/drift.dart';

/// 11 independent financial institution groups (`SCHEMA.md §3.1`).
@DataClassName('AccountGroupRow')
class AccountGroupsTable extends Table {
  @override
  String get tableName => 'account_groups';

  TextColumn get id => text()();
  TextColumn get name => text().unique()();
  TextColumn get groupType => text()();
  TextColumn get iconKey => text().withDefault(const Constant('landmark'))();
  TextColumn get colorHex => text()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (group_type IN ('bank', 'ewallet', 'cash'))",
  ];
}

/// Sub-accounts or Pockets under an institution (`SCHEMA.md §3.2`).
@DataClassName('AccountRow')
@TableIndex(name: 'idx_accounts_group', columns: {#accountGroupId, #isArchived})
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get accountGroupId => text().references(
    AccountGroupsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get name => text()();
  TextColumn get subAccountAliases => text().withDefault(const Constant(''))();
  TextColumn get ownerAliases => text().withDefault(const Constant(''))();
  BoolColumn get isDefaultInGroup =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{accountGroupId, name},
  ];
}

/// 11 preset Android notification allowlist sources (`SCHEMA.md §3.3`).
@DataClassName('NotificationSourceRow')
class NotificationSourcesTable extends Table {
  @override
  String get tableName => 'notification_sources';

  TextColumn get id => text()();
  TextColumn get packageName => text().unique()();
  TextColumn get appLabel => text()();
  TextColumn get accountGroupId => text().references(
    AccountGroupsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  TextColumn get defaultAccountId => text().references(
    AccountsTable,
    #id,
    onDelete: KeyAction.restrict,
  )();
  BoolColumn get isEnabled => boolean().withDefault(const Constant(false))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Expense & income categories protecting system default `Other` (`SCHEMA.md §3.4`).
@DataClassName('CategoryRow')
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get kind => text()();
  TextColumn get iconKey => text().withDefault(const Constant('tag'))();
  TextColumn get colorHex => text().withDefault(const Constant('#94A3B8'))();
  BoolColumn get isSystemDefault =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{kind, name},
  ];

  @override
  List<String> get customConstraints => const <String>[
    "CHECK (kind IN ('expense', 'income'))",
  ];
}

/// Local app settings key-value store (Gemini API Key forbidden here, `SCHEMA.md §3.10`).
@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}
