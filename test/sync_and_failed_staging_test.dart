import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/repositories/drift_transaction_repository.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/usecases/manage_failed_staging_usecase.dart';
import 'package:noe/domain/usecases/sync_staging_usecase.dart';

final class _FakeBridge implements NativeBridgeRepository {
  List<StagingNotificationModel> pending = <StagingNotificationModel>[];
  List<StagingNotificationModel> failed = <StagingNotificationModel>[];
  final List<List<int>> ackCalls = <List<int>>[];
  final List<int> resolvedFailedIds = <int>[];
  final List<int> dismissedFailedIds = <int>[];

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getPendingStaging({int limit = 100}) async =>
      ApiResult.ok(List<StagingNotificationModel>.of(pending));

  @override
  Future<ApiResult<int>> ackDrained(List<int> ids, {int purgeDays = 7}) async {
    ackCalls.add(List<int>.of(ids));
    pending.removeWhere((p) => ids.contains(p.id));
    return ApiResult.ok(ids.length);
  }

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getFailedStaging({int limit = 100}) async =>
      ApiResult.ok(List<StagingNotificationModel>.of(failed));

  @override
  Future<ApiResult<bool>> resolveFailedStaging(int stagingId, {int purgeDays = 7}) async {
    resolvedFailedIds.add(stagingId);
    failed.removeWhere((f) => f.id == stagingId);
    return ApiResult.ok(true);
  }

  @override
  Future<ApiResult<bool>> dismissFailedStaging(int stagingId, {int purgeDays = 7}) async {
    dismissedFailedIds.add(stagingId);
    failed.removeWhere((f) => f.id == stagingId);
    return ApiResult.ok(true);
  }

  @override
  Future<ApiResult<ListenerHealthModel>> getListenerHealth() async => ApiResult.ok(
    const ListenerHealthModel(permissionGranted: true, serviceConnected: true, batteryUnrestricted: true),
  );

  @override
  Future<ApiResult<bool>> openSystemSettings(String target) async => ApiResult.ok(true);

  @override
  Future<ApiResult<LaunchIntentModel>> consumeLaunchIntent() async =>
      ApiResult.ok(const LaunchIntentModel());

  @override
  Stream<StagingStreamEvent> watchStagingEvents() => const Stream<StagingStreamEvent>.empty();
}

