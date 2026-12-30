import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/daos/transaction_ledger_dao.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/usecases/transfer_pairing_matcher.dart';

/// 2-phase drain of `parsed_ready` notifications (`ARCHITECTURE.md §4.1`):
/// Commits atomically into `noe_main.db` first, then calls `ackDrained(ids)`.
final class SyncStagingUseCase {
  SyncStagingUseCase(this._db, this._bridge)
    : _matcher = TransferPairingMatcher(_db),
      _dao = TransactionLedgerDao(_db);

  final NoeDatabase _db;
  final NativeBridgeRepository _bridge;
  final TransferPairingMatcher _matcher;
  final TransactionLedgerDao _dao;

  Future<ApiResult<int>> execute({int limit = 100}) async {
    final pendingRes = await _bridge.getPendingStaging(limit: limit);
    if (!pendingRes.success) {
      return ApiResult.fail(
        message: pendingRes.message,
        code: pendingRes.primaryErrorCode,
      );
    }
    final items = (pendingRes.data ?? const <StagingNotificationModel>[])
        .where((e) => e.parseStatus == StagingParseStatus.parsedReady)
        .toList();
    if (items.isEmpty) return ApiResult.ok(0, message: 'No pending notifications.');

    final threshold = await _loadThresholdIdr();
    final ackIds = <int>[];
    var touchedConfirmed = false;

    try {
      await _db.transaction(() async {
        for (final item in items) {
          if (await _processItem(item, threshold)) touchedConfirmed = true;
          ackIds.add(item.id);
        }
        if (touchedConfirmed) {
          await _dao.markConfirmedLedgerMutated(DateTime.now().millisecondsSinceEpoch);
        }
      });
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to commit staging transactions to local ledger.',
        code: 'DRAIN_COMMIT_ERROR',
      );
    }

    if (ackIds.isNotEmpty) {
      await _bridge.ackDrained(ackIds, purgeDays: 7);
    }
    return ApiResult.ok(ackIds.length, message: 'Synced ${ackIds.length} notification(s).');
  }

  Future<bool> _processItem(StagingNotificationModel item, int thresholdIdr) async {
    final existing = await (_db.select(_db.transactionsTable)
          ..where(
            (t) =>
                t.notificationHash.equals(item.fingerprintHash) |
                t.pairedNotificationHash.equals(item.fingerprintHash),
          ))
        .getSingleOrNull();
    if (existing != null) return false;

    final accountId = await _resolveAccountId(item.matchedAccountId);
    final type = item.parsedType ?? TransactionType.expense;
    final currency = (item.parsedCurrency ?? 'IDR').toUpperCase();
    final isFx = currency != 'IDR';
    final amountIdr = item.parsedAmountIdr;
    if (!isFx && (amountIdr == null || amountIdr <= 0)) return false;

    final occurredMs = item.postedAt.millisecondsSinceEpoch;
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    if (!isFx && amountIdr != null) {
      final paired = await _matcher.tryPairTransfer(
        incomingType: type,
        amountIdr: amountIdr,
        incomingAccountId: accountId,
        occurredMs: occurredMs,
        fingerprintHash: item.fingerprintHash,
        nowMs: nowMs,
      );
      if (paired) return true;
    }

    final status = isFx
        ? TransactionStatus.pendingConfirmation
        : (type == TransactionType.expense && (amountIdr ?? 0) >= thresholdIdr
            ? TransactionStatus.pendingConfirmation
            : TransactionStatus.confirmed);
    final rawMerchant = (item.parsedMerchant ?? item.appLabel).trim();
    final safeMerchant =
        rawMerchant.length >= 2 ? rawMerchant : '${item.appLabel} Transaction';
    final categoryId = type == TransactionType.transfer
        ? null
        : await _matcher.resolveCategoryId(safeMerchant, type);

    await _db.into(_db.transactionsTable).insert(
      TransactionsTableCompanion.insert(
        id: 'tx_n_${item.id}_$nowMs',
        type: type.name,
        status: NoeDbMappers.txStatusDb(status),
        amount: Value<int?>(amountIdr),
        currencyCode: Value<String>(currency),
        originalAmountMinor: Value<int?>(item.parsedOriginalMinor),
        accountId: accountId,
        destinationAccountId: const Value<String?>(null),
        categoryId: Value<String?>(categoryId),
        merchantName: safeMerchant,
        note: Value<String>(
          isFx ? 'Offline FX ($currency) awaiting IDR confirmation' : '',
        ),
        occurredAt: occurredMs,
        sourceType: 'notification',
        notificationHash: Value<String?>(item.fingerprintHash),
        pairedNotificationHash: const Value<String?>(null),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
      mode: InsertMode.insertOrIgnore,
    );
    return status == TransactionStatus.confirmed;
  }

  Future<String> _resolveAccountId(String? candidateId) async {
    if (candidateId != null && candidateId.isNotEmpty) {
      final exists = await (_db.select(_db.accountsTable)
            ..where((t) => t.id.equals(candidateId)))
          .getSingleOrNull();
      if (exists != null) return exists.id;
    }
    final first = await (_db.select(_db.accountsTable)..limit(1)).getSingleOrNull();
    return first?.id ?? 'acc_cash';
  }

  Future<int> _loadThresholdIdr() async {
    final row = await (_db.select(_db.appSettingsTable)
          ..where((t) => t.key.equals('large_amount_threshold_idr')))
        .getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 500000;
  }
}
