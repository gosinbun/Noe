import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Pure typed mappers between Drift rows (`noe_main.db`) and immutable domain models.
final class NoeDbMappers {
  const NoeDbMappers._();

  static List<String> splitCsvList(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  static AccountGroupModel toAccountGroup(AccountGroupRow r) =>
      AccountGroupModel(
        id: r.id,
        name: r.name,
        groupType: switch (r.groupType) {
          'bank' => AccountGroupType.bank,
          'ewallet' => AccountGroupType.ewallet,
          _ => AccountGroupType.cash,
        },
        iconKey: r.iconKey,
        colorHex: r.colorHex,
        isArchived: r.isArchived,
        sortOrder: r.sortOrder,
        createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
      );

  static AccountModel toAccount(AccountRow r) => AccountModel(
    id: r.id,
    accountGroupId: r.accountGroupId,
    name: r.name,
    subAccountAliases: splitCsvList(r.subAccountAliases),
    ownerAliases: splitCsvList(r.ownerAliases),
    isDefaultInGroup: r.isDefaultInGroup,
    isArchived: r.isArchived,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
  );

  static NotificationSourceModel toSource(NotificationSourceRow r) =>
      NotificationSourceModel(
        id: r.id,
        packageName: r.packageName,
        appLabel: r.appLabel,
        accountGroupId: r.accountGroupId,
        defaultAccountId: r.defaultAccountId,
        isEnabled: r.isEnabled,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
      );

  static CategoryModel toCategory(CategoryRow r) => CategoryModel(
    id: r.id,
    name: r.name,
    kind: r.kind == 'income' ? CategoryKind.income : CategoryKind.expense,
    iconKey: r.iconKey,
    colorHex: r.colorHex,
    isSystemDefault: r.isSystemDefault,
    isArchived: r.isArchived,
    sortOrder: r.sortOrder,
  );

  static TransactionModel toTransaction(TransactionRow r) => TransactionModel(
    id: r.id,
    type: switch (r.type) {
      'transfer' => TransactionType.transfer,
      'income' => TransactionType.income,
      _ => TransactionType.expense,
    },
    status: switch (r.status) {
      'pending_confirmation' => TransactionStatus.pendingConfirmation,
      'rejected' => TransactionStatus.rejected,
      _ => TransactionStatus.confirmed,
    },
    amountIdr: r.amount,
    currencyCode: r.currencyCode,
    originalAmountMinor: r.originalAmountMinor,
    accountId: r.accountId,
    destinationAccountId: r.destinationAccountId,
    categoryId: r.categoryId,
    merchantName: r.merchantName,
    note: r.note,
    occurredAt: DateTime.fromMillisecondsSinceEpoch(r.occurredAt),
    sourceType: switch (r.sourceType) {
      'notification' => TransactionSourceType.notification,
      'manual_from_failed_parse' => TransactionSourceType.manualFromFailedParse,
      _ => TransactionSourceType.manual,
    },
    notificationHash: r.notificationHash,
    pairedNotificationHash: r.pairedNotificationHash,
    createdAt: DateTime.fromMillisecondsSinceEpoch(r.createdAt),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
  );

  static ParserRuleModel toParserRule(ParserRuleRow r) => ParserRuleModel(
    id: r.id,
    sourceId: r.sourceId,
    targetAccountId: r.targetAccountId,
    ruleName: r.ruleName,
    direction: switch (r.direction) {
      'transfer' => RuleDirection.transfer,
      'income' => RuleDirection.income,
      'ignore_promo' => RuleDirection.ignorePromo,
      _ => RuleDirection.expense,
    },
    matchTitlePattern: r.matchTitlePattern,
    matchBodyPattern: r.matchBodyPattern,
    amountRegex: r.amountRegex,
    currencyRegex: r.currencyRegex,
    merchantRegex: r.merchantRegex,
    pocketRegex: r.pocketRegex,
    priority: r.priority,
    isActive: r.isActive,
    isCustom: r.isCustom,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(r.updatedAt),
  );

  static AiSummaryModel toAiSummary(AiSummaryRow r) => AiSummaryModel(
    id: r.id,
    periodType: switch (r.periodType) {
      'weekly' => AiPeriodType.weekly,
      'yearly' => AiPeriodType.yearly,
      _ => AiPeriodType.monthly,
    },
    periodStart: DateTime.fromMillisecondsSinceEpoch(r.periodStart),
    periodEnd: DateTime.fromMillisecondsSinceEpoch(r.periodEnd),
    anonymizedPayloadHash: r.anonymizedPayloadHash,
    summaryMarkdown: r.summaryMarkdown,
    modelName: r.modelName,
    tokenUsageEstimate: r.tokenUsageEstimate,
    generatedAt: DateTime.fromMillisecondsSinceEpoch(r.generatedAt),
  );

  static CsvExportLogModel toCsvLog(CsvExportLogRow r) => CsvExportLogModel(
    id: r.id,
    exportScope: switch (r.exportScope) {
      'yearly_archive' => CsvExportScope.yearlyArchive,
      'all' => CsvExportScope.all,
      _ => CsvExportScope.manualRange,
    },
    deliveryMethod: r.deliveryMethod == 'share_sheet'
        ? CsvDeliveryMethod.shareSheet
        : CsvDeliveryMethod.saf,
    targetYear: r.targetYear,
    periodStart: DateTime.fromMillisecondsSinceEpoch(r.periodStart),
    periodEnd: DateTime.fromMillisecondsSinceEpoch(r.periodEnd),
    rowCount: r.rowCount,
    fileName: r.fileName,
    fileUri: r.fileUri,
    exportedAt: DateTime.fromMillisecondsSinceEpoch(r.exportedAt),
  );

  static String txStatusDb(TransactionStatus s) => switch (s) {
    TransactionStatus.confirmed => 'confirmed',
    TransactionStatus.pendingConfirmation => 'pending_confirmation',
    TransactionStatus.rejected => 'rejected',
  };

  static String txSourceDb(TransactionSourceType s) => switch (s) {
    TransactionSourceType.notification => 'notification',
    TransactionSourceType.manual => 'manual',
    TransactionSourceType.manualFromFailedParse => 'manual_from_failed_parse',
  };

  static String ruleDirectionDb(RuleDirection d) => switch (d) {
    RuleDirection.expense => 'expense',
    RuleDirection.transfer => 'transfer',
    RuleDirection.income => 'income',
    RuleDirection.ignorePromo => 'ignore_promo',
  };

  static String csvScopeDb(CsvExportScope s) => switch (s) {
    CsvExportScope.yearlyArchive => 'yearly_archive',
    CsvExportScope.manualRange => 'manual_range',
    CsvExportScope.all => 'all',
  };

  static String csvDeliveryDb(CsvDeliveryMethod m) => switch (m) {
    CsvDeliveryMethod.saf => 'saf',
    CsvDeliveryMethod.shareSheet => 'share_sheet',
  };
}