void main() {
  late NoeDatabase db;
  late _FakeBridge bridge;
  late DriftTransactionRepository txRepo;
  late SyncStagingUseCase syncUseCase;
  late ManageFailedStagingUseCase failedUseCase;

  setUp(() async {
    db = NoeDatabase.forTesting(NativeDatabase.memory());
    bridge = _FakeBridge();
    txRepo = DriftTransactionRepository(db);
    syncUseCase = SyncStagingUseCase(db, bridge);
    failedUseCase = ManageFailedStagingUseCase(txRepo, bridge);
    await txRepo.fetchAll(); // ensures beforeOpen seed ran
  });

  tearDown(() async => db.close());

  StagingNotificationModel makeReady({
    required int id,
    required String hash,
    required TransactionType type,
    int? amountIdr,
    String currency = 'IDR',
    int? originalMinor,
    required String accountId,
    required DateTime postedAt,
    String merchant = 'Sample Merchant',
  }) => StagingNotificationModel(
    id: id,
    sbnKey: 'k_$id',
    packageName: 'com.jago.digitalBanking',
    appLabel: 'Bank Jago',
    titleMasked: 'Tx',
    bodyMasked: 'Body',
    postedAt: postedAt,
    fingerprintHash: hash,
    parseStatus: StagingParseStatus.parsedReady,
    parsedType: type,
    parsedAmountIdr: amountIdr,
    parsedCurrency: currency,
    parsedOriginalMinor: originalMinor,
    parsedMerchant: merchant,
    matchedAccountId: accountId,
    createdAt: postedAt,
  );

  test('idempotent drain + threshold scope (expense >= 500k pending, income/transfer confirmed)', () async {
    final t0 = DateTime(2026, 12, 22, 10, 0);
    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 1, hash: 'h_large_exp', type: TransactionType.expense, amountIdr: 750000, accountId: 'acc_bca', postedAt: t0, merchant: 'Tokopedia'),
      makeReady(id: 2, hash: 'h_salary_inc', type: TransactionType.income, amountIdr: 12000000, accountId: 'acc_bca', postedAt: t0, merchant: 'Company Payroll'),
      makeReady(id: 3, hash: 'h_own_trf', type: TransactionType.transfer, amountIdr: 1000000, accountId: 'acc_jago_main', postedAt: t0, merchant: 'GoPay Top-Up'),
    ];
    final res1 = await syncUseCase.execute();
    expect(res1.success, isTrue);
    expect(bridge.ackCalls.single, <int>[1, 2, 3]);

    // Re-deliver duplicate hash -> must not duplicate rows
    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 99, hash: 'h_large_exp', type: TransactionType.expense, amountIdr: 750000, accountId: 'acc_bca', postedAt: t0, merchant: 'Tokopedia'),
    ];
    await syncUseCase.execute();

    final all = (await txRepo.fetchAll(searchAllMonths: true)).data ?? const [];
    expect(all.length, 3);
    final exp = all.firstWhere((t) => t.notificationHash == 'h_large_exp');
    final inc = all.firstWhere((t) => t.notificationHash == 'h_salary_inc');
    final trf = all.firstWhere((t) => t.notificationHash == 'h_own_trf');
    expect(exp.status, TransactionStatus.pendingConfirmation);
    expect(inc.status, TransactionStatus.confirmed);
    expect(trf.status, TransactionStatus.confirmed);
  });

  test('2-way transfer pairing <= 2 min auto-promotes pending side-1; > 2 min does not pair', () async {
    final t0 = DateTime(2026, 12, 22, 11, 0);
    // Side-1 large debit (initially pending_confirmation) + Side-2 credit 90s later -> paired transfer confirmed!
    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 10, hash: 'h_debit_1', type: TransactionType.expense, amountIdr: 1500000, accountId: 'acc_bca', postedAt: t0),
      makeReady(id: 11, hash: 'h_credit_1', type: TransactionType.income, amountIdr: 1500000, accountId: 'acc_jago_main', postedAt: t0.add(const Duration(seconds: 90))),
    ];
    await syncUseCase.execute();
    var all = (await txRepo.fetchAll(searchAllMonths: true)).data ?? const [];
    expect(all.length, 1);
    expect(all.single.type, TransactionType.transfer);
    expect(all.single.status, TransactionStatus.confirmed);
    expect(all.single.accountId, 'acc_bca');
    expect(all.single.destinationAccountId, 'acc_jago_main');
    expect(all.single.pairedNotificationHash, 'h_credit_1');
    expect(all.single.categoryId, isNull);

    // > 2 minutes apart (180s) -> must remain 2 separate transactions
    final tLater = DateTime(2026, 12, 22, 15, 0);
    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 12, hash: 'h_debit_2', type: TransactionType.expense, amountIdr: 200000, accountId: 'acc_bca', postedAt: tLater),
      makeReady(id: 13, hash: 'h_credit_2', type: TransactionType.income, amountIdr: 200000, accountId: 'acc_gopay', postedAt: tLater.add(const Duration(seconds: 180))),
    ];
    await syncUseCase.execute();
    all = (await txRepo.fetchAll(searchAllMonths: true)).data ?? const [];
    expect(all.length, 3);
  });

  test('offline FX inserts with null IDR, rejects confirmation without IDR, succeeds with IDR', () async {
    final t0 = DateTime(2026, 12, 22, 20, 0);
    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 20, hash: 'h_fx_usd', type: TransactionType.expense, amountIdr: null, currency: 'USD', originalMinor: 999, accountId: 'acc_jago_main', postedAt: t0, merchant: 'Spotify'),
    ];
    await syncUseCase.execute();
    final pending = (await txRepo.fetchPendingConfirmations()).data ?? const [];
    expect(pending.length, 1);
    expect(pending.single.amountIdr, isNull);
    expect(pending.single.currencyCode, 'USD');
    expect(pending.single.originalAmountMinor, 999);

    final rejectedConfirm = await txRepo.confirmPending(
      transactionId: pending.single.id,
      targetType: TransactionType.expense,
    );
    expect(rejectedConfirm.success, isFalse);
    expect(rejectedConfirm.primaryErrorCode, 'FX_IDR_REQUIRED');

    final okConfirm = await txRepo.confirmPending(
      transactionId: pending.single.id,
      targetType: TransactionType.expense,
      resolvedAmountIdr: 158500,
    );
    expect(okConfirm.success, isTrue);
    expect(okConfirm.data?.status, TransactionStatus.confirmed);
    expect(okConfirm.data?.amountIdr, 158500);
  });

  test('auto-learn merchant categories stay isolated per kind (expense vs income)', () async {
    final now = DateTime(2026, 12, 22, 12, 0);
    await txRepo.saveManualTransaction(
      type: TransactionType.expense, amountIdr: 45000, merchantName: 'Tokopedia Mart',
      accountId: 'acc_bca', categoryId: 'cat_shopping', occurredAt: now, note: '',
    );
    await txRepo.saveManualTransaction(
      type: TransactionType.income, amountIdr: 25000, merchantName: 'Tokopedia Mart',
      accountId: 'acc_bca', categoryId: 'cat_refund', occurredAt: now, note: '',
    );

    bridge.pending = <StagingNotificationModel>[
      makeReady(id: 30, hash: 'h_toko_exp', type: TransactionType.expense, amountIdr: 50000, accountId: 'acc_bca', postedAt: now, merchant: 'Tokopedia Mart Jakarta'),
      makeReady(id: 31, hash: 'h_toko_inc', type: TransactionType.income, amountIdr: 10000, accountId: 'acc_bca', postedAt: now, merchant: 'Tokopedia Mart Cashback'),
    ];
    await syncUseCase.execute();
    final all = (await txRepo.fetchAll(searchAllMonths: true)).data ?? const [];
    expect(all.firstWhere((t) => t.notificationHash == 'h_toko_exp').categoryId, 'cat_shopping');
    expect(all.firstWhere((t) => t.notificationHash == 'h_toko_inc').categoryId, 'cat_refund');
  });

  test('ManageFailedStagingUseCase commits to noe_main.db before resolving failed staging', () async {
    final invalid = await failedUseCase.resolveManually(
      stagingId: 41, notificationHash: 'fp_41', type: TransactionType.expense,
      amountIdr: 0, merchantName: 'Sate House', accountId: 'acc_jago_food',
      categoryId: 'cat_food', occurredAt: DateTime(2026, 12, 22), note: '',
    );
    expect(invalid.success, isFalse);
    expect(bridge.resolvedFailedIds, isEmpty);

    final ok = await failedUseCase.resolveManually(
      stagingId: 41, notificationHash: 'fp_41', type: TransactionType.expense,
      amountIdr: 74500, merchantName: 'Sate House', accountId: 'acc_jago_food',
      categoryId: 'cat_food', occurredAt: DateTime(2026, 12, 22), note: 'Manual recovery',
    );
    expect(ok.success, isTrue);
    expect(ok.data?.sourceType, TransactionSourceType.manualFromFailedParse);
    expect(bridge.resolvedFailedIds, <int>[41]);
  });
}
