import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Seed transactions (Nov–Dec 2026 incl. offline FX `amountIdr: null`), rules, staging, & CSV logs.
final class StubSeedLedger {
  const StubSeedLedger._();

  static List<TransactionModel> transactions() => <TransactionModel>[
    _tx('tx_1', TransactionType.expense, TransactionStatus.confirmed, 42000, 'acc_jago_food', 'cat_food', 'Kopi Kenangan Sudirman', 'QRIS Food Pocket', DateTime(2026, 12, 22, 14, 15)),
    _tx('tx_2', TransactionType.expense, TransactionStatus.confirmed, 28500, 'acc_gopay', 'cat_transport', 'GoRide • MRT Station', '', DateTime(2026, 12, 22, 9, 5)),
    _tx('tx_3', TransactionType.transfer, TransactionStatus.confirmed, 1500000, 'acc_bca', null, 'Top-Up Jago Pocket', 'Auto-paired 2-way (BCA + Jago)', DateTime(2026, 12, 22, 8, 10), destId: 'acc_jago_main', pairedHash: 'pair_bca_jago_1'),
    _tx('tx_4', TransactionType.expense, TransactionStatus.pendingConfirmation, 1250000, 'acc_bca', 'cat_shopping', 'Tokopedia • Mechanical Keyboard', 'Exceeds Rp 500.000 threshold', DateTime(2026, 12, 22, 13, 40)),
    TransactionModel(
      id: 'tx_5',
      type: TransactionType.expense,
      status: TransactionStatus.pendingConfirmation,
      amountIdr: null,
      currencyCode: 'USD',
      originalAmountMinor: 999,
      accountId: 'acc_jago_main',
      categoryId: 'cat_bills',
      merchantName: 'Spotify Premium (FX)',
      note: 'IDR amount unavailable (offline)',
      occurredAt: DateTime(2026, 12, 21, 22, 1),
      sourceType: TransactionSourceType.notification,
      notificationHash: 'hash_fx_spotify_1',
      createdAt: DateTime(2026, 12, 21, 22, 1),
      updatedAt: DateTime(2026, 12, 21, 22, 1),
    ),
    _tx('tx_6', TransactionType.expense, TransactionStatus.confirmed, 185000, 'acc_jago_food', 'cat_food', 'Sushi Tei Grand Indonesia', 'Dinner', DateTime(2026, 12, 21, 19, 42)),
    _tx('tx_7', TransactionType.expense, TransactionStatus.confirmed, 312000, 'acc_jago_trans', 'cat_transport', 'Shell V-Power Kuningan', 'Weekly fuel', DateTime(2026, 12, 21, 17, 20)),
    _tx('tx_8', TransactionType.transfer, TransactionStatus.confirmed, 500000, 'acc_jago_main', null, 'GoPay Top-Up', 'Auto-detected own e-wallet', DateTime(2026, 12, 21, 11, 5), destId: 'acc_gopay', pairedHash: 'pair_jago_gopay_1'),
    _tx('tx_9', TransactionType.income, TransactionStatus.confirmed, 12500000, 'acc_bca', 'cat_salary', 'Incoming Transfer • Payroll', 'Monthly salary', DateTime(2026, 12, 20, 9, 0)),
    _tx('tx_10', TransactionType.expense, TransactionStatus.confirmed, 465000, 'acc_bca', 'cat_bills', 'PLN Electricity Bill', 'Monthly utility bill', DateTime(2026, 12, 20, 10, 30)),
    _tx('tx_11', TransactionType.expense, TransactionStatus.confirmed, 245000, 'acc_spay', 'cat_shopping', 'ShopeePay • Home Supplies', '', DateTime(2026, 12, 19, 16, 12)),
    _tx('tx_12', TransactionType.expense, TransactionStatus.confirmed, 138000, 'acc_ovo', 'cat_health', 'K-24 Pharmacy Tebet', 'Vitamins', DateTime(2026, 12, 18, 18, 5)),
    _tx('tx_13', TransactionType.expense, TransactionStatus.confirmed, 35000, 'acc_cash', 'cat_food', 'Street Fried Rice', 'Manual cash entry', DateTime(2026, 12, 18, 20, 40), src: TransactionSourceType.manual),
    _tx('tx_prev_1', TransactionType.expense, TransactionStatus.confirmed, 890000, 'acc_jago_food', 'cat_food', 'Ranch Market Groceries', 'November groceries', DateTime(2026, 11, 24, 18, 10)),
    _tx('tx_prev_2', TransactionType.expense, TransactionStatus.confirmed, 760000, 'acc_bca', 'cat_bills', 'Fiber Internet & Utilities', 'Recurring bills', DateTime(2026, 11, 15, 11, 30)),
    _tx('tx_prev_3', TransactionType.income, TransactionStatus.confirmed, 12500000, 'acc_bca', 'cat_salary', 'Incoming Transfer • Nov Payroll', 'Monthly salary', DateTime(2026, 11, 20, 9, 0)),
  ];

