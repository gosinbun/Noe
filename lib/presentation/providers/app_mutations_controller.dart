import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/repository_providers.dart';

/// Aksi mutasi buku besar & konfigurasi (≤ 200 baris, 0 logika bisnis di `build()`).
final Provider<AppMutationsController> appMutationsProvider =
    Provider<AppMutationsController>(AppMutationsController.new);

final class AppMutationsController {
  const AppMutationsController(this._ref);

  final Ref _ref;

  Future<ApiResult<T>> _after<T>(Future<ApiResult<T>> future) async {
    final res = await future;
    if (res.success) await _ref.read(appStateProvider.notifier).reload();
    return res;
  }

  Future<ApiResult<TransactionModel>> saveTransaction({
    String? existingId,
    int? failedStagingId,
    String? failedNotificationHash,
    required TransactionType type,
    required int amountIdr,
    required String merchantName,
    required String accountId,
    String? destinationAccountId,
    String? categoryId,
    required DateTime occurredAt,
    required String note,
  }) async {
    final res = await _ref.read(transactionRepositoryProvider).saveManualTransaction(
      existingId: existingId,
      type: type,
      amountIdr: amountIdr,
      merchantName: merchantName,
      accountId: accountId,
      destinationAccountId: destinationAccountId,
      categoryId: categoryId,
      occurredAt: occurredAt,
      note: note,
      sourceType: failedStagingId != null
          ? TransactionSourceType.manualFromFailedParse
          : TransactionSourceType.manual,
      notificationHash: failedNotificationHash,
    );
    if (res.success && failedStagingId != null) {
      await _ref
          .read(nativeBridgeRepositoryProvider)
          .resolveFailedStaging(failedStagingId);
    }
    if (res.success) await _ref.read(appStateProvider.notifier).reload();
    return res;
  }

  Future<ApiResult<TransactionModel>> confirmPending({
    required String transactionId,
    required TransactionType targetType,
    int? resolvedAmountIdr,
    String? destinationAccountId,
  }) => _after(
    _ref.read(transactionRepositoryProvider).confirmPending(
      transactionId: transactionId,
      targetType: targetType,
      resolvedAmountIdr: resolvedAmountIdr,
      destinationAccountId: destinationAccountId,
    ),
  );

  Future<ApiResult<void>> rejectPending(String transactionId) =>
      _after(_ref.read(transactionRepositoryProvider).rejectPending(transactionId));

  Future<ApiResult<void>> deleteTransaction(String transactionId) =>
      _after(_ref.read(transactionRepositoryProvider).deleteTransaction(transactionId));

  Future<ApiResult<bool>> dismissFailedStaging(int stagingId) =>
      _after(_ref.read(nativeBridgeRepositoryProvider).dismissFailedStaging(stagingId));

  Future<ApiResult<AccountModel>> saveAccount({
    String? existingId,
    required String accountGroupId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  }) {
    final repo = _ref.read(accountRepositoryProvider);
    return _after(
      existingId == null
          ? repo.createAccount(
              accountGroupId: accountGroupId,
              name: name,
              subAccountAliases: subAccountAliases,
              ownerAliases: ownerAliases,
            )
          : repo.updateAccount(
              accountId: existingId,
              name: name,
              subAccountAliases: subAccountAliases,
              ownerAliases: ownerAliases,
            ),
    );
  }

  Future<ApiResult<void>> archiveAccount(String accountId) =>
      _after(_ref.read(accountRepositoryProvider).archiveAccount(accountId));

  Future<ApiResult<CategoryModel>> saveCategory({
    String? existingId,
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorHex,
  }) => _after(
    _ref.read(categoryRepositoryProvider).saveCategory(
      existingId: existingId,
      name: name,
      kind: kind,
      iconKey: iconKey,
      colorHex: colorHex,
    ),
  );

  Future<ApiResult<void>> archiveCategory(String categoryId) =>
      _after(_ref.read(categoryRepositoryProvider).archiveCategory(categoryId));

  Future<ApiResult<NotificationSourceModel>> toggleSource(
    String sourceId,
    bool enabled,
  ) => _after(
    _ref.read(sourceRuleRepositoryProvider).toggleSource(
      sourceId: sourceId,
      isEnabled: enabled,
    ),
  );

  Future<ApiResult<ParserRuleModel>> saveParserRule(ParserRuleModel rule) =>
      _after(_ref.read(sourceRuleRepositoryProvider).saveParserRule(rule));

  Future<ApiResult<void>> deleteParserRule(String ruleId) =>
      _after(_ref.read(sourceRuleRepositoryProvider).deleteParserRule(ruleId));

  Future<ApiResult<CsvExportLogModel>> exportCsv({
    required CsvExportScope scope,
    required CsvDeliveryMethod deliveryMethod,
    int? targetYear,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) => _after(
    _ref.read(csvExportRepositoryProvider).exportCsv(
      scope: scope,
      deliveryMethod: deliveryMethod,
      targetYear: targetYear,
      periodStart: periodStart,
      periodEnd: periodEnd,
    ),
  );

  Future<ApiResult<void>> saveSecurity({
    required int largeAmountThresholdIdr,
    required bool biometricLockEnabled,
    required List<String> globalOwnerAliases,
    String? newGeminiApiKey,
  }) async {
    final res = await _after(
      _ref.read(settingsSecurityRepositoryProvider).saveSecurityAndAliases(
        largeAmountThresholdIdr: largeAmountThresholdIdr,
        biometricLockEnabled: biometricLockEnabled,
        globalOwnerAliases: globalOwnerAliases,
        newGeminiApiKey: newGeminiApiKey,
      ),
    );
    return res.success
        ? ApiResult.ok(null, message: res.message)
        : ApiResult.fail(message: res.message, code: res.primaryErrorCode);
  }
}
