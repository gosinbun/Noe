import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/bridge/native_bridge_datasource.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/repositories/drift_transaction_repository.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/usecases/csv_rfc4180_formatter.dart';
import 'package:noe/domain/usecases/export_csv_usecase.dart';

final class _FakeSafBridge extends NativeBridgeDatasource {
  String? lastSavedFileName;
  String? lastSavedContent;

  @override
  Future<ApiResult<Map<String, Object?>>> invokeEnvelope(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    if (method == 'saveCsvWithSaf') {
      lastSavedFileName = args['fileName'] as String?;
      lastSavedContent = args['csvContent'] as String?;
      return ApiResult.ok(<String, Object?>{
        'fileUri': 'content://downloads/Noe/${lastSavedFileName ?? 'out.csv'}',
        'bytesWritten': lastSavedContent?.length ?? 0,
      });
    }
    return ApiResult.ok(const <String, Object?>{});
  }
}

void main() {
  late NoeDatabase db;
  late _FakeSafBridge safBridge;
  late DriftTransactionRepository txRepo;
  late Directory tempDir;

  setUp(() async {
    db = NoeDatabase.forTesting(NativeDatabase.memory());
    safBridge = _FakeSafBridge();
    txRepo = DriftTransactionRepository(db);
    tempDir = await Directory.systemTemp.createTemp('noe_csv_test_');
    await txRepo.fetchAll();
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  test('exports 15-column UTF-8 BOM RFC 4180 CSV with confirmed rows only for SAF & Share Sheet', () async {
    // 1 confirmed expense with commas & quotes in merchant/note
    await txRepo.saveManualTransaction(
      type: TransactionType.expense,
      amountIdr: 42000,
      merchantName: 'Kopi, "Kenangan" Sudirman',
      accountId: 'acc_jago_food',
      categoryId: 'cat_food',
      occurredAt: DateTime(2026, 12, 20, 14, 15, 30),
      note: 'Line1, "quoted"',
    );
    // 1 pending_confirmation row that MUST be excluded from CSV
    final nowMs = DateTime(2026, 12, 21).millisecondsSinceEpoch;
    await db.into(db.transactionsTable).insert(
      TransactionsTableCompanion.insert(
        id: 'tx_pending_1',
        type: 'expense',
        status: 'pending_confirmation',
        amount: const Value<int?>(900000),
        accountId: 'acc_bca',
        merchantName: 'Should Be Excluded',
        occurredAt: nowMs,
        sourceType: 'notification',
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );

    File? sharedFileSeen;
    final useCase = ExportCsvUseCase(
      db: db,
      bridge: safBridge,
      tempDirProvider: () async => tempDir,
      shareHandler: (file, _) async {
        sharedFileSeen = file;
        expect(await file.exists(), isTrue);
      },
    );

    final safRes = await useCase.buildAndExport(
      scope: CsvExportScope.yearlyArchive,
      deliveryMethod: CsvDeliveryMethod.saf,
      targetYear: 2026,
      periodStart: DateTime(2026, 1, 1),
      periodEnd: DateTime(2026, 12, 31, 23, 59, 59),
    );
    expect(safRes.success, isTrue);
    final csvText = safRes.data?.csvContent ?? '';
    expect(csvText.startsWith('\uFEFF${CsvRfc4180Formatter.csvHeader}\r\n'), isTrue);
    expect(csvText.contains('"Kopi, ""Kenangan"" Sudirman"'), isTrue);
    expect(csvText.contains('Should Be Excluded'), isFalse);
    expect(safRes.data?.log.rowCount, 1);
    expect(safRes.data?.log.fileUri, startsWith('content://downloads/Noe/'));

    final shareRes = await useCase.buildAndExport(
      scope: CsvExportScope.all,
      deliveryMethod: CsvDeliveryMethod.shareSheet,
      periodStart: DateTime(2020, 1, 1),
      periodEnd: DateTime(2026, 12, 31),
    );
    expect(shareRes.success, isTrue);
    expect(shareRes.data?.log.deliveryMethod, CsvDeliveryMethod.shareSheet);
    expect(shareRes.data?.log.fileUri, isNull);
    expect(sharedFileSeen, isNotNull);
    expect(await sharedFileSeen?.exists(), isFalse); // temp cache cleaned up
  });

  test('outdated check detects hard-delete & ignores rejecting pending promo', () async {
    final created = await txRepo.saveManualTransaction(
      type: TransactionType.expense,
      amountIdr: 55000,
      merchantName: 'Bakery',
      accountId: 'acc_jago_food',
      categoryId: 'cat_food',
      occurredAt: DateTime(2026, 12, 10),
      note: '',
    );
    final nowMs = DateTime(2026, 12, 11).millisecondsSinceEpoch;
    await db.into(db.transactionsTable).insert(
      TransactionsTableCompanion.insert(
        id: 'tx_pending_promo',
        type: 'expense',
        status: 'pending_confirmation',
        amount: const Value<int?>(600000),
        accountId: 'acc_bca',
        merchantName: 'Promo Pending',
        occurredAt: nowMs,
        sourceType: 'notification',
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );

    final useCase = ExportCsvUseCase(
      db: db,
      bridge: safBridge,
      tempDirProvider: () async => tempDir,
      shareHandler: (_, _) async {},
    );
    await useCase.buildAndExport(
      scope: CsvExportScope.all,
      deliveryMethod: CsvDeliveryMethod.saf,
      periodStart: DateTime(2026, 1, 1),
      periodEnd: DateTime(2026, 12, 31),
    );

    // Rejecting pending item must NOT mark CSV outdated (no false positive!)
    await txRepo.rejectPending('tx_pending_promo');
    final statusAfterReject = (await useCase.checkOutdatedStatus()).data;
    expect(statusAfterReject?.isOutdated, isFalse);

    // Hard-deleting a confirmed tx MUST mark CSV outdated!
    final createdId = created.data?.id;
    expect(createdId, isNotNull);
    if (createdId != null) await txRepo.deleteTransaction(createdId);
    final statusAfterDelete = (await useCase.checkOutdatedStatus()).data;
    expect(statusAfterDelete?.isOutdated, isTrue);
  });
}
