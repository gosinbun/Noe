import 'package:drift/drift.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Focused Drift helper DAO for transaction writes, auto-learn category & mutation timestamp.
final class TransactionLedgerDao {
  const TransactionLedgerDao(this._db);

  final NoeDatabase _db;

  Future<TransactionRow> upsertManualRow({
    required String? existingId,
    required String targetId,
    required TransactionType type,
    required int amountIdr,
    required String merchantName,
    required String accountId,
    required String? destinationAccountId,
    required String? categoryId,
    required DateTime occurredAt,
    required String note,
    required TransactionSourceType sourceType,
    required String? notificationHash,
    required int nowMs,
  }) async {
    if (existingId != null) {
      await (_db.update(_db.transactionsTable)..where((t) => t.id.equals(existingId))).write(
        TransactionsTableCompanion(
          type: Value<String>(type.name),
          status: const Value<String>('confirmed'),
          amount: Value<int?>(amountIdr),
          accountId: Value<String>(accountId),
          destinationAccountId: Value<String?>(destinationAccountId),
          categoryId: Value<String?>(categoryId),
          merchantName: Value<String>(merchantName),
          note: Value<String>(note),
          occurredAt: Value<int>(occurredAt.millisecondsSinceEpoch),
          updatedAt: Value<int>(nowMs),
        ),
      );
    } else {
      await _db.into(_db.transactionsTable).insert(
        TransactionsTableCompanion.insert(
          id: targetId,
          type: type.name,
          status: 'confirmed',
          amount: Value<int?>(amountIdr),
          currencyCode: const Value<String>('IDR'),
          accountId: accountId,
          destinationAccountId: Value<String?>(destinationAccountId),
          categoryId: Value<String?>(categoryId),
          merchantName: merchantName,
          note: Value<String>(note),
          occurredAt: occurredAt.millisecondsSinceEpoch,
          sourceType: NoeDbMappers.txSourceDb(sourceType),
          notificationHash: Value<String?>(notificationHash),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    return (_db.select(_db.transactionsTable)..where((t) => t.id.equals(targetId)))
        .getSingle();
  }

  Future<String?> fallbackDestinationAccount(String sourceAccountId) async {
    final other = await (_db.select(_db.accountsTable)
          ..where(
            (t) => t.isArchived.equals(false) & t.id.isNotValue(sourceAccountId),
          )
          ..limit(1))
        .getSingleOrNull();
    return other?.id;
  }

  Future<void> learnMerchantCategory({
    required TransactionType type,
    required String merchantName,
    required String? categoryId,
    required int nowMs,
  }) async {
    if (categoryId == null || type == TransactionType.transfer) return;
    final kind = type == TransactionType.income ? 'income' : 'expense';
    final keyword = merchantName
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .take(2)
        .join(' ');
    if (keyword.length < 2) return;

    final existing = await (_db.select(_db.merchantCategoryRulesTable)
          ..where((t) => t.keywordPattern.equals(keyword) & t.kind.equals(kind)))
        .getSingleOrNull();
    if (existing != null) {
      await (_db.update(_db.merchantCategoryRulesTable)
            ..where((t) => t.id.equals(existing.id)))
          .write(
            MerchantCategoryRulesTableCompanion(
              categoryId: Value<String>(categoryId),
              matchCount: Value<int>(existing.matchCount + 1),
              updatedAt: Value<int>(nowMs),
            ),
          );
      return;
    }
    await _db.into(_db.merchantCategoryRulesTable).insert(
      MerchantCategoryRulesTableCompanion.insert(
        id: 'mcr_${kind}_$nowMs',
        keywordPattern: keyword,
        kind: kind,
        categoryId: categoryId,
        updatedAt: nowMs,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> markConfirmedLedgerMutated(int nowMs) async {
    await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableCompanion.insert(
        key: 'last_confirmed_ledger_mutated_at',
        value: nowMs.toString(),
        updatedAt: nowMs,
      ),
    );
  }
}
