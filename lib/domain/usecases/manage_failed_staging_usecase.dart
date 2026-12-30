import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/repositories/transaction_repository.dart';

/// Separate lifecycle manager for `parse_failed` items (`ARCHITECTURE.md §4.1`):
/// Commits manual entry to `noe_main.db` FIRST, then marks `resolved_manual` in Kotlin.
final class ManageFailedStagingUseCase {
  const ManageFailedStagingUseCase(this._txRepo, this._bridge);

  final TransactionRepository _txRepo;
  final NativeBridgeRepository _bridge;

  Future<ApiResult<List<StagingNotificationModel>>> fetchFailed({int limit = 100}) {
    return _bridge.getFailedStaging(limit: limit);
  }

  Future<ApiResult<TransactionModel>> resolveManually({
    required int stagingId,
    required String notificationHash,
    required TransactionType type,
    required int amountIdr,
    required String merchantName,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required DateTime occurredAt,
    required String note,
  }) async {
    final saved = await _txRepo.saveManualTransaction(
      type: type,
      amountIdr: amountIdr,
      merchantName: merchantName,
      accountId: accountId,
      destinationAccountId: destinationAccountId,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: note,
      sourceType: TransactionSourceType.manualFromFailedParse,
      notificationHash: notificationHash,
    );
    if (!saved.success) return saved;
    await _bridge.resolveFailedStaging(stagingId, purgeDays: 7);
    return saved;
  }

  Future<ApiResult<bool>> dismiss(int stagingId) {
    return _bridge.dismissFailedStaging(stagingId, purgeDays: 7);
  }
}
