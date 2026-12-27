import 'dart:async';

import 'package:noe/data/stubs/stub_seed_accounts.dart';
import 'package:noe/data/stubs/stub_seed_ledger.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Penyimpanan in-memory terpusat untuk Stub API Layer (Step 4).
/// Diganti oleh Drift `noe_main.db` + Kotlin `MethodChannel` di Step 5 tanpa ubah UI.
final class StubDatastore {
  StubDatastore()
      : accountGroups = StubSeedAccounts.accountGroups(),
        accounts = StubSeedAccounts.accounts(),
        sources = StubSeedAccounts.sources(),
        categories = StubSeedAccounts.categories(),
        transactions = StubSeedLedger.transactions(),
        failedStaging = StubSeedLedger.failedStaging(),
        parserRules = StubSeedLedger.parserRules(),
        csvLogs = StubSeedLedger.csvLogs(),
        aiCache = <String, AiSummaryModel>{},
        merchantRules = <MerchantCategoryRuleModel>[],
        settings = AppSettingsSnapshot(
          largeAmountThresholdIdr: 500000,
          biometricLockEnabled: true,
          globalOwnerAliases: const <String>['Jimmy', 'Own Account'],
          onboardingCompleted: true,
          hasGeminiApiKey: true,
          lastConfirmedLedgerMutatedAt: DateTime(2026, 12, 22, 14, 15),
          lastListenerHealthyAt: DateTime(2026, 12, 22, 16, 30),
        ),
        listenerHealth = ListenerHealthModel(
          permissionGranted: true,
          serviceConnected: true,
          batteryUnrestricted: true,
          lastEventAt: DateTime(2026, 12, 22, 16, 30),
        );

  final List<AccountGroupModel> accountGroups;
  final List<AccountModel> accounts;
  final List<NotificationSourceModel> sources;
  final List<CategoryModel> categories;
  final List<TransactionModel> transactions;
  final List<StagingNotificationModel> failedStaging;
  final List<ParserRuleModel> parserRules;
  final List<CsvExportLogModel> csvLogs;
  final Map<String, AiSummaryModel> aiCache;
  final List<MerchantCategoryRuleModel> merchantRules;
  final StreamController<StagingStreamEvent> eventController =
      StreamController<StagingStreamEvent>.broadcast();

  AppSettingsSnapshot settings;
  ListenerHealthModel listenerHealth;
  LaunchIntentModel pendingLaunchIntent = const LaunchIntentModel();
  String? storedGeminiApiKey = 'AIzaSy-STUB-KEYSTORE-NOE';
  int _seq = 100;

  String nextId(String prefix) {
    _seq += 1;
    return '${prefix}_$_seq';
  }

  void markConfirmedLedgerMutated() {
    settings = settings.copyWith(lastConfirmedLedgerMutatedAt: DateTime.now());
  }

  void learnMerchantCategory({
    required String merchantName,
    required CategoryKind kind,
    required String categoryId,
  }) {
    final normalized = merchantName.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final idx = merchantRules.indexWhere(
      (r) => r.keywordPattern == normalized && r.kind == kind,
    );
    final now = DateTime.now();
    if (idx >= 0) {
      final prev = merchantRules[idx];
      merchantRules[idx] = MerchantCategoryRuleModel(
        id: prev.id,
        keywordPattern: normalized,
        kind: kind,
        categoryId: categoryId,
        matchCount: prev.matchCount + 1,
        isAutoLearned: true,
        updatedAt: now,
      );
    } else {
      merchantRules.add(
        MerchantCategoryRuleModel(
          id: nextId('mcr'),
          keywordPattern: normalized,
          kind: kind,
          categoryId: categoryId,
          matchCount: 1,
          isAutoLearned: true,
          updatedAt: now,
        ),
      );
    }
  }
}