  static List<StagingNotificationModel> failedStaging() => <StagingNotificationModel>[
    StagingNotificationModel(
      id: 41,
      sbnKey: '0|com.jago.digitalBanking|1041|null',
      packageName: 'com.jago.digitalBanking',
      appLabel: 'Bank Jago',
      titleMasked: 'QRIS Payment Successful',
      bodyMasked: 'Payment Rp74.500 at SATE HOUSE *** via Pocket [unrecognized new template]',
      postedAt: DateTime(2026, 12, 22, 12, 18),
      fingerprintHash: 'fp_jago_fail_41',
      parseStatus: StagingParseStatus.parseFailed,
      parsedType: TransactionType.expense,
      parsedAmountIdr: 74500,
      matchedAccountId: 'acc_jago_food',
      errorReason: 'Merchant pattern changed after bank app update',
      createdAt: DateTime(2026, 12, 22, 12, 18),
    ),
  ];

  static List<ParserRuleModel> parserRules() {
    final now = DateTime(2026, 12, 1);
    return <ParserRuleModel>[
      ParserRuleModel(
        id: 'rule_1', sourceId: 'src_shopee', ruleName: 'Shopee Promo / Shipping Filter',
        direction: RuleDirection.ignorePromo,
        matchBodyPattern: r'(flash sale|voucher|cashback|paket.*dikirim|diskon|discount)',
        priority: 1, isActive: true, isCustom: false, updatedAt: now,
      ),
      ParserRuleModel(
        id: 'rule_2', sourceId: 'src_jago', ruleName: 'Bank Jago QRIS / Debit / FX',
        direction: RuleDirection.expense,
        matchBodyPattern: r'(qris|bayar|transaksi|debit|payment)',
        amountRegex: r'rp\s?([\d.,]+)',
        currencyRegex: r'(USD|SGD|EUR|GBP|JPY|AUD|MYR)\s?([\d.,]+)',
        merchantRegex: r'(?:di|at)\s+([^\n]+)',
        pocketRegex: r'(?:kantong|pocket)\s+([a-z0-9 ]+)',
        priority: 10, isActive: true, isCustom: false, updatedAt: now,
      ),
      ParserRuleModel(
        id: 'rule_3', sourceId: 'src_bca', ruleName: 'BCA Own-Account Transfer',
        direction: RuleDirection.transfer,
        matchBodyPattern: r'(transfer|top.?up).*(jago|gopay|ovo|dana|jimmy)',
        amountRegex: r'rp\s?([\d.,]+)',
        priority: 5, isActive: true, isCustom: false, updatedAt: now,
      ),
      ParserRuleModel(
        id: 'rule_4', sourceId: 'src_gopay', ruleName: 'GoPay Payment Confirmed',
        direction: RuleDirection.expense,
        matchBodyPattern: r'(pembayaran|berhasil|bayar|payment)',
        amountRegex: r'rp\s?([\d.,]+)',
        priority: 10, isActive: true, isCustom: false, updatedAt: now,
      ),
    ];
  }

  static List<CsvExportLogModel> csvLogs() => <CsvExportLogModel>[
    CsvExportLogModel(
      id: 'csv_1', exportScope: CsvExportScope.yearlyArchive,
      deliveryMethod: CsvDeliveryMethod.saf, targetYear: 2025,
      periodStart: DateTime(2025, 1, 1), periodEnd: DateTime(2025, 12, 31, 23, 59),
      rowCount: 1428, fileName: 'noe_archive_2025.csv',
      fileUri: 'content://downloads/Noe/noe_archive_2025.csv',
      exportedAt: DateTime(2026, 1, 1, 9, 12),
    ),
    CsvExportLogModel(
      id: 'csv_2', exportScope: CsvExportScope.manualRange,
      deliveryMethod: CsvDeliveryMethod.shareSheet, targetYear: 2026,
      periodStart: DateTime(2026, 11, 1), periodEnd: DateTime(2026, 11, 30, 23, 59),
      rowCount: 3, fileName: 'noe_2026_11.csv', fileUri: null,
      exportedAt: DateTime(2026, 12, 1, 18, 45),
    ),
  ];

  static TransactionModel _tx(
    String id, TransactionType type, TransactionStatus status, int amount,
    String accId, String? catId, String merchant, String note, DateTime dt, {
    String? destId,
    String? pairedHash,
    TransactionSourceType src = TransactionSourceType.notification,
  }) => TransactionModel(
    id: id, type: type, status: status, amountIdr: amount, currencyCode: 'IDR',
    accountId: accId, destinationAccountId: destId, categoryId: catId,
    merchantName: merchant, note: note, occurredAt: dt, sourceType: src,
    notificationHash: src == TransactionSourceType.notification ? 'hash_$id' : null,
    pairedNotificationHash: pairedHash, createdAt: dt, updatedAt: dt,
  );
}
