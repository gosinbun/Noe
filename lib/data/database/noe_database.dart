import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:noe/data/database/seed_presets.dart';
import 'package:noe/data/database/tables/core_tables.dart';
import 'package:noe/data/database/tables/ledger_tables.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

export 'package:noe/data/database/tables/core_tables.dart';
export 'package:noe/data/database/tables/ledger_tables.dart';

part 'noe_database.g.dart';

/// Main Flutter-exclusive Drift SQLite database (`noe_main.db`, 10 tables).
/// Kotlin background service NEVER opens this file (`RULES.md §1.5`).
@DriftDatabase(
  tables: <Type>[
    AccountGroupsTable,
    AccountsTable,
    NotificationSourcesTable,
    CategoriesTable,
    AppSettingsTable,
    TransactionsTable,
    ParserRulesTable,
    MerchantCategoryRulesTable,
    AiSummariesTable,
    CsvExportLogsTable,
  ],
)
class NoeDatabase extends _$NoeDatabase {
  NoeDatabase() : super(_openConnection());

  NoeDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement('PRAGMA busy_timeout = 3000');
      await NoePresetSeeder.seedIfNeeded(this);
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'noe_main.db'));
    return NativeDatabase.createInBackground(file);
  });
}
