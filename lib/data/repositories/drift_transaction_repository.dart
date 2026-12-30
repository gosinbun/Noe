import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/daos/transaction_ledger_dao.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/repositories/transaction_repository.dart';

/// Production Drift `TransactionRepository` (`noe_main.db`, `RULES.md §4.4`).
final class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db) : _dao = TransactionLedgerDao(_db);

  final NoeDatabase _db;
  final TransactionLedgerDao _dao;

  @override
  Future<ApiResult<List<TransactionModel>>> fetchAll({
    DateTime? monthFilter,
    bool searchAllMonths = false,
  }) async {
    try {
      final query = _db.select(_db.transactionsTable)
        ..where((t) => t.status.isNotValue('rejected'))
        ..orderBy(<OrderingTerm Function(TransactionsTable)>[
          (t) => OrderingTerm.desc(t.occurredAt),
        ]);
      if (monthFilter != null && !searchAllMonths) {
        final start = DateTime(monthFilter.year, monthFilter.month).millisecondsSinceEpoch;
        final end = DateTime(monthFilter.year, monthFilter.month + 1)
            .subtract(const Duration(milliseconds: 1))
            .millisecondsSinceEpoch;
        query.where((t) => t.occurredAt.isBetweenValues(start, end));
      }
      final rows = await query.get();
      return ApiResult.ok(rows.map(NoeDbMappers.toTransaction).toList());
    } catch (_) {
      return ApiResult.fail(message: 'Failed to load transactions.', code: 'DB_READ_ERROR');
    }
  }

  @override
  Future<ApiResult<List<TransactionModel>>> fetchPendingConfirmations() async {
    try {
      final rows = await (_db.select(_db.transactionsTable)
            ..where((t) => t.status.equals('pending_confirmation'))
            ..orderBy(<OrderingTerm Function(TransactionsTable)>[
              (t) => OrderingTerm.desc(t.occurredAt),
            ]))
          .get();
      return ApiResult.ok(rows.map(NoeDbMappers.toTransaction).toList());
    } catch (_) {
      return ApiResult.fail(message: 'Failed to load pending items.', code: 'DB_READ_ERROR');
    }
  }

  @override
  Future<ApiResult<TransactionModel>> saveManualTransaction({
    String? existingId,
    required TransactionType type,
    required int amountIdr,
    required String merchantName,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required DateTime occurredAt,
    required String note,
    TransactionSourceType sourceType = TransactionSourceType.manual,
    String? notificationHash,
  }) async {
    if (amountIdr <= 0) {
      return ApiResult.fail(message: 'Amount must be greater than Rp 0.', code: 'INVALID_AMOUNT');
    }
    final cleanMerchant = merchantName.trim();
    if (cleanMerchant.length < 2) {
      return ApiResult.fail(message: 'Merchant must be at least 2 characters.', code: 'INVALID_MERCHANT');
    }
    if (type == TransactionType.transfer && accountId == destinationAccountId) {
      return ApiResult.fail(
        message: 'Source and destination accounts cannot be identical.',
        code: 'SAME_TRANSFER_ACCOUNT',
      );
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final safeDest = type == TransactionType.transfer ? destinationAccountId : null;
    final safeCat = type == TransactionType.transfer ? null : categoryId;
    final targetId = existingId ?? 'tx_m_${nowMs}_${occurredAt.millisecond}';

    try {
      late TransactionRow saved;
      await _db.transaction(() async {
        saved = await _dao.upsertManualRow(
          existingId: existingId,
          targetId: targetId,
          type: type,
          amountIdr: amountIdr,
          merchantName: cleanMerchant,
          accountId: accountId,
          destinationAccountId: safeDest,
          categoryId: safeCat,
          occurredAt: occurredAt,
          note: note.trim(),
          sourceType: sourceType,
          notificationHash: notificationHash,
          nowMs: nowMs,
        );
        await _dao.learnMerchantCategory(
          type: type,
          merchantName: cleanMerchant,
          categoryId: safeCat,
          nowMs: nowMs,
        );
        await _dao.markConfirmedLedgerMutated(nowMs);
      });
      return ApiResult.ok(
        NoeDbMappers.toTransaction(saved),
        message: existingId == null ? 'Transaction recorded.' : 'Transaction updated.',
      );
    } catch (_) {
      return ApiResult.fail(message: 'Failed to save transaction.', code: 'DB_WRITE_ERROR');
    }
  }

  @override
  Future<ApiResult<TransactionModel>> confirmPending({
    required String transactionId,
    required TransactionType targetType,
    int? resolvedAmountIdr,
    String? destinationAccountId,
  }) async {
    try {
      final current = await (_db.select(_db.transactionsTable)
            ..where((t) => t.id.equals(transactionId)))
          .getSingleOrNull();
      if (current == null) {
        return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
      }
      final finalAmount = resolvedAmountIdr ?? current.amount;
      if (finalAmount == null || finalAmount <= 0) {
        return ApiResult.fail(
          message: 'Enter final IDR amount (> Rp 0) before confirming FX transaction.',
          code: 'FX_IDR_REQUIRED',
          field: 'amountIdr',
        );
      }
      final isTransfer = targetType == TransactionType.transfer;
      final dest = isTransfer
          ? (destinationAccountId ?? await _dao.fallbackDestinationAccount(current.accountId))
          : null;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await _db.transaction(() async {
        await (_db.update(_db.transactionsTable)..where((t) => t.id.equals(transactionId))).write(
          TransactionsTableCompanion(
            type: Value<String>(targetType.name),
            status: const Value<String>('confirmed'),
            amount: Value<int?>(finalAmount),
            destinationAccountId: Value<String?>(dest),
            categoryId: isTransfer ? const Value<String?>(null) : Value<String?>(current.categoryId),
            updatedAt: Value<int>(nowMs),
          ),
        );
        await _dao.markConfirmedLedgerMutated(nowMs);
      });
      final updated = await (_db.select(_db.transactionsTable)..where((t) => t.id.equals(transactionId))).getSingle();
      return ApiResult.ok(NoeDbMappers.toTransaction(updated), message: 'Transaction confirmed.');
    } catch (_) {
      return ApiResult.fail(message: 'Failed to confirm transaction.', code: 'DB_WRITE_ERROR');
    }
  }

  @override
  Future<ApiResult<void>> rejectPending(String transactionId) async {
    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.transactionsTable)..where((t) => t.id.equals(transactionId))).write(
        TransactionsTableCompanion(status: const Value<String>('rejected'), updatedAt: Value<int>(nowMs)),
      );
      return ApiResult.ok(null, message: 'Transaction rejected and excluded.');
    } catch (_) {
      return ApiResult.fail(message: 'Failed to reject transaction.', code: 'DB_WRITE_ERROR');
    }
  }

  @override
  Future<ApiResult<void>> deleteTransaction(String transactionId) async {
    try {
      final existing = await (_db.select(_db.transactionsTable)..where((t) => t.id.equals(transactionId))).getSingleOrNull();
      if (existing == null) return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
      await _db.transaction(() async {
        await (_db.delete(_db.transactionsTable)..where((t) => t.id.equals(transactionId))).go();
        if (existing.status == 'confirmed') await _dao.markConfirmedLedgerMutated(DateTime.now().millisecondsSinceEpoch);
      });
      return ApiResult.ok(null, message: 'Transaction removed from ledger.');
    } catch (_) {
      return ApiResult.fail(message: 'Failed to delete transaction.', code: 'DB_WRITE_ERROR');
    }
  }
}
