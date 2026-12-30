import 'package:drift/drift.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// 2-way transfer pairing (<= 2 min, identical IDR amount, different accounts) &
/// per-`kind` auto-category lookup for `SyncStagingUseCase`.
final class TransferPairingMatcher {
  const TransferPairingMatcher(this._db);

  static const int pairingWindowMs = 120000;
  final NoeDatabase _db;

  Future<bool> tryPairTransfer({
    required TransactionType incomingType,
    required int amountIdr,
    required String incomingAccountId,
    required int occurredMs,
    required String fingerprintHash,
    required int nowMs,
  }) async {
    final minTime = occurredMs - pairingWindowMs;
    final maxTime = occurredMs + pairingWindowMs;
    final candidates = await (_db.select(_db.transactionsTable)
          ..where(
            (t) =>
                t.amount.equals(amountIdr) &
                t.currencyCode.equals('IDR') &
                t.occurredAt.isBetweenValues(minTime, maxTime) &
                t.pairedNotificationHash.isNull() &
                t.status.isNotValue('rejected'),
          ))
        .get();

    for (final c in candidates) {
      if (c.accountId == incomingAccountId) continue;
      final isCreditPairingDebit =
          (incomingType == TransactionType.income ||
              incomingType == TransactionType.transfer) &&
          (c.type == 'expense' || c.type == 'transfer');
      final isDebitPairingCredit =
          (incomingType == TransactionType.expense ||
              incomingType == TransactionType.transfer) &&
          c.type == 'income';
      if (!isCreditPairingDebit && !isDebitPairingCredit) continue;

      final sourceAcc = isCreditPairingDebit ? c.accountId : incomingAccountId;
      final destAcc = isCreditPairingDebit ? incomingAccountId : c.accountId;

      await (_db.update(_db.transactionsTable)..where((t) => t.id.equals(c.id)))
          .write(
            TransactionsTableCompanion(
              type: const Value<String>('transfer'),
              status: const Value<String>('confirmed'),
              accountId: Value<String>(sourceAcc),
              destinationAccountId: Value<String?>(destAcc),
              categoryId: const Value<String?>(null),
              pairedNotificationHash: Value<String?>(fingerprintHash),
              updatedAt: Value<int>(nowMs),
            ),
          );
      return true;
    }
    return false;
  }

  Future<String> resolveCategoryId(String merchant, TransactionType type) async {
    final kind = type == TransactionType.income ? 'income' : 'expense';
    final normalized = merchant.toLowerCase();
    final rules = await (_db.select(_db.merchantCategoryRulesTable)
          ..where((t) => t.kind.equals(kind))
          ..orderBy(<OrderingTerm Function(MerchantCategoryRulesTable)>[
            (t) => OrderingTerm.desc(t.matchCount),
          ]))
        .get();
    for (final rule in rules) {
      if (normalized.contains(rule.keywordPattern)) {
        final cat = await (_db.select(_db.categoriesTable)
              ..where(
                (t) => t.id.equals(rule.categoryId) & t.isArchived.equals(false),
              ))
            .getSingleOrNull();
        if (cat != null) return cat.id;
      }
    }
    return kind == 'income' ? 'cat_income_other' : 'cat_other';
  }
}
