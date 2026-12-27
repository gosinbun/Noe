import 'package:noe/domain/entities/noe_enums.dart';

/// Model transaksi utama sesuai SCHEMA.md §3.5 & §4.1.
final class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.status,
    this.amountIdr,
    required this.currencyCode,
    this.originalAmountMinor,
    required this.accountId,
    this.destinationAccountId,
    this.categoryId,
    required this.merchantName,
    required this.note,
    required this.occurredAt,
    required this.sourceType,
    this.notificationHash,
    this.pairedNotificationHash,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final TransactionType type;
  final TransactionStatus status;

  /// Wajib > 0 untuk status confirmed & semua transaksi IDR;
  /// hanya boleh null saat pendingConfirmation && currencyCode != 'IDR'.
  final int? amountIdr;
  final String currencyCode;
  final int? originalAmountMinor;
  final String accountId;
  final String? destinationAccountId;
  final String? categoryId;
  final String merchantName;
  final String note;
  final DateTime occurredAt;
  final TransactionSourceType sourceType;
  final String? notificationHash;
  final String? pairedNotificationHash;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isForeignCurrency => currencyCode.toUpperCase() != 'IDR';
  bool get isPairedTransfer => pairedNotificationHash != null;

  TransactionModel copyWith({
    TransactionType? type,
    TransactionStatus? status,
    int? amountIdr,
    bool clearAmountIdr = false,
    String? currencyCode,
    int? originalAmountMinor,
    String? accountId,
    String? destinationAccountId,
    bool clearDestinationAccount = false,
    String? categoryId,
    bool clearCategory = false,
    String? merchantName,
    String? note,
    DateTime? occurredAt,
    String? pairedNotificationHash,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id,
      type: type ?? this.type,
      status: status ?? this.status,
      amountIdr: clearAmountIdr ? null : (amountIdr ?? this.amountIdr),
      currencyCode: currencyCode ?? this.currencyCode,
      originalAmountMinor: originalAmountMinor ?? this.originalAmountMinor,
      accountId: accountId ?? this.accountId,
      destinationAccountId: clearDestinationAccount
          ? null
          : (destinationAccountId ?? this.destinationAccountId),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      merchantName: merchantName ?? this.merchantName,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      sourceType: sourceType,
      notificationHash: notificationHash,
      pairedNotificationHash:
          pairedNotificationHash ?? this.pairedNotificationHash,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Model aturan parser notifikasi sesuai SCHEMA.md §3.6 & §4.1.
final class ParserRuleModel {
  const ParserRuleModel({
    required this.id,
    required this.sourceId,
    this.targetAccountId,
    required this.ruleName,
    required this.direction,
    this.matchTitlePattern,
    required this.matchBodyPattern,
    this.amountRegex,
    this.currencyRegex,
    this.merchantRegex,
    this.pocketRegex,
    required this.priority,
    required this.isActive,
    required this.isCustom,
    required this.updatedAt,
  });

  final String id;
  final String sourceId;
  final String? targetAccountId;
  final String ruleName;
  final RuleDirection direction;
  final String? matchTitlePattern;
  final String matchBodyPattern;
  final String? amountRegex;
  final String? currencyRegex;
  final String? merchantRegex;
  final String? pocketRegex;
  final int priority;
  final bool isActive;
  final bool isCustom;
  final DateTime updatedAt;

  ParserRuleModel copyWith({
    String? sourceId,
    String? targetAccountId,
    bool clearTargetAccount = false,
    String? ruleName,
    RuleDirection? direction,
    String? matchTitlePattern,
    bool clearMatchTitle = false,
    String? matchBodyPattern,
    String? amountRegex,
    bool clearAmountRegex = false,
    String? currencyRegex,
    bool clearCurrencyRegex = false,
    String? merchantRegex,
    bool clearMerchantRegex = false,
    String? pocketRegex,
    bool clearPocketRegex = false,
    int? priority,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return ParserRuleModel(
      id: id,
      sourceId: sourceId ?? this.sourceId,
      targetAccountId: clearTargetAccount
          ? null
          : (targetAccountId ?? this.targetAccountId),
      ruleName: ruleName ?? this.ruleName,
      direction: direction ?? this.direction,
      matchTitlePattern: clearMatchTitle
          ? null
          : (matchTitlePattern ?? this.matchTitlePattern),
      matchBodyPattern: matchBodyPattern ?? this.matchBodyPattern,
      amountRegex: clearAmountRegex ? null : (amountRegex ?? this.amountRegex),
      currencyRegex: clearCurrencyRegex
          ? null
          : (currencyRegex ?? this.currencyRegex),
      merchantRegex: clearMerchantRegex
          ? null
          : (merchantRegex ?? this.merchantRegex),
      pocketRegex: clearPocketRegex ? null : (pocketRegex ?? this.pocketRegex),
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      isCustom: isCustom,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Pemetaan auto-learn merchant → kategori terpisah per `kind` (SCHEMA.md §3.7).
final class MerchantCategoryRuleModel {
  const MerchantCategoryRuleModel({
    required this.id,
    required this.keywordPattern,
    required this.kind,
    required this.categoryId,
    required this.matchCount,
    required this.isAutoLearned,
    required this.updatedAt,
  });

  final String id;
  final String keywordPattern;
  final CategoryKind kind;
  final String categoryId;
  final int matchCount;
  final bool isAutoLearned;
  final DateTime updatedAt;
}
