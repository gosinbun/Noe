import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/repositories/transaction_repository.dart';

/// Stub `TransactionRepository` enforcing RULES.md §4.4 validation in English.
final class StubTransactionRepository implements TransactionRepository {
  StubTransactionRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<List<TransactionModel>>> fetchAll({
    DateTime? monthFilter,
    bool searchAllMonths = false,
  }) async {
    final list = _store.transactions
        .where((tx) => tx.status != TransactionStatus.rejected)
        .where(
          (tx) =>
              monthFilter == null ||
              searchAllMonths ||
              (tx.occurredAt.year == monthFilter.year &&
                  tx.occurredAt.month == monthFilter.month),
        )
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return ApiResult.ok(list);
  }

  @override
  Future<ApiResult<List<TransactionModel>>> fetchPendingConfirmations() async {
    final pending = _store.transactions
        .where((tx) => tx.status == TransactionStatus.pendingConfirmation)
        .toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return ApiResult.ok(pending);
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
    if (merchantName.trim().length < 2) {
      return ApiResult.fail(message: 'Merchant must be at least 2 characters.', code: 'INVALID_MERCHANT');
    }
    if (type == TransactionType.transfer && accountId == destinationAccountId) {
      return ApiResult.fail(message: 'Source and destination accounts cannot be identical.', code: 'SAME_TRANSFER_ACCOUNT');
    }

    final now = DateTime.now();
    final safeDest = type == TransactionType.transfer ? destinationAccountId : null;
    final safeCat = type == TransactionType.transfer ? null : categoryId;

    if (existingId != null) {
      final idx = _store.transactions.indexWhere((t) => t.id == existingId);
      if (idx < 0) return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
      final updated = _store.transactions[idx].copyWith(
        type: type,
        status: TransactionStatus.confirmed,
        amountIdr: amountIdr,
        accountId: accountId,
        destinationAccountId: safeDest,
        clearDestinationAccount: safeDest == null,
        categoryId: safeCat,
        clearCategory: safeCat == null,
        merchantName: merchantName.trim(),
        note: note.trim(),
        occurredAt: occurredAt,
        updatedAt: now,
      );
      _store.transactions[idx] = updated;
      _learnAndMark(type, merchantName, safeCat);
      return ApiResult.ok(updated, message: 'Transaction updated.');
    }

    final created = TransactionModel(
      id: _store.nextId('tx'),
      type: type,
      status: TransactionStatus.confirmed,
      amountIdr: amountIdr,
      currencyCode: 'IDR',
      accountId: accountId,
      destinationAccountId: safeDest,
      categoryId: safeCat,
      merchantName: merchantName.trim(),
      note: note.trim(),
      occurredAt: occurredAt,
      sourceType: sourceType,
      notificationHash: notificationHash,
      createdAt: now,
      updatedAt: now,
    );
    _store.transactions.insert(0, created);
    _learnAndMark(type, merchantName, safeCat);
    return ApiResult.ok(created, message: 'Transaction recorded.');
  }

  @override
  Future<ApiResult<TransactionModel>> confirmPending({
    required String transactionId,
    required TransactionType targetType,
    int? resolvedAmountIdr,
    String? destinationAccountId,
  }) async {
    final idx = _store.transactions.indexWhere((t) => t.id == transactionId);
    if (idx < 0) return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
    final current = _store.transactions[idx];
    final finalAmount = resolvedAmountIdr ?? current.amountIdr;
    if (finalAmount == null || finalAmount <= 0) {
      return ApiResult.fail(
        message: 'Enter final IDR amount (> Rp 0) before confirming FX transaction.',
        code: 'FX_IDR_REQUIRED',
        field: 'amountIdr',
      );
    }
    final isTransfer = targetType == TransactionType.transfer;
    final dest = isTransfer
        ? (destinationAccountId ?? _fallbackDest(current.accountId))
        : null;
    final updated = current.copyWith(
      type: targetType,
      status: TransactionStatus.confirmed,
      amountIdr: finalAmount,
      destinationAccountId: dest,
      clearDestinationAccount: !isTransfer,
      clearCategory: isTransfer,
      updatedAt: DateTime.now(),
    );
    _store.transactions[idx] = updated;
    _store.markConfirmedLedgerMutated();
    return ApiResult.ok(updated, message: 'Transaction confirmed.');
  }

  @override
  Future<ApiResult<void>> rejectPending(String transactionId) async {
    final idx = _store.transactions.indexWhere((t) => t.id == transactionId);
    if (idx < 0) return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
    _store.transactions[idx] = _store.transactions[idx].copyWith(
      status: TransactionStatus.rejected,
      updatedAt: DateTime.now(),
    );
    return ApiResult.ok(null, message: 'Transaction rejected and excluded.');
  }

  @override
  Future<ApiResult<void>> deleteTransaction(String transactionId) async {
    final idx = _store.transactions.indexWhere((t) => t.id == transactionId);
    if (idx < 0) return ApiResult.fail(message: 'Transaction not found.', code: 'TX_NOT_FOUND');
    final wasConfirmed = _store.transactions[idx].status == TransactionStatus.confirmed;
    _store.transactions.removeAt(idx);
    if (wasConfirmed) _store.markConfirmedLedgerMutated();
    return ApiResult.ok(null, message: 'Transaction removed from ledger.');
  }

  String _fallbackDest(String sourceAccountId) {
    for (final acc in _store.accounts) {
      if (!acc.isArchived && acc.id != sourceAccountId) return acc.id;
    }
    return sourceAccountId;
  }

  void _learnAndMark(TransactionType type, String merchant, String? catId) {
    if (catId != null && type != TransactionType.transfer) {
      final kind = type == TransactionType.income ? CategoryKind.income : CategoryKind.expense;
      _store.learnMerchantCategory(merchantName: merchant, kind: kind, categoryId: catId);
    }
    _store.markConfirmedLedgerMutated();
  }
}
