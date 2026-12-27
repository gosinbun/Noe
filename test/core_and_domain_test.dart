import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/core/utils/hash_utils.dart';
import 'package:noe/data/stubs/stub_category_repository.dart';
import 'package:noe/data/stubs/stub_csv_and_bridge_repository.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/data/stubs/stub_transaction_repository.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/usecases/test_parser_rule_usecase.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats IDR uniformly across expense, income, transfer, and millions', () {
      expect(CurrencyFormatter.formatIdr(125000000), 'Rp 125.000.000');
      expect(CurrencyFormatter.formatSignedIdr(TransactionType.expense, 60000), '-Rp 60.000');
      expect(CurrencyFormatter.formatSignedIdr(TransactionType.income, 12500000), '+Rp 12.500.000');
      expect(CurrencyFormatter.formatSignedIdr(TransactionType.transfer, 500000), '⇄ Rp 500.000');
    });

    test('formats offline FX pending values without IDR', () {
      expect(CurrencyFormatter.formatForeignAmount('USD', 999), 'USD 9.99');
      expect(CurrencyFormatter.formatForeignAmount('JPY', 1500), 'JPY 1.500');
      final fxTx = TransactionModel(
        id: 'fx_1',
        type: TransactionType.expense,
        status: TransactionStatus.pendingConfirmation,
        amountIdr: null,
        currencyCode: 'USD',
        originalAmountMinor: 999,
        accountId: 'acc_jago_main',
        merchantName: 'Spotify',
        note: '',
        occurredAt: DateTime(2026, 12, 22),
        sourceType: TransactionSourceType.notification,
        createdAt: DateTime(2026, 12, 22),
        updatedAt: DateTime(2026, 12, 22),
      );
      expect(CurrencyFormatter.formatTransactionAmount(fxTx), 'USD 9.99');
    });
  });

  group('AnonymizedSummaryPayload & HashUtils', () {
    test('canonical JSON contains zero PII and deterministic hash independent of key order', () {
      const p1 = AnonymizedSummaryPayload(
        period: '2026-12',
        periodType: AiPeriodType.monthly,
        expenseIdr: 1000000,
        incomeIdr: 12500000,
        netCashflowIdr: 11500000,
        internalTransfersExcludedIdr: 2000000,
        expenseTransactionCount: 6,
        expenseChangePctVsPrevPeriod: -12.4,
        expenseByCategoryIdr: <String, int>{'Transport': 300000, 'Food': 700000},
      );
      const p2 = AnonymizedSummaryPayload(
        period: '2026-12',
        periodType: AiPeriodType.monthly,
        expenseIdr: 1000000,
        incomeIdr: 12500000,
        netCashflowIdr: 11500000,
        internalTransfersExcludedIdr: 2000000,
        expenseTransactionCount: 6,
        expenseChangePctVsPrevPeriod: -12.4,
        expenseByCategoryIdr: <String, int>{'Food': 700000, 'Transport': 300000},
      );

      final encoded = jsonEncode(p1.toCanonicalMap());
      expect(encoded.contains('merchant_name'), isFalse);
      expect(encoded.contains('body_masked'), isFalse);
      expect(encoded.contains('account_name'), isFalse);
      expect(
        HashUtils.canonicalJsonHash(p1.toCanonicalMap()),
        HashUtils.canonicalJsonHash(p2.toCanonicalMap()),
      );
    });
  });

  group('TestParserRuleUseCase', () {
    const useCase = TestParserRuleUseCase();

    test('filters Shopee promo in RAM, extracts Jago Pocket & detects FX offline', () {
      final store = StubDatastore();
      final jagoAccs = store.accounts.where((a) => a.accountGroupId == 'grp_jago').toList();

      final promoRes = useCase.execute(
        sourceId: 'src_shopee',
        titleText: 'Promo',
        bodyText: 'Flash Sale! Voucher Cashback Rp 50.000',
        allRules: store.parserRules,
        groupAccounts: const [],
        largeAmountThresholdIdr: 500000,
      );
      expect(promoRes.outcome, ParserTestOutcome.ignoredPromo);

      final jagoRes = useCase.execute(
        sourceId: 'src_jago',
        titleText: 'QRIS',
        bodyText: 'QRIS payment successful Rp 55.000 at FORE from Pocket Food',
        allRules: store.parserRules,
        groupAccounts: jagoAccs,
        largeAmountThresholdIdr: 500000,
      );
      expect(jagoRes.outcome, ParserTestOutcome.parsed);
      expect(jagoRes.parsedAmountIdr, 55000);
      expect(jagoRes.detectedPocketName, 'Jago • Food Pocket');

      final fxRes = useCase.execute(
        sourceId: 'src_jago',
        titleText: 'Debit',
        bodyText: 'Debit payment successful USD 9.99 at Spotify',
        allRules: store.parserRules,
        groupAccounts: jagoAccs,
        largeAmountThresholdIdr: 500000,
      );
      expect(fxRes.outcome, ParserTestOutcome.parsed);
      expect(fxRes.parsedCurrency, 'USD');
      expect(fxRes.parsedOriginalMinor, 999);
      expect(fxRes.parsedAmountIdr, isNull);
      expect(fxRes.triggersLargeConfirm, isTrue);
    });

    test('rejects invalid or overly long regex patterns', () {
      expect(useCase.validatePattern('[unclosed'), isNotNull);
      expect(useCase.validatePattern('a' * 257), isNotNull);
      expect(useCase.validatePattern(r'rp\s?([\d.,]+)'), isNull);
    });
  });

  group('Stub Repository Business Contracts', () {
    test('offline FX requires IDR amount before confirming, and system category is protected', () async {
      final store = StubDatastore();
      final txRepo = StubTransactionRepository(store);
      final catRepo = StubCategoryRepository(store);
      final csvRepo = StubCsvExportRepository(store);

      final failFx = await txRepo.confirmPending(
        transactionId: 'tx_5',
        targetType: TransactionType.expense,
      );
      expect(failFx.success, isFalse);
      expect(failFx.primaryErrorCode, 'FX_IDR_REQUIRED');

      final okFx = await txRepo.confirmPending(
        transactionId: 'tx_5',
        targetType: TransactionType.expense,
        resolvedAmountIdr: 164000,
      );
      expect(okFx.success, isTrue);
      expect(okFx.data?.amountIdr, 164000);

      final protectedCat = await catRepo.archiveCategory('cat_other');
      expect(protectedCat.success, isFalse);
      expect(protectedCat.primaryErrorCode, 'SYSTEM_CATEGORY_PROTECTED');

      final exportRes = await csvRepo.exportCsv(
        scope: CsvExportScope.all,
        deliveryMethod: CsvDeliveryMethod.shareSheet,
        periodStart: DateTime(2020),
        periodEnd: DateTime(2030),
      );
      expect(exportRes.success, isTrue);
      expect(exportRes.data?.fileUri, isNull);

      final syncedStatus = await csvRepo.checkOutdatedStatus();
      expect(syncedStatus.data?.isOutdated, isFalse);

      // Rejecting pending promo must NOT mark CSV outdated
      await txRepo.rejectPending('tx_4');
      final afterReject = await csvRepo.checkOutdatedStatus();
      expect(afterReject.data?.isOutdated, isFalse);

      // Hard deleting a confirmed tx MUST mark CSV outdated
      await txRepo.deleteTransaction('tx_1');
      final afterDelete = await csvRepo.checkOutdatedStatus();
      expect(afterDelete.data?.isOutdated, isTrue);
    });
  });
}
