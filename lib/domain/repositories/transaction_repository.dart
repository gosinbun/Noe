import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Kontrak repositori buku besar transaksi (`transactions` & auto-learn kategori).
abstract interface class TransactionRepository {
  Future<ApiResult<List<TransactionModel>>> fetchAll({
    DateTime? monthFilter,
    bool searchAllMonths = false,
  });

  Future<ApiResult<List<TransactionModel>>> fetchPendingConfirmations();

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
  });

  Future<ApiResult<TransactionModel>> confirmPending({
    required String transactionId,
    required TransactionType targetType,
    int? resolvedAmountIdr,
    String? destinationAccountId,
  });

  Future<ApiResult<void>> rejectPending(String transactionId);

  Future<ApiResult<void>> deleteTransaction(String transactionId);
}
